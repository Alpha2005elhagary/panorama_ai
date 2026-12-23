import 'package:go_router/go_router.dart';

import '../../data/models/panorama_project.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../views/gallery_view.dart';
import '../views/home_dashboard_view.dart';
import '../views/login_view.dart';
import '../views/forgot_password_view.dart';
import '../views/onboarding_view.dart';
import '../views/profile_settings_view.dart';
import '../views/reset_password_view.dart';
import '../views/register_view.dart';
import '../views/splash_view.dart';
import '../views/stitch_result_details_view.dart';
import '../views/stitch_studio_view.dart';
import 'app_redirect.dart';

class AppRouter {
  AppRouter._();

  static GoRouter createRouter(AuthViewModel authViewModel) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authViewModel,
      redirect: (context, state) => appRouterRedirect(
        state,
        isSignedIn: authViewModel.isAuthenticated,
        isResolving: authViewModel.isResolving,
        hasPendingRecovery: authViewModel.hasPendingRecovery,
      ),
      routes: [
        GoRoute(
          path: '/',
          name: 'splash',
          builder: (context, state) => const SplashView(),
        ),
        GoRoute(
          path: '/onboarding',
          name: 'onboarding',
          builder: (context, state) => const OnboardingView(),
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginView(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterView(),
        ),
        GoRoute(
          path: '/forgot-password',
          name: 'forgot-password',
          builder: (context, state) => const ForgotPasswordView(),
        ),
        GoRoute(
          path: '/reset-password',
          name: 'reset-password',
          builder: (context, state) => const ResetPasswordView(),
        ),
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomeDashboardView(),
        ),
        GoRoute(
          path: '/studio',
          name: 'studio',
          builder: (context, state) => const StitchStudioView(),
        ),
        GoRoute(
          path: '/gallery',
          name: 'gallery',
          builder: (context, state) => const GalleryView(),
        ),
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) => const ProfileSettingsView(),
        ),
        GoRoute(
          path: '/result/:projectId',
          name: 'result',
          builder: (context, state) => StitchResultDetailsView(
            projectId: state.pathParameters['projectId'] ?? 'pano_01',
            project: state.extra is PanoramaProject
                ? state.extra as PanoramaProject
                : null,
          ),
        ),
      ],
    );
  }
}
