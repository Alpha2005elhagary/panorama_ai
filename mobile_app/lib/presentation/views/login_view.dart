import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../viewmodels/viewmodels.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/google_icon.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              // Branded Header
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryContainer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: AppColors.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.panorama_photosphere_rounded,
                      size: 24,
                      color: AppColors.onPrimary,
                    ),
                  ).animate().scale(duration: 700.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 16),
                  Text(
                    'Welcome Back',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.4, end: 0),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in to sync your stitched panoramas and custom OpenCV endpoints.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ).animate().fadeIn(delay: 400.ms),
                ],
              ),
              const Spacer(),
              // Email Field
              _buildInputField(
                label: 'Email Address',
                hint: 'you@domain.com',
                icon: Icons.mail,
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
              ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.2, end: 0),
              const SizedBox(height: 20),
              // Password Field
              _buildInputField(
                label: 'Password',
                hint: 'Enter password',
                icon: Icons.lock,
                controller: _pwCtrl,
                obscureText: _obscurePassword,
                isPassword: true,
                onToggle: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.2, end: 0),
              const SizedBox(height: 16),
              // Forgot Password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    vm.clearError();
                    context.push('/forgot-password');
                  },
                  child: Text(
                    'Forgot Password?',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.cyanNeon,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ).animate().fadeIn(delay: 700.ms),
              const SizedBox(height: 24),
              // Primary Gradient Sign In Button
              _GradientButton(
                onPressed: vm.isLoading
                    ? null
                    : () async {
                        final ok =
                            await vm.signIn(_emailCtrl.text, _pwCtrl.text);
                        if (!mounted) return;
                        if (ok) {
                          context.go('/home');
                        } else if (vm.errorMessage != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(vm.errorMessage!),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      },
                icon: vm.isLoading ? Icons.sync : Icons.login,
                label: vm.isLoading ? 'Signing In...' : 'Sign In',
                isLoading: vm.isLoading,
              ).animate().fadeIn(delay: 800.ms).scale(),
              const SizedBox(height: 24),
              // Divider
              Row(
                children: [
                  const Expanded(
                      child: Divider(color: AppColors.outlineVariant)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'or continue with',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ),
                  const Expanded(
                      child: Divider(color: AppColors.outlineVariant)),
                ],
              ).animate().fadeIn(delay: 900.ms),
              const SizedBox(height: 20),
              // Primary Google OAuth2 CTA (Appwrite token flow)
              SizedBox(
                width: double.infinity,
                child: GlassCard(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  borderRadius: 16,
                  child: InkWell(
                    onTap: vm.isAuthorizing
                        ? null
                        : () async {
                            final success = await vm.signInWithGoogle();
                            if (!mounted) return;
                            if (success) {
                              context.go('/home');
                            } else if (vm.errorMessage != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(vm.errorMessage!),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          },
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (vm.isAuthorizing)
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.textPrimary,
                                ),
                              ),
                            )
                          else
                            const GoogleIcon(size: 20),
                          const SizedBox(width: 10),
                          Text(
                            vm.isAuthorizing
                                ? 'Signing in with Google...'
                                : 'Sign in with Google',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 1000.ms),
              if (AppConstants.appleSignInEnabled) ...[
                const SizedBox(height: 12),
                _SocialLoginButton(
                  icon: Icons.phone_iphone,
                  label: vm.isAuthorizing
                      ? 'Signing in with Apple...'
                      : 'Sign in with Apple',
                  onPressed: vm.isAuthorizing
                      ? null
                      : () async {
                          final success = await vm.signInWithApple();
                          if (!mounted) return;
                          if (success) {
                            context.go('/home');
                          } else if (vm.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(vm.errorMessage!),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        },
                ).animate().fadeIn(delay: 1050.ms),
              ],
              const Spacer(),
              // Footer Toggle
              Center(
                child: Text.rich(
                  TextSpan(
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    children: [
                      const TextSpan(text: "Don't have an account? "),
                      TextSpan(
                        text: 'Sign up',
                        style: const TextStyle(
                          color: AppColors.cyanNeon,
                          fontWeight: FontWeight.w600,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => context.push('/register'),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool obscureText = false,
    bool isPassword = false,
    VoidCallback? onToggle,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.outline,
                ),
            prefixIcon: Icon(icon, color: AppColors.cyanNeon, size: 20),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 48, minHeight: 48),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      obscureText ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onPressed: onToggle,
                  )
                : null,
            filled: true,
            fillColor: AppColors.surfaceContainer,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.glassBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          ),
        ),
      ],
    );
  }
}

class _GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final bool isLoading;

  const _GradientButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed != null ? AppColors.primaryGradient : null,
          color: onPressed == null ? AppColors.textMuted : null,
          borderRadius: BorderRadius.circular(16),
          boxShadow: onPressed != null
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: onPressed,
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.onPrimary),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.onPrimary,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Icon(icon, color: AppColors.onPrimary, size: 20),
                  ],
                ),
        ),
      ),
    );
  }
}

class _SocialLoginButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _SocialLoginButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      borderRadius: 16,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.textPrimary, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.textPrimary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
