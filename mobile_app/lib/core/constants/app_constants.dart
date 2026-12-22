class AppConstants {
  AppConstants._();

  static const String appName = 'PANORAMA AI';
  static const String stitchBaseUrl = 'http://10.0.2.2:8000';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Appwrite Configuration (no OAuth client secrets in the app)
  static const String appwriteEndpoint = 'https://fra.cloud.appwrite.io/v1';
  static const String appwriteProjectId = '6b29b8d20000318c7773';
  static const String appwriteCallbackScheme =
      'appwrite-callback-6b29b8d20000318c7773';
  static const String appwriteOAuthSuccessUrl =
      '$appwriteCallbackScheme://auth/success';
  static const String appwriteOAuthFailureUrl =
      '$appwriteCallbackScheme://auth/failure';
}
