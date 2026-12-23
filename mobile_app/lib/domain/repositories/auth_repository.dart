import '../entities/entities.dart';

/// Contract for authentication operations in the domain layer.
abstract class AuthRepository {
  /// Returns the currently signed-in user, or `null` if no valid session exists.
  Future<AppUser?> getCurrentUser();

  /// Step 1 of Appwrite OAuth2 token flow: requests a Google login URL.
  Future<String> createGoogleOAuthTokenUrl({
    required String successUrl,
    required String failureUrl,
  });

  /// Step 1 of Appwrite OAuth2 token flow: requests an Apple login URL.
  Future<String> createAppleOAuthTokenUrl({
    required String successUrl,
    required String failureUrl,
  });

  /// Step 2 of Appwrite OAuth2 token flow: exchanges `tokenId` + `secret`
  /// for an authenticated session and returns the signed-in user.
  Future<AppUser> createSessionFromToken({
    required String tokenId,
    required String secret,
  });

  /// Signs in with email and password.
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  /// Registers a new user account and creates a session.
  Future<AppUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  /// Sends a password recovery email with [url] as the reset link.
  Future<void> requestPasswordReset({
    required String email,
    required String url,
  });

  /// Completes password recovery using `userId` + `secret` from the email link.
  Future<void> resetPassword({
    required String userId,
    required String secret,
    required String password,
  });

  /// Updates the signed-in user's display name.
  Future<AppUser> updateName(String name);

  /// Deletes the current session.
  Future<void> signOut();
}
