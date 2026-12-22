# PANORAMA AI — Flutter MVVM & Provider Implementation Guide

Production-grade Flutter UI architecture following **MVVM + Clean Architecture** principles with `provider` (`ChangeNotifier`), glassmorphic styling (`BackdropFilter`), and mock data ready for immediate preview.

---

## 1. Folder Structure

```text
lib/
├── core/
│   ├── theme/
│   │   ├── app_colors.dart
│   │   └── app_theme.dart
│   └── widgets/
│       ├── glass_card.dart
│       ├── gradient_button.dart
│       ├── custom_text_field.dart
│       └── floating_bottom_nav.dart
├── data/
│   ├── models/
│   │   ├── panorama_project.dart
│   │   └── stitch_config.dart
│   └── mock/
│       └── mock_panorama_repository.dart
├── presentation/
│   ├── viewmodels/
│   │   ├── auth_viewmodel.dart
│   │   ├── studio_viewmodel.dart
│   │   ├── gallery_viewmodel.dart
│   │   └── settings_viewmodel.dart
│   └── views/
│       ├── splash_view.dart
│       ├── onboarding_view.dart
│       ├── login_view.dart
│       ├── register_view.dart
│       ├── main_shell_view.dart
│       ├── home_dashboard_view.dart
│       ├── stitch_studio_view.dart
│       ├── gallery_view.dart
│       └── profile_settings_view.dart
└── main.dart
```

---

## 2. Design Tokens (`lib/core/theme/app_colors.dart`)

```dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF0D0F12); // Onyx
  static const Color surface = Color(0xFF161920); // Dark Slate
  static const Color surfaceHigh = Color(0xFF1E222B);

  static const Color primaryIndigo = Color(0xFF6366F1);
  static const Color primaryPurple = Color(0xFF8B5CF6);
  static const Color primarySolid = Color(0xFF4F46E5);
  static const Color cyanNeon = Color(0xFF06B6D4);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  static const Color glassBorder = Color(0x14FFFFFF); // rgba(255,255,255,0.08)

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryIndigo, primaryPurple],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
```

---

## 3. Reusable Glassmorphic Card (`lib/core/widgets/glass_card.dart`)

```dart
import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColors.surface.withOpacity(0.82),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: AppColors.glassBorder, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
```

---

## 4. Models & Mock Data (`lib/data/models/panorama_project.dart`)

```dart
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
}
```

```dart
// lib/data/mock/mock_panorama_repository.dart
import '../models/panorama_project.dart';

class MockPanoramaRepository {
  static List<PanoramaProject> sampleProjects() => [
        PanoramaProject(
          id: 'pano_01',
          title: 'Tokyo Bay Skyline',
          resolutionLabel: '8K',
          dimensions: '7680 × 2160',
          frameCount: 7,
          keypoints: 3120,
          processingSeconds: 1.9,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          isFavorite: true,
          mode: StitchMode.openCvScans,
        ),
        PanoramaProject(
          id: 'pano_02',
          title: 'Alpine Ridge',
          resolutionLabel: '8K',
          dimensions: '7680 × 2160',
          frameCount: 6,
          keypoints: 2480,
          processingSeconds: 1.74,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          isFavorite: true,
          mode: StitchMode.homography,
        ),
        PanoramaProject(
          id: 'pano_03',
          title: 'Red Rock Dusk',
          resolutionLabel: '4K',
          dimensions: '3840 × 1080',
          frameCount: 5,
          keypoints: 1840,
          processingSeconds: 1.4,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          mode: StitchMode.affine,
        ),
      ];
}
```

---

## 5. Studio ViewModel (`lib/presentation/viewmodels/studio_viewmodel.dart`)

```dart
import 'package:flutter/foundation.dart';
import '../../data/models/panorama_project.dart';

class StudioViewModel extends ChangeNotifier {
  final List<String> _selectedFrames = ['IMG_401', 'IMG_402', 'IMG_403'];
  StitchMode _mode = StitchMode.homography;
  StitchResolution _resolution = StitchResolution.original;
  bool _isProcessing = false;
  double _progress = 0.0;
  int _activeStep = 0;

  List<String> get selectedFrames => List.unmodifiable(_selectedFrames);
  StitchMode get mode => _mode;
  StitchResolution get resolution => _resolution;
  bool get isProcessing => _isProcessing;
  double get progress => _progress;
  int get activeStep => _activeStep;

  void setMode(StitchMode newMode) {
    _mode = newMode;
    notifyListeners();
  }

  void setResolution(StitchResolution newRes) {
    _resolution = newRes;
    notifyListeners();
  }

  void reorderFrames(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _selectedFrames.removeAt(oldIndex);
    _selectedFrames.insert(newIndex, item);
    notifyListeners();
  }

  void removeFrame(int index) {
    _selectedFrames.removeAt(index);
    notifyListeners();
  }

  Future<void> startStitching() async {
    _isProcessing = true;
    _progress = 0.15;
    _activeStep = 0;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));
    if (!_isProcessing) return;
    _progress = 0.58;
    _activeStep = 1;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));
    if (!_isProcessing) return;
    _progress = 1.0;
    _activeStep = 2;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));
    _isProcessing = false;
    notifyListeners();
  }

  void cancelStitching() {
    _isProcessing = false;
    _progress = 0.0;
    notifyListeners();
  }
}
```

---

## 6. App Entry & MultiProvider (`lib/main.dart`)

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_colors.dart';
import 'presentation/viewmodels/studio_viewmodel.dart';
import 'presentation/views/splash_view.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StudioViewModel()),
      ],
      child: const PanoramaAiApp(),
    ),
  );
}

class PanoramaAiApp extends StatelessWidget {
  const PanoramaAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PANORAMA AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryIndigo,
          secondary: AppColors.cyanNeon,
          surface: AppColors.surface,
        ),
      ),
      home: const SplashView(),
    );
  }
}
```
