import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';
import 'package:appwrite/models.dart' as models;

import '../../core/constants/app_constants.dart';

/// Data source wrapping all direct Appwrite Auth SDK calls.
class AppwriteAuthDataSource {
  late final Client _client;
  late final Account _account;

  AppwriteAuthDataSource({Client? client}) {
    _client = client ??
        (Client()
          ..setEndpoint(AppConstants.appwriteEndpoint)
          ..setProject(AppConstants.appwriteProjectId));
    _account = Account(_client);
  }

  Account get account => _account;

  Future<models.User> getCurrentUser() => _account.get();

  /// Step 1: build the Appwrite OAuth2 token URL for Google.
  ///
  /// We build the URL directly (instead of calling the SDK's
  /// `createOAuth2Token`, which also opens an internal web session) so the app
  /// controls the browser launch and receives the callback in Dart.
  Future<String> createGoogleOAuth2Token({
    required String successUrl,
    required String failureUrl,
  }) =>
      _createOAuth2Token(
        provider: OAuthProvider.google,
        successUrl: successUrl,
        failureUrl: failureUrl,
      );

  /// Builds the Appwrite OAuth2 token URL for Apple Sign In.
  Future<String> createAppleOAuth2Token({
    required String successUrl,
    required String failureUrl,
  }) =>
      _createOAuth2Token(
        provider: OAuthProvider.apple,
        successUrl: successUrl,
        failureUrl: failureUrl,
      );

  Future<String> _createOAuth2Token({
    required OAuthProvider provider,
    required String successUrl,
    required String failureUrl,
  }) async {
    final base = Uri.parse(
      '${AppConstants.appwriteEndpoint}/account/tokens/oauth2/${provider.value}',
    );
    return base.replace(queryParameters: {
      'project': AppConstants.appwriteProjectId,
      'success': successUrl,
      'failure': failureUrl,
    }).toString();
  }

  /// Step 2: create session from redirect `tokenId`/`userId` + `secret`.
  Future<models.Session> createSession({
    required String tokenId,
    required String secret,
  }) async {
    return await _account.createSession(
      userId: tokenId,
      secret: secret,
    );
  }

  Future<models.Session> createEmailPasswordSession({
    required String email,
    required String password,
  }) async {
    return await _account.createEmailPasswordSession(
      email: email,
      password: password,
    );
  }

  Future<models.User> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    return await _account.create(
      userId: ID.unique(),
      email: email,
      password: password,
      name: name,
    );
  }

  /// Sends the password recovery email with a deep link back to the app.
  Future<models.Token> createRecovery({
    required String email,
    required String url,
  }) {
    return _account.createRecovery(email: email, url: url);
  }

  /// Completes password recovery with `userId` + `secret` from the email link.
  Future<models.Token> updateRecovery({
    required String userId,
    required String secret,
    required String password,
  }) {
    return _account.updateRecovery(
      userId: userId,
      secret: secret,
      password: password,
    );
  }

  /// Updates the signed-in user's display name in Appwrite.
  Future<models.User> updateName({required String name}) {
    return _account.updateName(name: name);
  }

  Future<void> deleteCurrentSession() async {
    await _account.deleteSession(sessionId: 'current');
  }
}
