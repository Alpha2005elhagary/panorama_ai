import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../viewmodels/viewmodels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';

class StitchResultDetailsView extends StatefulWidget {
  final String projectId;

  const StitchResultDetailsView({super.key, required this.projectId});

  @override
  State<StitchResultDetailsView> createState() => _StitchResultDetailsViewState();
}

class _StitchResultDetailsViewState extends State<StitchResultDetailsView> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  double _zoom = 1.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _zoomIn() {
    setState(() {
      _zoom = (_zoom + 0.3).clamp(1.0, 2.2);
    });
  }

  void _zoomOut() {
    setState(() {
      _zoom = (_zoom - 0.3).clamp(1.0, 2.2);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Contextual Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Row(
                      children: [
                        const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.onSurfaceVariant, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          'Studio',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Stitch Result',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Text(
                      'Complete',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Main Viewer & Telemetry
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // Interactive Panoramic Viewer
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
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
                              Transform.scale(
                                scale: _zoom,
                                child: Image.asset(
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
                                      onTap: _zoomOut,
                                    ),
                                    const SizedBox(width: 4),
                                    _ZoomButton(
                                      icon: Icons.zoom_in_rounded,
                                      onTap: _zoomIn,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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
                  ],
                ),
              ),
            ),
            
            // Bottom Action Bar
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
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
            ),
          ],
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