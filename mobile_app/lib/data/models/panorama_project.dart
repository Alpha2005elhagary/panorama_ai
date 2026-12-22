enum StitchMode { affine, homography, openCvScans }
enum StitchResolution { original, balanced1080p, fastPreview }

class PanoramaProject {
  final String id;
  final String title;
  final String resolutionLabel;
  final String dimensions;
  final int frameCount;
  final int keypoints;
  final double processingSeconds;
  final DateTime createdAt;
  final bool isFavorite;
  final StitchMode mode;

  const PanoramaProject({
    required this.id,
    required this.title,
    required this.resolutionLabel,
    required this.dimensions,
    required this.frameCount,
    required this.keypoints,
    required this.processingSeconds,
    required this.createdAt,
    this.isFavorite = false,
    this.mode = StitchMode.homography,
  });

  String get formattedDate {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${diff.inDays ~/ 7}w ago';
    }
  }

  String get formattedKeypoints {
    if (keypoints >= 1000) {
      return '${(keypoints / 1000).toStringAsFixed(1)}k';
    }
    return keypoints.toString();
  }

  String get modeLabel {
    return switch (mode) {
      StitchMode.affine => 'Affine',
      StitchMode.homography => 'Homography',
      StitchMode.openCvScans => 'OpenCV',
    };
  }
}