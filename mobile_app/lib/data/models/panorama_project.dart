enum StitchMode { affine, homography, openCvScans, planar }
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

  /// Absolute URL of a stitched panorama served by the backend, when available.
  final String? imageUrl;

  /// Local file path of the downloaded panorama (kept on the device).
  final String? localPath;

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
    this.imageUrl,
    this.localPath,
  });

  PanoramaProject copyWith({
    String? id,
    String? title,
    String? resolutionLabel,
    String? dimensions,
    int? frameCount,
    int? keypoints,
    double? processingSeconds,
    DateTime? createdAt,
    bool? isFavorite,
    StitchMode? mode,
    String? imageUrl,
    String? localPath,
  }) {
    return PanoramaProject(
      id: id ?? this.id,
      title: title ?? this.title,
      resolutionLabel: resolutionLabel ?? this.resolutionLabel,
      dimensions: dimensions ?? this.dimensions,
      frameCount: frameCount ?? this.frameCount,
      keypoints: keypoints ?? this.keypoints,
      processingSeconds: processingSeconds ?? this.processingSeconds,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
      mode: mode ?? this.mode,
      imageUrl: imageUrl ?? this.imageUrl,
      localPath: localPath ?? this.localPath,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'resolutionLabel': resolutionLabel,
        'dimensions': dimensions,
        'frameCount': frameCount,
        'keypoints': keypoints,
        'processingSeconds': processingSeconds,
        'createdAt': createdAt.toIso8601String(),
        'isFavorite': isFavorite,
        'mode': mode.name,
        'imageUrl': imageUrl,
        'localPath': localPath,
      };

  factory PanoramaProject.fromJson(Map<String, dynamic> json) {
    return PanoramaProject(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled Panorama',
      resolutionLabel: json['resolutionLabel'] as String? ?? 'HD',
      dimensions: json['dimensions'] as String? ?? '—',
      frameCount: (json['frameCount'] as num?)?.toInt() ?? 0,
      keypoints: (json['keypoints'] as num?)?.toInt() ?? 0,
      processingSeconds: (json['processingSeconds'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isFavorite: json['isFavorite'] as bool? ?? false,
      mode: StitchMode.values.firstWhere(
        (m) => m.name == json['mode'],
        orElse: () => StitchMode.homography,
      ),
      imageUrl: json['imageUrl'] as String?,
      localPath: json['localPath'] as String?,
    );
  }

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
      StitchMode.planar => 'Planar',
    };
  }
}
