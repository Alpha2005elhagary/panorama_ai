import 'package:flutter/material.dart';

/// App palette. The active palette is switched by the theme setting so all
/// existing widgets pick up light or dark colors without per-widget logic.
class AppColors {
  AppColors._();

  static bool _isDark = true;

  static bool get isDark => _isDark;

  static void setDark(bool value) {
    _isDark = value;
  }

  // Brand Colors
  static Color get electricIndigo => const Color(0xFF6366F1);
  static Color get vibrantPurple => const Color(0xFF8B5CF6);
  static Color get cyanNeon =>
      _isDark ? const Color(0xFF06B6D4) : const Color(0xFF0891B2);

  // Surfaces
  static Color get onyx =>
      _isDark ? const Color(0xFF0D0F12) : const Color(0xFFFFFFFF);
  static Color get darkSlate =>
      _isDark ? const Color(0xFF161920) : const Color(0xFFEEF2F8);
  static Color get surfaceContainer =>
      _isDark ? const Color(0xFF161920) : const Color(0xFFFFFFFF);
  static Color get surfaceContainerHigh =>
      _isDark ? const Color(0xFF1E222B) : const Color(0xFFEEF2F8);

  // Backgrounds
  static Color get background =>
      _isDark ? const Color(0xFF0D0F12) : const Color(0xFFF5F7FB);
  static Color get surface =>
      _isDark ? const Color(0xFF0D0F12) : const Color(0xFFFFFFFF);

  // Text
  static Color get textPrimary =>
      _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0F172A);
  static Color get textSecondary =>
      _isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
  static Color get textMuted =>
      _isDark ? const Color(0xFF64748B) : const Color(0xFF64748B);
  static Color get onSurface =>
      _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0F172A);
  static Color get onSurfaceVariant =>
      _isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

  // Semantic
  static Color get success =>
      _isDark ? const Color(0xFF10B981) : const Color(0xFF059669);
  static Color get warning =>
      _isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706);
  static Color get error =>
      _isDark ? const Color(0xFFEF4444) : const Color(0xFFDC2626);

  // Outlines
  static Color get outline =>
      _isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
  static Color get outlineVariant =>
      _isDark ? const Color(0xFF262B36) : const Color(0xFFE2E8F0);

  // Primary Action
  static Color get primary => const Color(0xFF4F46E5);
  static Color get onPrimary => const Color(0xFFFFFFFF);
  static Color get primaryContainer => const Color(0xFF2F2EBE);
  static Color get onPrimaryContainer => const Color(0xFFE1E0FF);

  // Secondary Action
  static Color get secondary => const Color(0xFF06B6D4);
  static Color get onSecondary => const Color(0xFF001F26);

  // Glassmorphism
  static Color get glassBorder =>
      _isDark ? const Color(0x14FFFFFF) : const Color(0x14000000);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient primaryGradientVertical = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient primaryToContainer = LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF2F2EBE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
