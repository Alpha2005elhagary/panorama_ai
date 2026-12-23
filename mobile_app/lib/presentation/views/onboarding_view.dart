import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../di/service_locator.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  final List<_OnboardingPage> _pages = [
    _OnboardingPage(
      title: 'Capture Every Perspective',
      subtitle: 'Select overlapping wide-angle frames from your camera or gallery with instant slot ordering.',
      imagePath: 'assets/images/onboarding_1.png',
    ),
    _OnboardingPage(
      title: 'Smart Computer Vision Stitching',
      subtitle: 'Automatic ORB/SIFT keypoint detection, homography alignment, and multi-band blending powered by OpenCV.',
      imagePath: 'assets/images/onboarding_2.png',
    ),
    _OnboardingPage(
      title: 'Export & Relive in High Fidelity',
      subtitle: 'Inspect every detail with interactive pan and zoom, then export to local storage or sync to your server.',
      imagePath: 'assets/images/onboarding_3.png',
      badge: '8K ULTRA-HD',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    await ServiceLocator.localStorage.saveOnboardingSeen();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            children: [
              // Top Bar with Skip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '0${_currentPage + 1} / 0${_pages.length}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontFamily: 'JetBrains Mono',
                      color: AppColors.cyanNeon,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: TextButton(
                      onPressed: _finishOnboarding,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                      child: Text(
                        'Skip',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 100.ms).slideY(begin: -0.2, end: 0),

              // Step Content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Image container
                        Expanded(
                          flex: 3,
                          child: Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.outlineVariant),
                                  color: AppColors.surfaceContainer,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.asset(
                                    page.imagePath,
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stack) {
                                      return Container(
                                        color: AppColors.surfaceContainer,
                                        child: Center(
                                          child: Icon(
                                            Icons.panorama_photosphere_rounded,
                                            size: 80,
                                            color: AppColors.primary.withValues(alpha: 0.5),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              if (page.badge != null)
                                Positioned(
                                  top: 12,
                                  left: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.background.withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(9999),
                                      border: Border.all(color: AppColors.outlineVariant),
                                    ),
                                    child: Text(
                                      page.badge!,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        fontFamily: 'JetBrains Mono',
                                        color: AppColors.cyanNeon,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Text content
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            letterSpacing: -0.35,
                          ),
                        ).animate()
                          .fadeIn(delay: (index * 200 + 300).ms, duration: 600.ms)
                          .slideY(begin: 0.3, end: 0),
                        const SizedBox(height: 12),
                        Text(
                          page.subtitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ).animate()
                          .fadeIn(delay: (index * 200 + 600).ms, duration: 600.ms)
                          .slideY(begin: 0.3, end: 0),
                      ],
                    );
                  },
                ),
              ),

              // Bottom Controls
              Column(
                children: [
                  // Indicator Pills
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 32 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.cyanNeon : AppColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  // Next / Get Started Button
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _currentPage == _pages.length - 1
                        ? SizedBox(
                            key: const ValueKey('get_started'),
                            width: double.infinity,
                            height: 56,
                            child: _GradientButton(
                              onPressed: _nextPage,
                              icon: Icons.auto_awesome,
                              label: 'Get Started',
                            ),
                          )
                        : SizedBox(
                            key: const ValueKey('next'),
                            width: double.infinity,
                            height: 56,
                            child: _GradientButton(
                              onPressed: _nextPage,
                              icon: Icons.arrow_forward,
                              label: 'Next Step',
                            ),
                          ),
                  ),
                ],
              ).animate().fadeIn(delay: 1200.ms).slideY(begin: 0.2, end: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final String title;
  final String subtitle;
  final String imagePath;
  final String? badge;

  const _OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    this.badge,
  });
}

class _GradientButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  const _GradientButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onPressed,
        child: Row(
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
    );
  }
}
