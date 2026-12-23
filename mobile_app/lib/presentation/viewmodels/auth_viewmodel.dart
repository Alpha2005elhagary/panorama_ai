import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/deep_link_handler.dart';
import '../../core/storage/local_database.dart';
import '../../core/storage/local_storage_service.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/auth_usecases.dart';

enum AuthStatus {
  /// Session check is running on app start.
  restoringSession,

  /// No session exists - user should sign in.
  signedOut,

  /// OAuth2 browser flow is currently active.
  authorizing,

  /// Valid authenticated session is active.
  authenticated,
}

/// ViewModel managing authentication state strictly via Domain UseCases.
class AuthViewModel extends ChangeNotifier {
  final GetCurrentUserUseCase _getCurrentUser;
  final CreateGoogleOAuthTokenUseCase _createGoogleOAuthToken;
  final CreateAppleOAuthTokenUseCase _createAppleOAuthToken;
  final CreateSessionFromTokenUseCase _createSessionFromToken;
  final SignInWithEmailUseCase _signInWithEmail;
  final SignUpWithEmailUseCase _signUpWithEmail;
  final RequestPasswordResetUseCase _requestPasswordReset;
  final ResetPasswordUseCase _resetPassword;
  final SignOutUseCase _signOutUseCase;
  final UpdateNameUseCase _updateNameUseCase;
  final LocalStorageService _localStorage;
  final LocalDatabase _localDatabase;

  AppUser? _user;
  bool _isLoading = false;
  AuthStatus _status = AuthStatus.restoringSession;
  String? _errorMessage;
  bool _authorizing = false;

  String? _recoveryUserId;
  String? _recoverySecret;

  Completer<bool>? _oauthCompleter;
  Timer? _authorizeTimeout;
  StreamSubscription<DeepLinkEvent>? _deepLinkSubscription;

  AuthViewModel({
    required GetCurrentUserUseCase getCurrentUser,
    required CreateGoogleOAuthTokenUseCase createGoogleOAuthToken,
    required CreateAppleOAuthTokenUseCase createAppleOAuthToken,
    required CreateSessionFromTokenUseCase createSessionFromToken,
    required SignInWithEmailUseCase signInWithEmail,
    required SignUpWithEmailUseCase signUpWithEmail,
    required RequestPasswordResetUseCase requestPasswordReset,
    required ResetPasswordUseCase resetPassword,
    required SignOutUseCase signOutUseCase,
    required UpdateNameUseCase updateNameUseCase,
    required LocalStorageService localStorage,
    required LocalDatabase localDatabase,
  })  : _getCurrentUser = getCurrentUser,
        _createGoogleOAuthToken = createGoogleOAuthToken,
        _createAppleOAuthToken = createAppleOAuthToken,
        _createSessionFromToken = createSessionFromToken,
        _signInWithEmail = signInWithEmail,
        _signUpWithEmail = signUpWithEmail,
        _requestPasswordReset = requestPasswordReset,
        _resetPassword = resetPassword,
        _signOutUseCase = signOutUseCase,
        _updateNameUseCase = updateNameUseCase,
        _localStorage = localStorage,
        _localDatabase = localDatabase {
    unawaited(checkAuth());
  }

  // ---------------------------------------------------------------- getters

  bool get isLoading => _isLoading;
  AppUser? get user => _user;
  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated =>
      _user != null && _status == AuthStatus.authenticated;
  bool get isResolving => _status == AuthStatus.restoringSession;
  bool get isAuthorizing => _authorizing;

  bool get hasPendingRecovery =>
      _recoveryUserId != null && _recoverySecret != null;
  String? get recoveryUserId => _recoveryUserId;
  String? get recoverySecret => _recoverySecret;

  // ------------------------------------------------------------------ auth

