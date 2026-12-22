import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color electricIndigo = Color(0xFF6366F1);
  static const Color vibrantPurple = Color(0xFF8B5CF6);
  static const Color cyanNeon = Color(0xFF06B6D4);
  
  // Surfaces
  static const Color onyx = Color(0xFF0D0F12);
  static const Color darkSlate = Color(0xFF161920);
  static const Color surfaceContainer = Color(0xFF161920);
  static const Color surfaceContainerHigh = Color(0xFF1E222B);
  
  // Backgrounds
  static const Color background = Color(0xFF0D0F12);
  static const Color surface = Color(0xFF0D0F12);
  
  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
  static const Color onSurface = Color(0xFFFFFFFF);
  static const Color onSurfaceVariant = Color(0xFF94A3B8);
  
  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  
  // Outlines
  static const Color outline = Color(0xFF64748B);
  static const Color outlineVariant = Color(0xFF262B36);
  
  // Primary Action
  static const Color primary = Color(0xFF4F46E5);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF2F2EBE);
  static const Color onPrimaryContainer = Color(0xFFE1E0FF);
  
  // Secondary Action
  static const Color secondary = Color(0xFF06B6D4);
  static const Color onSecondary = Color(0xFF001F26);

  // Glassmorphism
  static const Color glassBorder = Color(0x14FFFFFF); // rgba(255,255,255,0.08)

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [electricIndigo, vibrantPurple],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient primaryGradientVertical = LinearGradient(
    colors: [electricIndigo, vibrantPurple],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient primaryToContainer = LinearGradient(
    colors: [primary, primaryContainer],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
