import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'floating_bottom_nav.dart';

/// Shared 4-tab floating glass navigation dock matching the Stitch design:
/// Home · Studio · Gallery · Settings
class PanoramaBottomNav extends StatelessWidget {
  final int currentIndex;

  const PanoramaBottomNav({super.key, required this.currentIndex});

  static final List<BottomNavItem> _items = [
    BottomNavItem(icon: Icons.home_rounded, label: 'Home'),
    BottomNavItem(icon: Icons.auto_awesome_rounded, label: 'Studio'),
    BottomNavItem(icon: Icons.photo_library_rounded, label: 'Gallery'),
    BottomNavItem(icon: Icons.settings_rounded, label: 'Settings'),
  ];

  static const List<String> _routes = [
    '/home',
    '/studio',
    '/gallery',
    '/settings',
  ];

  @override
  Widget build(BuildContext context) {
    return FloatingBottomNav(
      currentIndex: currentIndex,
      items: _items,
      onTap: (index) {
        if (index == currentIndex) return;
        context.go(_routes[index]);
      },
    );
  }
}
