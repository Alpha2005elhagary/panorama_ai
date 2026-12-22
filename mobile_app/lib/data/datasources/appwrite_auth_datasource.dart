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

  /// Step 1: OAuth2 token flow only (`createOAuth2Token`).
  Future<String> createGoogleOAuth2Token({
    required String successUrl,
    required String failureUrl,
  }) async {
    return await _account.createOAuth2Token(
      provider: OAuthProvider.google,
      success: successUrl,
      failure: failureUrl,
    );
  }

  /// Step 2: create session from redirect `tokenId` + `secret`.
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

  Future<void> deleteCurrentSession() async {
    await _account.deleteSession(sessionId: 'current');
  }
}
