import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/panorama_bottom_nav.dart';
import '../viewmodels/viewmodels.dart';

class HomeDashboardView extends StatelessWidget {
  const HomeDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final userName = context.watch<AuthViewModel>().user?.displayName;
    final firstName = (userName != null && userName.trim().isNotEmpty)
        ? userName.trim().split(' ').first
        : 'Alex';

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      bottomNavigationBar: const PanoramaBottomNav(currentIndex: 0),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Greeting + Server Online + Notifications
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back, $firstName',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'PANORAMA AI',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineLarge
                                    ?.copyWith(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.35,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(9999),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Server Online',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: AppColors.success,
                                      fontSize: 11,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.outlineVariant),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: AppColors.onSurface,
                              size: 20,
                            ),
                            onPressed: () {},
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.outlineVariant),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            tooltip: 'Sign out',
                            icon: const Icon(
                              Icons.logout_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                            onPressed: () async {
                              await context.read<AuthViewModel>().signOut();
                              if (context.mounted) context.go('/login');
                            },
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 100.ms).slideY(begin: -0.15, end: 0),

                    const SizedBox(height: 24),

                    // Hero Card matching home_dashboard/code.html
                    Container(
                      width: double.infinity,
                      height: 224,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.outlineVariant),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            blurRadius: 28,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/home_hero.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stack) => Container(
                                color: AppColors.surfaceContainer,
                                child: Center(
                                  child: Icon(
                                    Icons.panorama_photosphere_rounded,
                                    size: 64,
                                    color: AppColors.primary.withValues(alpha: 0.5),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.background.withValues(alpha: 0.25),
                                    AppColors.background.withValues(alpha: 0.92),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    'Create New Panorama',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: AppColors.onSurface,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Align and blend multi-frame captures with OpenCV homography in seconds.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                          height: 1.4,
                                        ),
                                  ),
                                  const SizedBox(height: 16),
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.35),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      onPressed: () => context.go('/studio'),
                                      icon: const Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 18,
                                        color: AppColors.onPrimary,
                                      ),
                                      label: Text(
                                        'Start Stitching',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                              color: AppColors.onPrimary,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.15, end: 0),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // Stats Row matching Stitch: Panoramas / Avg Time / HD Exports
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _StatCard(
                      label: 'Panoramas',
                      value: '42',
                      delta: '+6 this wk',
                      color: AppColors.primary,
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.15, end: 0),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'Avg Time',
                      value: '1.8s',
                      delta: 'ORB + GPU',
                      color: AppColors.cyanNeon,
                    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.15, end: 0),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'HD Exports',
                      value: '18',
                      delta: '4K / 8K',
                      color: AppColors.success,
                    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.15, end: 0),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // Recent Projects Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Projects',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    TextButton.icon(
                      onPressed: () => context.go('/gallery'),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.cyanNeon,
                      ),
                      label: Text(
                        'View All',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.cyanNeon,
                            ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 700.ms),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // Horizontal Recent Projects Carousel
            SliverToBoxAdapter(
              child: SizedBox(
                height: 204,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _RecentProjectCard(
                      imagePath: 'assets/images/home_recent_1.png',
                      badge: '8K',
                      title: 'Tokyo Bay Skyline',
                      subtitle: 'Today, 14:20 • 7 frames',
                      onTap: () => context.push('/result/pano_01'),
                    ).animate().fadeIn(delay: 800.ms).slideX(begin: 0.15, end: 0),
                    const SizedBox(width: 14),
                    _RecentProjectCard(
                      imagePath: 'assets/images/home_recent_2.png',
                      badge: '4K',
                      title: 'Red Rock Canyon',
                      subtitle: 'Dec 19 • 5 frames',
                      onTap: () => context.push('/result/pano_03'),
                    ).animate().fadeIn(delay: 900.ms).slideX(begin: 0.15, end: 0),
                    const SizedBox(width: 14),
                    _RecentProjectCard(
                      imagePath: 'assets/images/studio_frame_1.png',
                      badge: '8K',
                      title: 'Alpine Ridge',
                      subtitle: 'Dec 18 • 6 frames',
                      onTap: () => context.push('/result/pano_02'),
                    ).animate().fadeIn(delay: 1000.ms).slideX(begin: 0.15, end: 0),
                    const SizedBox(width: 14),
                    _RecentProjectCard(
                      imagePath: 'assets/images/studio_frame_2.png',
                      badge: '8K',
                      title: 'Santorini Sunset',
                      subtitle: 'Dec 15 • 8 frames',
                      onTap: () => context.push('/result/pano_04'),
                    ).animate().fadeIn(delay: 1100.ms).slideX(begin: 0.15, end: 0),
                  ],
                ),
              ),
            ),

            // Clearance for floating bottom navigation dock
            const SliverToBoxAdapter(child: SizedBox(height: 112)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String delta;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.delta,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        borderRadius: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              delta,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontSize: 10,
                    fontFamily: 'JetBrains Mono',
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentProjectCard extends StatelessWidget {
  final String imagePath;
  final String badge;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RecentProjectCard({
    required this.imagePath,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 190,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.asset(
                    imagePath,
                    width: 190,
                    height: 116,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      width: 190,
                      height: 116,
                      color: AppColors.surfaceContainerHigh,
                      child: const Center(
                        child: Icon(
                          Icons.panorama_photosphere_rounded,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Text(
                      badge,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 10,
                            color: badge == '8K'
                                ? AppColors.cyanNeon
                                : AppColors.onSurface,
                          ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.share_rounded,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
