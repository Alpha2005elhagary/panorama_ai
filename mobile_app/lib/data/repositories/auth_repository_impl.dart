import 'package:appwrite/models.dart' as models;

import '../../domain/entities/entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/appwrite_auth_datasource.dart';

/// Appwrite implementation of [AuthRepository].
class AuthRepositoryImpl implements AuthRepository {
  final AppwriteAuthDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<AppUser?> getCurrentUser() async {
    try {
      final user = await _dataSource.getCurrentUser();
      return _mapUser(user);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String> createGoogleOAuthTokenUrl({
    required String successUrl,
    required String failureUrl,
  }) {
    return _dataSource.createGoogleOAuth2Token(
      successUrl: successUrl,
      failureUrl: failureUrl,
    );
  }

  @override
  Future<String> createAppleOAuthTokenUrl({
    required String successUrl,
    required String failureUrl,
  }) {
    return _dataSource.createAppleOAuth2Token(
      successUrl: successUrl,
      failureUrl: failureUrl,
    );
  }

  @override
  Future<AppUser> createSessionFromToken({
    required String tokenId,
    required String secret,
  }) async {
    await _dataSource.createSession(tokenId: tokenId, secret: secret);
    final user = await _dataSource.getCurrentUser();
    return _mapUser(user, provider: 'google');
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _dataSource.createEmailPasswordSession(
      email: email,
      password: password,
    );
    final user = await _dataSource.getCurrentUser();
    return _mapUser(user, provider: 'email');
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    await _dataSource.createAccount(
      name: name,
      email: email,
      password: password,
    );
    await _dataSource.createEmailPasswordSession(
      email: email,
      password: password,
    );
    final user = await _dataSource.getCurrentUser();
    return _mapUser(user, provider: 'email');
  }

  @override
  Future<void> requestPasswordReset({
    required String email,
    required String url,
  }) async {
    await _dataSource.createRecovery(email: email, url: url);
  }

  @override
  Future<void> resetPassword({
    required String userId,
    required String secret,
    required String password,
  }) async {
    await _dataSource.updateRecovery(
      userId: userId,
      secret: secret,
      password: password,
    );
  }

  @override
  Future<AppUser> updateName(String name) async {
    final user = await _dataSource.updateName(name: name);
    return _mapUser(user);
  }

  @override
  Future<void> signOut() => _dataSource.deleteCurrentSession();

  AppUser _mapUser(models.User user, {String? provider}) {
    return AppUser(
      id: user.$id,
      email: user.email,
      name: user.name,
      provider: provider,
    );
  }
}
