import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../viewmodels/viewmodels.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/google_icon.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  final _confirmPwCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _agreeTerms = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    _confirmPwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.arrow_back,
                            color: AppColors.onSurfaceVariant, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          'Back to Sign In',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn().slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 20),
                  Text(
                    'Create Account',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 8),
                  Text(
                    'Set up your PANORAMA AI workspace for cloud and local stitching.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ).animate().fadeIn(delay: 200.ms),
                ],
              ),
              const SizedBox(height: 40),
              // Form
              Column(
                children: [
                  _buildInputField(
                    label: 'Full Name',
                    hint: 'Alex Rivera',
                    icon: Icons.person,
                    controller: _nameCtrl,
                  ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 20),
                  _buildInputField(
                    label: 'Email Address',
                    hint: 'alex.rivera@panorama.ai',
                    icon: Icons.mail,
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                  ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 20),
                  _buildInputField(
                    label: 'Password',
                    hint: 'Create a strong password',
                    icon: Icons.lock,
                    controller: _pwCtrl,
                    obscureText: _obscurePassword,
                    isPassword: true,
                    onToggle: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 8),
                  // Strength Indicator (Static for UI match)
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            _buildStrengthBar(AppColors.success),
                            const SizedBox(width: 4),
                            _buildStrengthBar(AppColors.success),
                            const SizedBox(width: 4),
                            _buildStrengthBar(AppColors.success),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Strong',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.success,
                            ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 550.ms),
                  const SizedBox(height: 20),
                  _buildInputField(
                    label: 'Confirm Password',
                    hint: 'Re-enter password',
                    icon: Icons.verified_user,
                    controller: _confirmPwCtrl,
                    obscureText: true,
                  ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 20),
                  // Terms
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _agreeTerms,
                          onChanged: (val) =>
                              setState(() => _agreeTerms = val ?? false),
                          activeColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'I agree to the PANORAMA AI Terms of Service and Privacy Policy.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 700.ms),
                  const SizedBox(height: 32),
                  // Create Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryToContainer,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () async {
                          final name = _nameCtrl.text.trim();
                          final email = _emailCtrl.text.trim();
                          final password = _pwCtrl.text;
                          if (!_agreeTerms) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Please agree to the Terms of Service.'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }
                          if (password != _confirmPwCtrl.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Passwords do not match.'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }
                          final vm = context.read<AuthViewModel>();
                          final ok = await vm.signUp(name, email, password);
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
                        child: Text(
                          'Create Account',
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: AppColors.onPrimary,
                                  ),
                        ),
                      ),
                    ),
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
                          'or sign up with',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                        ),
                      ),
                      const Expanded(
                          child: Divider(color: AppColors.outlineVariant)),
                    ],
                  ).animate().fadeIn(delay: 850.ms),
                  const SizedBox(height: 20),
                  // Google sign up (Appwrite OAuth2 token flow)
                  SizedBox(
                    width: double.infinity,
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 16),
                      borderRadius: 16,
                      child: InkWell(
                        onTap: authVM.isAuthorizing
                            ? null
                            : () async {
                                final success = await authVM.signInWithGoogle();
                                if (!mounted) return;
                                if (success) {
                                  context.go('/home');
                                } else if (authVM.errorMessage != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(authVM.errorMessage!),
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
                              if (authVM.isAuthorizing)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.textPrimary),
                                  ),
                                )
                              else
                                const GoogleIcon(size: 20),
                              const SizedBox(width: 10),
                              Text(
                                authVM.isAuthorizing
                                    ? 'Signing up with Google...'
                                    : 'Sign up with Google',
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
                  ).animate().fadeIn(delay: 900.ms),
                  if (AppConstants.appleSignInEnabled) ...[
                    const SizedBox(height: 12),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      borderRadius: 16,
                      child: InkWell(
                        onTap: authVM.isAuthorizing
                            ? null
                            : () async {
                                final success = await authVM.signInWithApple();
                                if (!mounted) return;
                                if (success) {
                                  context.go('/home');
                                } else if (authVM.errorMessage != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(authVM.errorMessage!),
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
                              if (authVM.isAuthorizing)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.textPrimary),
                                  ),
                                )
                              else
                                const Icon(Icons.phone_iphone,
                                    color: AppColors.textPrimary, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                authVM.isAuthorizing
                                    ? 'Signing up with Apple...'
                                    : 'Sign up with Apple',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(color: AppColors.textPrimary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 950.ms),
                  ],
                ],
              ),
              const SizedBox(height: 40),
              // Footer
              Center(
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Text.rich(
                    TextSpan(
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                      children: [
                        const TextSpan(text: 'Already have an account? '),
                        TextSpan(
                          text: 'Sign in',
                          style: const TextStyle(
                            color: AppColors.cyanNeon,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 900.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStrengthBar(Color color) {
    return Expanded(
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(99),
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
            prefixIcon: Icon(icon, color: AppColors.onSurfaceVariant, size: 20),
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
              borderSide: BorderSide(color: AppColors.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide:
                  const BorderSide(color: AppColors.electricIndigo, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          ),
        ),
      ],
    );
  }
}
