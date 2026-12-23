import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/panorama_project.dart';
import '../theme/app_colors.dart';

/// Shows a panorama project image from its local file (preferred) or URL.
class ProjectImageView extends StatelessWidget {
  final PanoramaProject project;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget Function() fallback;

  const ProjectImageView({
    super.key,
    required this.project,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final local = project.localPath;
    if (local != null && local.isNotEmpty) {
      final file = File(local);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stack) => _remoteOrFallback(),
        );
      }
    }
    return _remoteOrFallback();
  }

  Widget _remoteOrFallback() {
    final url = project.imageUrl;
    if (url != null && url.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => fallback(),
        errorWidget: (context, url, error) => fallback(),
      );
    }
    return fallback();
  }
}

/// Standard fallback tile for a missing panorama image.
class ProjectImageFallback extends StatelessWidget {
  final double? width;
  final double? height;
  final double iconSize;

  const ProjectImageFallback({
    super.key,
    this.width,
    this.height,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.surfaceContainerHigh,
      child: Center(
        child: Icon(
          Icons.panorama_photosphere_rounded,
          size: iconSize,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Shares the actual panorama image file when available, otherwise text/link.
Future<void> sharePanoramaProject(PanoramaProject project) async {
  final local = project.localPath;
  final url = project.imageUrl;
  final text = url != null && url.isNotEmpty
      ? 'My panorama from PANORAMA AI: $url'
      : 'Check out my panorama: ${project.title}';
  if (local != null && local.isNotEmpty && File(local).existsSync()) {
    await Share.shareXFiles([XFile(local)], text: text, subject: 'PANORAMA AI');
  } else {
    await Share.share(text, subject: 'PANORAMA AI');
  }
}
