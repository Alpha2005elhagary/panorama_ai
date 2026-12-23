import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/project_image.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/panorama_bottom_nav.dart';
import '../../data/models/panorama_project.dart';
import '../viewmodels/viewmodels.dart';

class GalleryView extends StatefulWidget {
  const GalleryView({super.key});

  @override
  State<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<GalleryView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    GalleryViewModel vm,
    PanoramaProject project,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        title: const Text('Delete panorama?'),
        content: Text(
          'Remove "${project.title}" from your gallery on this device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await vm.deleteProject(project.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${project.title}'),
        backgroundColor: AppColors.surfaceContainerHigh,
        action: SnackBarAction(
          label: 'UNDO',
          textColor: AppColors.cyanNeon,
          onPressed: () => vm.saveProject(project),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      bottomNavigationBar: const PanoramaBottomNav(currentIndex: 2),
      body: SafeArea(
        bottom: false,
        child: Consumer<GalleryViewModel>(
          builder: (context, galleryVM, child) {
            final filtered = galleryVM.filteredProjects;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header matching history_gallery/code.html
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            galleryVM.query.isNotEmpty ||
                                    galleryVM.filter != GalleryFilter.all
                                ? '${filtered.length} of ${galleryVM.projects.length} stitched outputs'
                                : '${filtered.length} stitched outputs',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontFamily: 'JetBrains Mono',
                                    ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'History & Gallery',
                            style: Theme.of(context)
                                .textTheme
                                .headlineLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Refresh gallery',
                        onPressed: () async {
                          await galleryVM.loadProjects();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Gallery refreshed'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceContainer,
                          side: BorderSide(color: AppColors.outlineVariant),
                          shape: const CircleBorder(),
                        ),
                        icon: const Icon(
                          Icons.refresh_rounded,
                          size: 20,
                          color: AppColors.cyanNeon,
                        ),
                      ),
                    ],
                  ),
                ),

                // Search & Filter
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (value) {
                            setState(() {});
                            galleryVM.setQuery(value);
                          },
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.onSurface),
                          decoration: InputDecoration(
                            hintText: 'Search panoramas or modes...',
                            hintStyle: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textMuted),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.textMuted,
                            ),
                            suffixIcon: _searchCtrl.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() {});
                                      galleryVM.setQuery('');
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: AppColors.textMuted,
                                      size: 20,
                                    ),
                                  ),
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _FilterChip(
                            label: 'All',
                            isSelected: galleryVM.filter == GalleryFilter.all,
                            onTap: () => galleryVM.setFilter(GalleryFilter.all),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Favorites',
                            isSelected:
                                galleryVM.filter == GalleryFilter.favorites,
                            onTap: () =>
                                galleryVM.setFilter(GalleryFilter.favorites),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Recent',
                            isSelected:
                                galleryVM.filter == GalleryFilter.recent,
                            onTap: () =>
                                galleryVM.setFilter(GalleryFilter.recent),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Empty State matching gallery_empty_actions/code.html
                if (filtered.isEmpty)
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainer,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: AppColors.outlineVariant),
                              ),
                              child: const Icon(
                                Icons.panorama_photosphere_rounded,
                                color: AppColors.textMuted,
                                size: 36,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'No Panoramas Yet',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(color: AppColors.onSurface),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No panoramas yet. Tap below to create your first one!',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 24),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () => context.go('/studio'),
                                icon: const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 18,
                                  color: AppColors.onPrimary,
                                ),
                                label: Text(
                                  'Open Stitching Studio',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(color: AppColors.onPrimary),
                                ),
                              ),
                            ),
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.primary,
                      backgroundColor: AppColors.surfaceContainerHigh,
                      onRefresh: () => galleryVM.loadProjects(),
                      child: GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.86,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final project = filtered[index];

                          return _GalleryProjectCard(
                            project: project,
                            onTap: () => context.push('/result/${project.id}'),
                            onDelete: () =>
                                _confirmDelete(context, galleryVM, project),
                            onFavorite: () async {
                              final wasFavorite = project.isFavorite;
                              await galleryVM.toggleFavorite(project.id);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 1),
                                  content: Text(
                                    wasFavorite
                                        ? 'Removed from favorites'
                                        : 'Added to favorites',
                                  ),
                                  backgroundColor:
                                      AppColors.surfaceContainerHigh,
                                ),
                              );
                            },
                            onShare: () async {
                              try {
                                await sharePanoramaProject(project);
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Sharing is not available on this device.'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              }
                            },
                          )
                              .animate()
                              .fadeIn(delay: (index * 80).ms)
                              .slideY(begin: 0.08, end: 0);
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isSelected ? AppColors.onPrimary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
        ),
      ),
    );
  }
}

class _GalleryProjectCard extends StatelessWidget {
  final PanoramaProject project;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onFavorite;
  final VoidCallback onShare;

  const _GalleryProjectCard({
    required this.project,
    required this.onTap,
    required this.onDelete,
    required this.onFavorite,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with non-overlapping resolution badge (left) & favorite (right)
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                    child: ProjectImageView(
                      project: project,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      fallback: () => const ProjectImageFallback(),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Text(
                        project.resolutionLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 10,
                              color: project.resolutionLabel == '8K'
                                  ? AppColors.cyanNeon
                                  : AppColors.onSurface,
                            ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onFavorite,
                      child: GlassCard(
                        padding: const EdgeInsets.all(6),
                        borderRadius: 9999,
                        child: Icon(
                          project.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: project.isFavorite
                              ? AppColors.error
                              : AppColors.onSurface,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Title, metadata & more_vert menu (matching history_gallery/code.html)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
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
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${project.frameCount}f • ${project.formattedDate} • ${project.modeLabel}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,
                                    fontFamily: 'JetBrains Mono',
                                  ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                    color: AppColors.surfaceContainerHigh,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (value) {
                      if (value == 'favorite') onFavorite();
                      if (value == 'share') onShare();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'favorite',
                        child: Row(
                          children: [
                            Icon(
                              project.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              project.isFavorite
                                  ? 'Remove favorite'
                                  : 'Add to favorites',
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'share',
                        child: Row(
                          children: [
                            Icon(Icons.share_rounded, size: 18),
                            SizedBox(width: 10),
                            Text('Share'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: AppColors.error,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Delete',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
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