  /// Restores the existing Appwrite session if one is active.
  Future<void> checkAuth() async {
    _status = AuthStatus.restoringSession;
    notifyListeners();

    final current = await _getCurrentUser();
    _localStorage.setUser(current?.id);
    _localDatabase.setUser(current?.id);
    final savedAvatar = _localStorage.getAvatarPath();
    _user = current?.copyWith(avatarPath: savedAvatar);
    _status = _user != null ? AuthStatus.authenticated : AuthStatus.signedOut;
    _errorMessage = null;
    notifyListeners();
  }

  /// Opens the Appwrite OAuth2 token flow for Google Sign-In in the browser.
  Future<bool> signInWithGoogle() => _startOAuth(
        providerLabel: 'Google',
        createTokenUrl: _createGoogleOAuthToken,
      );

  /// Opens the Appwrite OAuth2 token flow for Apple Sign In in the browser.
  Future<bool> signInWithApple() => _startOAuth(
        providerLabel: 'Apple',
        createTokenUrl: _createAppleOAuthToken,
      );

  Future<bool> _startOAuth({
    required String providerLabel,
    required Future<String> Function({
      required String successUrl,
      required String failureUrl,
    }) createTokenUrl,
  }) async {
    if (_authorizing) return false;

    _authorizing = true;
    _errorMessage = null;
    _status = AuthStatus.authorizing;
    notifyListeners();

    final completer = Completer<bool>();
    _oauthCompleter = completer;

    _authorizeTimeout = Timer(const Duration(seconds: 180), () {
      if (!completer.isCompleted) {
        _authorizing = false;
        _oauthCompleter = null;
        _status = AuthStatus.signedOut;
        _errorMessage = 'Sign-in timed out. Please try again.';
        notifyListeners();
        completer.complete(false);
      }
    });

    try {
      final loginUrl = await createTokenUrl(
        successUrl: AppConstants.appwriteOAuthSuccessUrl,
        failureUrl: AppConstants.appwriteOAuthFailureUrl,
      );

      final launched = await _openExternalUrl(loginUrl);
      if (!launched) {
        _authorizing = false;
        _oauthCompleter = null;
        _status = AuthStatus.signedOut;
        _errorMessage = 'Unable to open the $providerLabel sign-in page.';
        notifyListeners();
        if (!completer.isCompleted) completer.complete(false);
        return false;
      }

      final ok = await completer.future;
      _authorizing = false;
      _oauthCompleter = null;
      _status = ok ? AuthStatus.authenticated : AuthStatus.signedOut;
      notifyListeners();
      return ok;
    } catch (e) {
      _authorizing = false;
      _oauthCompleter = null;
      _status = AuthStatus.signedOut;
      _errorMessage = _describe(e);
      notifyListeners();
      if (!completer.isCompleted) completer.complete(false);
      return false;
    } finally {
      _authorizeTimeout?.cancel();
      _authorizeTimeout = null;
    }
  }

  /// Handles deep link callbacks from `appwrite-callback-<projectId>://`.
  Future<bool> handleDeepLink(DeepLinkEvent event) async {
    if (event.status == DeepLinkStatus.recovery) {
      final userId = event.tokenId;
      final secret = event.secret;
      if (userId == null || secret == null) {
        _errorMessage = 'The password reset link is invalid.';
        notifyListeners();
        return false;
      }
      _recoveryUserId = userId;
      _recoverySecret = secret;
      _errorMessage = null;
      notifyListeners();
      return true;
    }

    if (event.status == DeepLinkStatus.success) {
      final tokenId = event.tokenId;
      final secret = event.secret;
      if (tokenId == null || secret == null) {
        _errorMessage = 'Missing OAuth2 credentials in the callback URL.';
        _status = AuthStatus.signedOut;
        notifyListeners();
        _completeOAuth(false);
        return false;
      }

      _isLoading = true;
      notifyListeners();
      try {
        _user = await _createSessionFromToken(tokenId: tokenId, secret: secret);
        _localStorage.setUser(_user?.id);
        _localDatabase.setUser(_user?.id);
        _status = AuthStatus.authenticated;
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        _completeOAuth(true);
        return true;
      } catch (e) {
        _errorMessage = _describe(e);
        _status = AuthStatus.signedOut;
        _isLoading = false;
        notifyListeners();
        _completeOAuth(false);
        return false;
      }
    }

    _errorMessage = event.error ?? 'Sign-in was cancelled. Please try again.';
    _status = AuthStatus.signedOut;
    notifyListeners();
    _completeOAuth(false);
    return false;
  }

