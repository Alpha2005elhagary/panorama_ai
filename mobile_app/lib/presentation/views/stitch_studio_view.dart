import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../viewmodels/viewmodels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/panorama_bottom_nav.dart';

class StitchStudioView extends StatefulWidget {
  const StitchStudioView({super.key});

  @override
  State<StitchStudioView> createState() => _StitchStudioViewState();
}

class _StitchStudioViewState extends State<StitchStudioView> {
  bool _showConfig = true;
  bool _showResultPreview = false;
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      bottomNavigationBar: const PanoramaBottomNav(currentIndex: 1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.onSurface, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: Text(
          'Stitching Studio',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.panorama_rounded, color: AppColors.onSurface, size: 24),
            onPressed: () => setState(() => _showResultPreview = !_showResultPreview),
            tooltip: 'Preview Result',
          ),
        ],
      ),
      body: Consumer<StudioViewModel>(
        builder: (context, stitchVM, child) {
          if (_showResultPreview) {
            return _buildResultPreview(stitchVM);
          }
          
          return Column(
            children: [
              // Multi-Image Selection Dock
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Input Frames (3)',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            'Drag to reorder',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                              fontFamily: 'JetBrains Mono',
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 2x2 Grid with design assets
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 4 / 3,
                          ),
                          itemCount: 4, // 3 frames + 1 add button
                          itemBuilder: (context, index) {
                            final frameAssets = [
                              'assets/images/studio_frame_1.png',
                              'assets/images/studio_frame_2.png',
                              'assets/images/studio_frame_3.png',
                            ];
                            
                            if (index == 3) {
                              // Add Images Dashed Card
                              return GestureDetector(
                                onTap: () {},
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainer.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.outlineVariant.withValues(alpha: 0.5),
                                      width: 1,
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.photo_camera_rounded, color: AppColors.cyanNeon, size: 24),
                                          const SizedBox(width: 4),
                                          Icon(Icons.add_photo_alternate_rounded, color: AppColors.cyanNeon, size: 24),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Add Images',
                                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                          color: AppColors.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Camera or Gallery',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            
                            // Frame cards with design assets
                            return Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainer,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.outlineVariant),
                                  ),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                          child: Stack(
                                            children: [
                                              Image.asset(
                                                frameAssets[index],
                                                width: double.infinity,
                                                height: double.infinity,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stack) => Container(
                                                  color: Colors.grey[900],
                                                  child: const Icon(Icons.image, color: Colors.grey),
                                                ),
                                              ),
                                              // Frame number badge
                                              Positioned(
                                                top: 12,
                                                left: 12,
                                                child: Container(
                                                  width: 24,
                                                  height: 24,
                                                  decoration: const BoxDecoration(
                                                    color: AppColors.primary,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      '${index + 1}',
                                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                        color: AppColors.onPrimary,
                                                        fontFamily: 'JetBrains Mono',
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              // Remove button
                                              Positioned(
                                                top: 12,
                                                right: 12,
                                                child: Container(
                                                  width: 28,
                                                  height: 28,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.background.withValues(alpha: 0.8),
                                                    shape: BoxShape.circle,
                                                    border: Border.all(color: AppColors.outlineVariant),
                                                  ),
                                                  child: Icon(Icons.close_rounded, color: AppColors.onSurface, size: 16),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'IMG_40${index + 1}',
                                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                fontFamily: 'JetBrains Mono',
                                                color: AppColors.onSurface,
                                              ),
                                            ),
                                            Icon(Icons.drag_indicator_rounded, color: AppColors.onSurface, size: 20),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Configuration Section
              Padding(
                padding: const EdgeInsets.all(20),
                child: GlassCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Toggle Header
                      GestureDetector(
                        onTap: () => setState(() => _showConfig = !_showConfig),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.tune_rounded, color: AppColors.cyanNeon, size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  'Stitching Configuration',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              _showConfig ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                              color: AppColors.onSurfaceVariant,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                      
                      if (_showConfig) ...[
                        const SizedBox(height: 20),
                        // Mode Selector
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Projection Mode',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _ModeChip(
                                  label: 'Affine',
                                  isSelected: false,
                                  onTap: () {},
                                ),
                                _ModeChip(
                                  label: 'Perspective (Homography)',
                                  isSelected: true,
                                  onTap: () {},
                                ),
                                _ModeChip(
                                  label: 'OpenCV Scans',
                                  isSelected: false,
                                  onTap: () {},
                                ),
                                _ModeChip(
                                  label: 'Planar',
                                  isSelected: false,
                                  onTap: () {},
                                ),
                              ],
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Resolution Selector
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Output Resolution',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _ModeChip(
                                  label: 'Original',
                                  isSelected: true,
                                  onTap: () {},
                                ),
                                _ModeChip(
                                  label: 'Balanced (1080p)',
                                  isSelected: false,
                                  onTap: () {},
                                ),
                                _ModeChip(
                                  label: 'Fast Preview',
                                  isSelected: false,
                                  onTap: () {},
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              
              // Primary Action Button
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: DecoratedBox(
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
                      onPressed: _isProcessing ? null : () async {
                        setState(() => _isProcessing = true);
                        await Future.delayed(const Duration(seconds: 2));
                        if (mounted) {
                          setState(() {
                            _isProcessing = false;
                            _showResultPreview = true;
                          });
                        }
                      },
                      child: _isProcessing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.onPrimary),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.auto_awesome_rounded, color: AppColors.onPrimary, size: 24),
                                const SizedBox(width: 8),
                                Text(
                                  'Stitch Images Now',
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: AppColors.onPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildResultPreview(StudioViewModel stitchVM) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => setState(() => _showResultPreview = false),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.onSurfaceVariant, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      'Back to Frames',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '1.74s • 2,480 pts',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontFamily: 'JetBrains Mono',
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Interactive Panoramic Viewer
          Container(
            height: 256,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Image.asset(
                    'assets/images/studio_result_preview.png',
                    width: double.infinity,
                    height: double.infinity,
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
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Text(
                        '7680 × 2160 px',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontFamily: 'JetBrains Mono',
                          color: AppColors.cyanNeon,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Row(
                      children: [
                        _ZoomButton(
                          icon: Icons.zoom_out_rounded,
                          onTap: () {},
                        ),
                        const SizedBox(width: 4),
                        _ZoomButton(
                          icon: Icons.zoom_in_rounded,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Telemetry Details Card
          GlassCard(
            padding: const EdgeInsets.all(20),
            borderRadius: 16,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _TelemetryItem(
                        label: 'Keypoints Matched',
                        value: '2,480 ORB pts',
                        valueColor: AppColors.cyanNeon,
                      ),
                    ),
                    Expanded(
                      child: _TelemetryItem(
                        label: 'Processing Time',
                        value: '1.74s',
                        valueColor: AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _TelemetryItem(
                        label: 'Projection',
                        value: 'Homography',
                        valueColor: AppColors.onSurface,
                      ),
                    ),
                    Expanded(
                      child: _TelemetryItem(
                        label: 'Source Frames',
                        value: '3 frames',
                        valueColor: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Bottom Action Bar
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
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
                onPressed: () {},
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.download_rounded, color: AppColors.onPrimary, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Save to Local Gallery',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  borderRadius: 16,
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.share_rounded, color: AppColors.onSurface, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            'Share',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  borderRadius: 16,
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline_rounded, color: AppColors.onSurface, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            'View Details',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.2) : AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _TelemetryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _TelemetryItem({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontFamily: 'JetBrains Mono',
            color: valueColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ZoomButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.85),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Icon(icon, color: AppColors.onSurface, size: 20),
      ),
    );
  }
}