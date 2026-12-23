import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/panorama_bottom_nav.dart';
import '../../core/widgets/project_image.dart';
import '../../data/models/panorama_project.dart';
import '../viewmodels/viewmodels.dart';

class HomeDashboardView extends StatefulWidget {
  const HomeDashboardView({super.key});

  @override
  State<HomeDashboardView> createState() => _HomeDashboardViewState();
}

class _HomeDashboardViewState extends State<HomeDashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SettingsViewModel>().ensureLoaded();
      }
    });
  }

  Future<void> _shareProject(PanoramaProject project) async {
    try {
      await sharePanoramaProject(project);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sharing is not available on this device.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _openActivitySheet(
    BuildContext context,
    List<PanoramaProject> projects, {
    bool showPerformance = false,
  }) {
    final total = projects.length;
    final avg = total == 0
        ? 0.0
        : projects.fold<double>(0, (sum, p) => sum + p.processingSeconds) /
            total;
    final fastest = total == 0
        ? 0.0
        : projects
            .map((p) => p.processingSeconds)
            .reduce((a, b) => a < b ? a : b);
    final slowest = total == 0
        ? 0.0
        : projects
            .map((p) => p.processingSeconds)
            .reduce((a, b) => a > b ? a : b);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainer,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final recent = projects.take(8).toList();
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.outlineVariant,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          showPerformance
                              ? 'Stitching Performance'
                              : 'Recent Activity',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      Text(
                        '$total panoramas',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.cyanNeon,
                              fontFamily: 'JetBrains Mono',
                            ),
                      ),
                    ],
                  ),
                  if (showPerformance && total > 0) ...[
                    const SizedBox(height: 14),
                    GlassCard(
                      padding: const EdgeInsets.all(14),
                      borderRadius: 14,
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniMetric(
                              label: 'Average',
                              value: '${avg.toStringAsFixed(2)}s',
                              color: AppColors.cyanNeon,
                            ),
                          ),
                          Expanded(
                            child: _MiniMetric(
                              label: 'Fastest',
                              value: '${fastest.toStringAsFixed(2)}s',
                              color: AppColors.success,
                            ),
                          ),
                          Expanded(
                            child: _MiniMetric(
                              label: 'Slowest',
                              value: '${slowest.toStringAsFixed(2)}s',
                              color: AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (recent.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'No activity yet. Stitch your first panorama to see it here.',
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: recent.length,
                        separatorBuilder: (_, __) => Divider(
                          color: AppColors.outlineVariant,
                          height: 1,
                        ),
                        itemBuilder: (context, index) {
                          final p = recent[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.panorama_photosphere_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              p.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            subtitle: Text(
                              '${p.modeLabel} • ${p.frameCount} frames • ${p.formattedDate}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontFamily: 'JetBrains Mono',
                                  ),
                            ),
                            trailing: Text(
                              '${p.processingSeconds.toStringAsFixed(2)}s',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: AppColors.cyanNeon,
                                    fontFamily: 'JetBrains Mono',
                                  ),
                            ),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              context.push('/result/${p.id}');
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final galleryVM = context.watch<GalleryViewModel>();
    final settingsVM = context.watch<SettingsViewModel>();

    final userName = authVM.user?.displayName;
    final firstName = (userName != null && userName.trim().isNotEmpty)
        ? userName.trim().split(' ').first
        : 'there';

    final projects = galleryVM.projects;
    final total = projects.length;
    final avgSeconds = total == 0
        ? 0.0
        : projects.fold<double>(0, (sum, p) => sum + p.processingSeconds) /
            total;
    final hdExports = projects
        .where((p) => p.resolutionLabel == '4K' || p.resolutionLabel == '8K')
        .length;
    final recent = projects.take(4).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      bottomNavigationBar: const PanoramaBottomNav(currentIndex: 0),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surfaceContainerHigh,
          onRefresh: () async {
            await context.read<GalleryViewModel>().loadProjects();
            await context.read<SettingsViewModel>().refresh();
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Greeting + Notifications + Sign out
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome back, $firstName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'PANORAMA AI',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineLarge
                                        ?.copyWith(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.35,
                                        ),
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
                              border:
                                  Border.all(color: AppColors.outlineVariant),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  tooltip: 'Recent activity',
                                  icon: const Icon(
                                    Icons.notifications_none_rounded,
                                    color: AppColors.onSurface,
                                    size: 20,
                                  ),
                                  onPressed: () =>
                                      _openActivitySheet(context, projects),
                                ),
                                if (projects.isNotEmpty)
                                  Positioned(
                                    top: 9,
                                    right: 9,
                                    child: Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.cyanNeon,
                                        shape: BoxShape.circle,
                                      ),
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
                              border:
                                  Border.all(color: AppColors.outlineVariant),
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
                      )
                          .animate()
                          .fadeIn(delay: 100.ms)
                          .slideY(begin: -0.15, end: 0),

                      const SizedBox(height: 12),
                      // Live server status pill; tap to re-test the connection.
                      GestureDetector(
                        onTap: () => settingsVM.testConnection(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: (settingsVM.isConnected
                                    ? AppColors.success
                                    : settingsVM.isTesting
                                        ? AppColors.warning
                                        : AppColors.error)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(9999),
                            border: Border.all(
                              color: (settingsVM.isConnected
                                      ? AppColors.success
                                      : settingsVM.isTesting
                                          ? AppColors.warning
                                          : AppColors.error)
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: settingsVM.isConnected
                                      ? AppColors.success
                                      : settingsVM.isTesting
                                          ? AppColors.warning
                                          : AppColors.error,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                settingsVM.isTesting
                                    ? 'Checking Server...'
                                    : settingsVM.isConnected
                                        ? 'Server Online'
                                        : 'Server Offline • Tap to retry',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: settingsVM.isConnected
                                          ? AppColors.success
                                          : settingsVM.isTesting
                                              ? AppColors.warning
                                              : AppColors.error,
                                      fontSize: 11,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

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
                                errorBuilder: (context, error, stack) =>
                                    Container(
                                  color: AppColors.surfaceContainer,
                                  child: Center(
                                    child: Icon(
                                      Icons.panorama_photosphere_rounded,
                                      size: 64,
                                      color: AppColors.primary
                                          .withValues(alpha: 0.5),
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
                                      AppColors.background
                                          .withValues(alpha: 0.25),
                                      AppColors.background
                                          .withValues(alpha: 0.92),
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
                      )
                          .animate()
                          .fadeIn(delay: 250.ms)
                          .slideY(begin: 0.15, end: 0),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 20)),

              // Live stats from the local database
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      _StatCard(
                        label: 'Panoramas',
                        value: '$total',
                        delta: 'saved locally',
                        color: AppColors.primary,
                        onTap: () => context.go('/gallery'),
                      )
                          .animate()
                          .fadeIn(delay: 400.ms)
                          .slideY(begin: 0.15, end: 0),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Avg Time',
                        value: total == 0
                            ? '—'
                            : '${avgSeconds.toStringAsFixed(1)}s',
                        delta: 'view stats',
                        color: AppColors.cyanNeon,
                        onTap: () => _openActivitySheet(
                          context,
                          projects,
                          showPerformance: true,
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 500.ms)
                          .slideY(begin: 0.15, end: 0),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'HD Exports',
                        value: '$hdExports',
                        delta: '4K / 8K',
                        color: AppColors.success,
                        onTap: () => context.go('/gallery'),
                      )
                          .animate()
                          .fadeIn(delay: 600.ms)
                          .slideY(begin: 0.15, end: 0),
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
                      Expanded(
                        child: Text(
                          'Recent Projects',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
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
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: AppColors.cyanNeon,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 700.ms),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              // Horizontal Recent Projects Carousel from real saved projects
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 204,
                  child: recent.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: AppColors.outlineVariant),
                            ),
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.photo_library_outlined,
                                  color: AppColors.textMuted,
                                  size: 32,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No panoramas saved yet',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                          color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () => context.go('/studio'),
                                  child: const Text('Open Stitching Studio'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: recent.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final p = recent[index];
                            return _RecentProjectCard(
                              project: p,
                              onTap: () => context.push('/result/${p.id}'),
                              onShare: () => _shareProject(p),
                              onFavorite: () async {
                                await context
                                    .read<GalleryViewModel>()
                                    .toggleFavorite(p.id);
                              },
                            )
                                .animate()
                                .fadeIn(delay: (800 + index * 100).ms)
                                .slideX(
                                  begin: 0.15,
                                  end: 0,
                                );
                          },
                        ),
                ),
              ),

              // Clearance for floating bottom navigation dock
              const SliverToBoxAdapter(child: SizedBox(height: 112)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontFamily: 'JetBrains Mono',
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String delta;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.delta,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: GlassCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                delta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontSize: 10,
                      fontFamily: 'JetBrains Mono',
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentProjectCard extends StatelessWidget {
  final PanoramaProject project;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final VoidCallback onFavorite;

  const _RecentProjectCard({
    required this.project,
    required this.onTap,
    required this.onShare,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final badge = project.resolutionLabel;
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
                  child: ProjectImageView(
                    project: project,
                    width: 190,
                    height: 116,
                    fit: BoxFit.cover,
                    fallback: () => const ProjectImageFallback(
                      width: 190,
                      height: 116,
                      iconSize: 36,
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
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: onFavorite,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        project.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: project.isFavorite
                            ? AppColors.error
                            : AppColors.onSurface,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.title,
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
                          '${project.formattedDate} • ${project.frameCount} frames',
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
                  IconButton(
                    tooltip: 'Share',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: onShare,
                    icon: const Icon(
                      Icons.share_rounded,
                      color: AppColors.textSecondary,
                      size: 16,
                    ),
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
