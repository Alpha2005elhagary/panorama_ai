import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../viewmodels/viewmodels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/notification_service.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/panorama_bottom_nav.dart';
import '../../core/widgets/project_image.dart';
import '../../superwall_setup.dart';
import '../../data/models/panorama_project.dart';

class StitchStudioView extends StatefulWidget {
  StitchStudioView({super.key});

  @override
  State<StitchStudioView> createState() => _StitchStudioViewState();
}

class _StitchStudioViewState extends State<StitchStudioView> {
  bool _showConfig = false;
  bool _showResultPreview = false;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      bottomNavigationBar: PanoramaBottomNav(currentIndex: 1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.onSurface, size: 20),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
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
            icon: Icon(Icons.panorama_rounded,
                color: AppColors.onSurface, size: 24),
            onPressed: () =>
                setState(() => _showResultPreview = !_showResultPreview),
            tooltip: 'Preview Result',
          ),
        ],
      ),
      body: Consumer<StudioViewModel>(
        builder: (context, stitchVM, child) {
          if (_showResultPreview) {
            return _buildResultPreview(stitchVM);
          }

          final frames = stitchVM.selectedFrames;
          final showAddCard = frames.length < 6;
          final itemCount = frames.length + (showAddCard ? 1 : 0);

          final gridRows = (itemCount / 2).ceil();

          return SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 120),
            child: Column(
              children: [
                // Multi-Image Selection Dock
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Input Frames (${frames.length}/6)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            frames.length < 2 ? 'Add 2+ photos' : 'Add more',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontFamily: 'JetBrains Mono',
                                ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: itemCount == 0
                          ? _buildEmptyFrames(stitchVM)
                          : SizedBox(
                              height: gridRows * 152.0 + (gridRows - 1) * 12,
                              child: GridView.builder(
                                physics: NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 4 / 3,
                                ),
                                itemCount: itemCount,
                                itemBuilder: (context, index) {
                                  if (index >= frames.length) {
                                    return _buildAddCard(stitchVM);
                                  }
                                  return _buildFrameCard(
                                      context, stitchVM, index, frames[index]);
                                },
                              ),
                            ),
                    ),
                  ],
                ),

                // Configuration Section
                Padding(
                  padding: EdgeInsets.all(20),
                  child: GlassCard(
                    padding: EdgeInsets.all(20),
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () =>
                              setState(() => _showConfig = !_showConfig),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(Icons.tune_rounded,
                                        color: AppColors.cyanNeon, size: 24),
                                    SizedBox(width: 12),
                                    Flexible(
                                      child: Text(
                                        'Stitching Configuration',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.onSurface,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                _showConfig
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                                color: AppColors.onSurfaceVariant,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                        if (_showConfig) ...[
                          SizedBox(height: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Projection Mode',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                              ),
                              SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _ModeChip(
                                    label: 'Affine',
                                    isSelected:
                                        stitchVM.mode == StitchMode.affine,
                                    onTap: () =>
                                        stitchVM.setMode(StitchMode.affine),
                                  ),
                                  _ModeChip(
                                    label: 'Perspective (Homography)',
                                    isSelected:
                                        stitchVM.mode == StitchMode.homography,
                                    onTap: () =>
                                        stitchVM.setMode(StitchMode.homography),
                                  ),
                                  _ModeChip(
                                    label: 'OpenCV Scans',
                                    isSelected:
                                        stitchVM.mode == StitchMode.openCvScans,
                                    onTap: () => stitchVM
                                        .setMode(StitchMode.openCvScans),
                                  ),
                                  _ModeChip(
                                    label: 'Planar',
                                    isSelected:
                                        stitchVM.mode == StitchMode.planar,
                                    onTap: () =>
                                        stitchVM.setMode(StitchMode.planar),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 24),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Output Resolution',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                              ),
                              SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _ModeChip(
                                    label: 'Original',
                                    isSelected: stitchVM.resolution ==
                                        StitchResolution.original,
                                    onTap: () => stitchVM.setResolution(
                                        StitchResolution.original),
                                  ),
                                  _ModeChip(
                                    label: 'Balanced (1080p)',
                                    isSelected: stitchVM.resolution ==
                                        StitchResolution.balanced1080p,
                                    onTap: () => stitchVM.setResolution(
                                        StitchResolution.balanced1080p),
                                  ),
                                  _ModeChip(
                                    label: 'Fast Preview',
                                    isSelected: stitchVM.resolution ==
                                        StitchResolution.fastPreview,
                                    onTap: () => stitchVM.setResolution(
                                        StitchResolution.fastPreview),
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
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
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
                            offset: Offset(0, 8),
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
                        onPressed: stitchVM.isProcessing ||
                                stitchVM.selectedFrames.length < 2
                            ? null
                            : () async {
                                final ok = await stitchVM.startStitching();
                                if (!context.mounted) return;
                                if (ok) {
                                  await context.read<GalleryViewModel>().loadProjects();
                                  await context.read<SettingsViewModel>().refreshStorage();
                                  unawaited(NotificationService.instance.show(
                                    title: 'Panorama ready',
                                    body: 'Your panorama has been stitched and saved.',
                                  ));
                                  _showMessage('Panorama stitched and saved.');
                                } else {
                                  _showMessage(
                                    stitchVM.errorMessage ??
                                        'Stitching failed.',
                                    isError: true,
                                  );
                                }
                              },
                        child: stitchVM.isProcessing
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.onPrimary),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.auto_awesome_rounded,
                                      color: AppColors.onPrimary, size: 24),
                                  SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      stitchVM.selectedFrames.length < 2
                                          ? 'Add at least 2 frames'
                                          : 'Stitch ${stitchVM.selectedFrames.length} Frames Now',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: AppColors.onPrimary,
                                            fontWeight: FontWeight.bold,
                                          ),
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
          );
        },
      ),
    );
  }

  Widget _buildEmptyFrames(StudioViewModel stitchVM) {
    return Center(
      child: GestureDetector(
        onTap: () async {
          final added = await stitchVM.pickImages();
          if (!mounted) return;
          if (!added && stitchVM.errorMessage != null) {
            _showMessage(stitchVM.errorMessage!, isError: true);
          }
        },
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate_rounded,
                  color: AppColors.cyanNeon, size: 48),
              SizedBox(height: 12),
              Text(
                'Add overlapping frames',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: AppColors.onSurface),
              ),
              SizedBox(height: 6),
              Text(
                'Pick 2 photos from your device to stitch into a panorama.',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.onSurfaceVariant),
              ),
              SizedBox(height: 16),
              Text(
                'Choose Images',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: AppColors.cyanNeon),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddCard(StudioViewModel stitchVM) {
    return GestureDetector(
      onTap: () async {
        final added = await stitchVM.pickImages();
        if (!mounted) return;
        if (!added && stitchVM.errorMessage != null) {
          _showMessage(stitchVM.errorMessage!, isError: true);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.outlineVariant.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.photo_camera_rounded,
                    color: AppColors.cyanNeon, size: 24),
                SizedBox(width: 4),
                Icon(Icons.add_photo_alternate_rounded,
                    color: AppColors.cyanNeon, size: 24),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Add Images',
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: AppColors.onSurface),
            ),
            SizedBox(height: 4),
            Text(
              'Camera or Gallery',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFrameCard(
      BuildContext context, StudioViewModel stitchVM, int index, String path) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(16)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      color: AppColors.surfaceContainerHigh,
                      child: Icon(Icons.broken_image_rounded,
                          color: AppColors.textMuted),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.onPrimary,
                                    fontFamily: 'JetBrains Mono',
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => stitchVM.removeFrame(index),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.background.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Icon(Icons.close_rounded,
                            color: AppColors.onSurface, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    stitchVM.frameName(index),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontFamily: 'JetBrains Mono',
                          color: AppColors.onSurface,
                        ),
                  ),
                ),
                Icon(Icons.drag_indicator_rounded,
                    color: AppColors.onSurface, size: 20),
              ],
            ),
          ),
          SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _shareResult(StudioViewModel stitchVM) async {
    final project = stitchVM.lastProject;
    if (project == null) {
      _showMessage('Stitch frames first to share a result.', isError: true);
      return;
    }
    try {
      await sharePanoramaProject(project);
    } catch (_) {
      _showMessage('Sharing is not available on this device.', isError: true);
    }
  }

  Widget _buildResultPreview(StudioViewModel stitchVM) {
    final project = stitchVM.lastProject;
    final result = stitchVM.lastResult;
    final keypoints = project?.keypoints ?? 0;
    final seconds = project?.processingSeconds ?? 0;
    final frames = project?.frameCount ?? stitchVM.selectedFrames.length;

    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showResultPreview = false),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_back_ios_new_rounded,
                          color: AppColors.onSurfaceVariant, size: 20),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Back to Frames',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8),
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: Text(
                  project != null
                      ? '${seconds.toStringAsFixed(2)}s • ${_formatKeypoints(keypoints)} pts'
                      : 'Preview',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontFamily: 'JetBrains Mono',
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          Container(
            height: 256,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Transform.scale(
                    scale: stitchVM.zoom.toDouble(),
                    child: project != null
                        ? ProjectImageView(
                            project: project,
                            fit: BoxFit.cover,
                            fallback: () => _previewFallback(),
                          )
                        : _previewFallback(),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Text(
                        project?.dimensions ?? 'Stitched preview',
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
                            onTap: stitchVM.zoomOut),
                        SizedBox(width: 4),
                        _ZoomButton(
                            icon: Icons.zoom_in_rounded,
                            onTap: stitchVM.zoomIn),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 24),
          GlassCard(
            padding: EdgeInsets.all(20),
            borderRadius: 16,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _TelemetryItem(
                        label: 'Keypoints Matched',
                        value: '${_formatKeypoints(keypoints)} ORB pts',
                        valueColor: AppColors.cyanNeon,
                      ),
                    ),
                    Expanded(
                      child: _TelemetryItem(
                        label: 'Processing Time',
                        value: '${seconds.toStringAsFixed(2)}s',
                        valueColor: AppColors.success,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _TelemetryItem(
                        label: 'Projection',
                        value: project?.modeLabel ?? stitchVM.mode.name,
                        valueColor: AppColors.onSurface,
                      ),
                    ),
                    Expanded(
                      child: _TelemetryItem(
                        label: 'Source Frames',
                        value: '$frames frames',
                        valueColor: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 24),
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
                    offset: Offset(0, 8),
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
                  if (project == null) {
                    _showMessage('Stitch frames first to save a panorama.',
                        isError: true);
                    return;
                  }
                  await context.read<GalleryViewModel>().saveProject(project);
                  recordProjectSavedEvent();
                  if (!mounted) return;
                  _showMessage('Panorama saved to your gallery.');
                  context.go('/gallery');
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.download_rounded,
                        color: AppColors.onPrimary, size: 24),
                    SizedBox(width: 8),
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
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GlassCard(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  borderRadius: 16,
                  child: InkWell(
                    onTap: () => _shareResult(stitchVM),
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.share_rounded,
                              color: AppColors.onSurface, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Share',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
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
              SizedBox(width: 12),
              Expanded(
                child: GlassCard(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  borderRadius: 16,
                  child: InkWell(
                    onTap: () {
                      if (project != null) {
                        context.push('/result/${project.id}', extra: project);
                      } else if (result == null) {
                        _showMessage('Stitch two images first.', isError: true);
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline_rounded,
                              color: AppColors.onSurface, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'View Details',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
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

  Widget _previewFallback() {
    return Image.asset(
      'assets/images/studio_result_preview.png',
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
    );
  }

  String _formatKeypoints(int value) {
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toString();
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  _ModeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color:
                    isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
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

  _TelemetryItem({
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
        SizedBox(height: 4),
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

  _ZoomButton({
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
