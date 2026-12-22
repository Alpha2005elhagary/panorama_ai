# PANORAMA AI — Complete Flutter Views & ViewModels

Copy-pasteable MVVM Views (`StatelessWidget` / `StatefulWidget` with zero business logic) and `ChangeNotifier` ViewModels covering all 8 flows.

---

## 1. ViewModels (`AuthViewModel`, `GalleryViewModel`, `SettingsViewModel`)

```dart
// lib/presentation/viewmodels/auth_viewmodel.dart
import 'package:flutter/foundation.dart';

class AuthViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool _obscurePassword = true;
  String _password = '';

  bool get isLoading => _isLoading;
  bool get obscurePassword => _obscurePassword;

  int get passwordStrength {
    if (_password.length < 6) return 1;
    if (_password.length < 10) return 2;
    return 3;
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void updatePassword(String value) {
    _password = value;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 900));
    _isLoading = false;
    notifyListeners();
    return true;
  }
}
```

```dart
// lib/presentation/viewmodels/gallery_viewmodel.dart
import 'package:flutter/foundation.dart';
import '../../data/mock/mock_panorama_repository.dart';
import '../../data/models/panorama_project.dart';

enum GalleryFilter { all, favorites, recent }

class GalleryViewModel extends ChangeNotifier {
  List<PanoramaProject> _projects = MockPanoramaRepository.sampleProjects();
  GalleryFilter _filter = GalleryFilter.all;
  String _query = '';

  GalleryFilter get filter => _filter;
  List<PanoramaProject> get filteredProjects {
    return _projects.where((p) {
      final matchesFilter = switch (_filter) {
        GalleryFilter.all => true,
        GalleryFilter.favorites => p.isFavorite,
        GalleryFilter.recent =>
          DateTime.now().difference(p.createdAt).inDays <= 2,
      };
      final matchesQuery =
          _query.isEmpty || p.title.toLowerCase().contains(_query.toLowerCase());
      return matchesFilter && matchesQuery;
    }).toList();
  }

  void setFilter(GalleryFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
```

```dart
// lib/presentation/viewmodels/settings_viewmodel.dart
import 'package:flutter/foundation.dart';

class SettingsViewModel extends ChangeNotifier {
  String _backendUrl = 'http://192.168.1.42:8000';
  bool _isConnected = true;
  bool _isDarkTheme = true;
  int _cacheSizeMb = 142;

  String get backendUrl => _backendUrl;
  bool get isConnected => _isConnected;
  bool get isDarkTheme => _isDarkTheme;
  int get cacheSizeMb => _cacheSizeMb;

  void updateBackendUrl(String url) {
    _backendUrl = url;
    notifyListeners();
  }

  Future<void> testConnection() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _isConnected = _backendUrl.startsWith('http');
    notifyListeners();
  }

  void clearCache() {
    _cacheSizeMb = 0;
    notifyListeners();
  }

  void toggleTheme(bool value) {
    _isDarkTheme = value;
    notifyListeners();
  }
}
```

---

## 2. Splash & Onboarding Views

```dart
// lib/presentation/views/splash_view.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'onboarding_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingView()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: FadeTransition(
          opacity: _controller,
          child: ScaleTransition(
            scale: Tween(begin: 0.9, end: 1.0).animate(_controller),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.cyanNeon.withOpacity(0.5)),
                  ),
                  child: const Icon(Icons.panorama_photosphere,
                      size: 48, color: Colors.white),
                ),
                const SizedBox(height: 24),
                const Text(
                  'PANORAMA AI',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Seamless Vision. Infinite Horizons.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

```dart
// lib/presentation/views/onboarding_view.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'login_view.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final _pages = const [
    (
      title: 'Capture Every Perspective',
      body: 'Select overlapping wide-angle frames from your camera or gallery.',
      icon: Icons.camera_alt_outlined,
    ),
    (
      title: 'Smart Computer Vision Stitching',
      body: 'Automatic ORB/SIFT keypoint detection and homography alignment.',
      icon: Icons.auto_awesome,
    ),
    (
      title: 'Export & Relive in High Fidelity',
      body: 'Inspect every detail with interactive pan & zoom, then sync.',
      icon: Icons.panorama_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const LoginView()),
            ),
            child: const Text('Skip'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(page.icon, size: 96, color: AppColors.cyanNeon),
                      const SizedBox(height: 32),
                      Text(
                        page.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        page.body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? AppColors.cyanNeon
                        : AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  onPressed: () {
                    if (_currentPage < 2) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      );
                    } else {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginView()),
                      );
                    }
                  },
                  child: Text(_currentPage == 2 ? 'Get Started' : 'Next Step'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 3. Main Navigation Shell (`lib/presentation/views/main_shell_view.dart`)

```dart
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          Center(child: Text('Home Dashboard')),
          Center(child: Text('Stitching Studio')),
          Center(child: Text('History & Gallery')),
          Center(child: Text('Profile & Settings')),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: AppColors.surface.withOpacity(0.85),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    selected: _selectedIndex == 0,
                    onTap: () => setState(() => _selectedIndex = 0),
                  ),
                  _NavItem(
                    icon: Icons.auto_awesome,
                    label: 'Studio',
                    selected: _selectedIndex == 1,
                    onTap: () => setState(() => _selectedIndex = 1),
                  ),
                  _NavItem(
                    icon: Icons.photo_library_outlined,
                    label: 'Gallery',
                    selected: _selectedIndex == 2,
                    onTap: () => setState(() => _selectedIndex = 2),
                  ),
                  _NavItem(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    selected: _selectedIndex == 3,
                    onTap: () => setState(() => _selectedIndex = 3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.cyanNeon : AppColors.textSecondary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```