  void attachToDeepLinks() {
    if (_deepLinkSubscription != null) return;
    _deepLinkSubscription =
        DeepLinkHandler.instance.events.listen(handleDeepLink);
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _signInWithEmail(email: email, password: password);
      _localStorage.setUser(_user?.id);
      _localDatabase.setUser(_user?.id);
      _status = AuthStatus.authenticated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _describe(e);
      _status = AuthStatus.signedOut;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _signUpWithEmail(
        name: name,
        email: email,
        password: password,
      );
      _localStorage.setUser(_user?.id);
      _localDatabase.setUser(_user?.id);
      _status = AuthStatus.authenticated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _describe(e);
      _status = AuthStatus.signedOut;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sends a password reset email to [email].
  Future<bool> requestPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _requestPasswordReset(
        email: email,
        url: AppConstants.appwriteRecoveryUrl,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _describe(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Completes password recovery with the new [password].
  Future<bool> resetPassword(String password) async {
    final userId = _recoveryUserId;
    final secret = _recoverySecret;
    if (userId == null || secret == null) {
      _errorMessage = 'The password reset link is invalid or expired.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _resetPassword(userId: userId, secret: secret, password: password);
      _recoveryUserId = null;
      _recoverySecret = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _describe(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearRecovery() {
    if (_recoveryUserId == null && _recoverySecret == null) return;
    _recoveryUserId = null;
    _recoverySecret = null;
    notifyListeners();
  }

  /// Updates the profile display name (Appwrite) and refreshes the user.
  Future<bool> updateProfileName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _errorMessage = 'Name cannot be empty.';
      notifyListeners();
      return false;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _updateNameUseCase(trimmed);
      _user = updated.copyWith(avatarPath: _user?.avatarPath);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _describe(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Saves a local avatar image path (or clears it with null).
  Future<void> updateProfileAvatar(String? path) async {
    // Clean up old avatar files when clearing (only this user's files).
    if (path == null || path.isEmpty) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        final uid = _user?.id ?? 'anon';
        for (final f in dir.listSync()) {
          if (f is File && f.path.contains('${uid}_profile_avatar')) {
            f.deleteSync();
          }
        }
      } catch (_) {}
    }
    await _localStorage.saveAvatarPath(path);
    if (_user != null) {
      _user = path == null || path.isEmpty
          ? _user!.copyWith(clearAvatar: true)
          : _user!.copyWith(avatarPath: path);
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    _authorizing = false;
    _completeOAuth(false);
    _authorizeTimeout?.cancel();
    _authorizeTimeout = null;
    notifyListeners();

    try {
      await _signOutUseCase();
    } catch (e) {
      debugPrint('Auth: sign-out failed: $e');
    }

        _localStorage.setUser(null);
    _localDatabase.setUser(null);
    _user = null;

    _status = AuthStatus.signedOut;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void _completeOAuth(bool value) {
    final c = _oauthCompleter;
    _oauthCompleter = null;
    if (c != null && !c.isCompleted) {
      c.complete(value);
    }
  }

  Future<bool> _openExternalUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Auth: could not open browser: $e');
      return false;
    }
  }

  String _describe(Object error) {
    final text = error.toString();
    final lower = text.toLowerCase();
    if (lower.contains('invalid') || lower.contains('session')) {
      return 'Authentication failed. Please try again.';
    }
    return text.isEmpty ? 'Sign-in failed. Please try again.' : text;
  }

  @override
  void dispose() {
    _deepLinkSubscription?.cancel();
    _deepLinkSubscription = null;
    _authorizeTimeout?.cancel();
    _authorizeTimeout = null;
    super.dispose();
  }
}
