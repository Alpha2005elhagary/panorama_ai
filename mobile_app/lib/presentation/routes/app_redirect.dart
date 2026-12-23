import 'package:go_router/go_router.dart';

/// Routes that require an authenticated session in Appwrite.
const List<String> _protectedPaths = [
  '/home',
  '/studio',
  '/gallery',
  '/settings',
  '/result',
];

/// Routes that should redirect signed-in users to `/home`.
const List<String> _authPaths = ['/login', '/register'];

/// Computes the redirect target for [state] based on authentication state.
///
/// - While a password recovery link is pending, always show `/reset-password`.
/// - Protected routes with no session redirect to `/login`.
/// - Auth routes with an active session redirect to `/home`.
String? appRouterRedirect(
  GoRouterState state, {
  required bool isSignedIn,
  required bool isResolving,
  bool hasPendingRecovery = false,
}) {
  final path = state.matchedLocation;

  if (hasPendingRecovery && path != '/reset-password') {
    return '/reset-password';
  }

  if (isResolving) return null;

  final isProtected =
      _protectedPaths.any((p) => path == p || path.startsWith('$p/'));
  if (isProtected && !isSignedIn) {
    return '/login';
  }

  final isAuth = _authPaths.any((p) => path == p);
  if (isAuth && isSignedIn) {
    return '/home';
  }

  return null;
}
