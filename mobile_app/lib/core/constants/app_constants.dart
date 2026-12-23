class AppConstants {
  AppConstants._();

  static const String appName = 'PANORAMA AI';

  /// Shows the Apple sign-in button. Enable after configuring the Apple
  /// provider in Appwrite and building with
  /// `--dart-define=APPLE_SIGN_IN_ENABLED=true`.
  static const bool appleSignInEnabled = bool.fromEnvironment(
    'APPLE_SIGN_IN_ENABLED',
    defaultValue: false,
  );
  static const Duration apiTimeout = Duration(seconds: 120);

  /// Public cloud backend URL (deployed 24/7). Can be overridden at build
  /// time with `--dart-define=STITCH_API_URL=...` or from Settings at runtime.
  static const String cloudStitchBaseUrl = String.fromEnvironment(
    'STITCH_API_URL',
    defaultValue: 'https://panorama-ai-api-alpha2005.onrender.com',
  );

  /// Default stitching backend URL.
  /// Uses the hosted cloud API so the app works without a local computer.
  static String defaultStitchBaseUrl() => cloudStitchBaseUrl;

  // Appwrite Configuration (no OAuth client secrets in the app)
  static const String appwriteEndpoint = 'https://fra.cloud.appwrite.io/v1';
  static const String appwriteProjectId = '6b29b8d20000318c7773';
  static const String appwriteCallbackScheme =
      'appwrite-callback-6b29b8d20000318c7773';
  static const String appwriteOAuthSuccessUrl =
      '$appwriteCallbackScheme://auth/success';
  static const String appwriteOAuthFailureUrl =
      '$appwriteCallbackScheme://auth/failure';
  static const String appwriteRecoveryUrl =
      '$appwriteCallbackScheme://auth/recovery';
}
