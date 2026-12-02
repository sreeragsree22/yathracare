import 'package:flutter/material.dart';

final class AppColors {
  const AppColors._();

  // ─── Brand ────────────────────────────────────────────────────────────────

  /// Primary vibrant blue used for main action buttons and links (#0045D5)
  static const Color primary = Color(0xFF0045D5);

  /// Hover / pressed state for primary blue
  static const Color primaryDark = Color(0xFF0036A8);

  /// Primary blue with 10% opacity — used for soft tinted backgrounds
  static const Color primarySurface = Color(0x1A0045D5);

  // ─── Light Theme ──────────────────────────────────────────────────────────

  /// App background color (light)
  static const Color background = Color(0xFFFFFFFF);

  /// Card / surface color (light)
  static const Color cardBackground = Color(0xFFF8FAFC);

  /// Light background for circular vehicle cards (#F4F4F4)
  static const Color cardBackgroundLight = Color(0xFFF4F4F4);

  /// Header top bar background color (#000000)
  static const Color headerBackground = Color(0xFF000000);

  /// Primary dark text color (light theme)
  static const Color textPrimary = Color(0xFF1E1E1E);

  /// Secondary grey text color (#717171)
  static const Color textSecondary = Color(0xFF717171);

  /// Hint text color (light theme)
  static const Color textHint = Color(0xFF8E8E93);

  /// Border color for input fields and social buttons (#D0D0D0)
  static const Color border = Color(0xFFD0D0D0);

  /// Focused border color for inputs
  static const Color borderFocused = Color(0xFF0045D5);

  /// Light blue background for phone call button (#E8F0FE)
  static const Color callButtonBg = Color(0xFFE8F0FE);

  // ─── Dark Theme ───────────────────────────────────────────────────────────

  /// Scaffold background — dark (#121212)
  static const Color darkBackground = Color(0xFF121212);

  /// Primary surface / card container — dark (#1E1E1E)
  static const Color darkSurface = Color(0xFF1E1E1E);

  /// Elevated card — dark (#242424)
  static const Color darkCard = Color(0xFF242424);

  /// Secondary surface / input fill — dark (#2C2C2C)
  static const Color darkSecondarySurface = Color(0xFF2C2C2C);

  /// Divider color — dark (#3A3A3A)
  static const Color darkDivider = Color(0xFF3A3A3A);

  /// Disabled element — dark (#6B6B6B)
  static const Color darkDisabled = Color(0xFF6B6B6B);

  /// Primary text on dark backgrounds (#FFFFFF)
  static const Color darkTextPrimary = Color(0xFFFFFFFF);

  /// Secondary text on dark backgrounds (#B3B3B3)
  static const Color darkTextSecondary = Color(0xFFB3B3B3);

  /// Hint / placeholder text on dark backgrounds (#8E8E93)
  static const Color darkTextHint = Color(0xFF8E8E93);

  /// Outline / border on dark surfaces (#3A3A3A)
  static const Color darkOutline = Color(0xFF3A3A3A);

  // ─── Status ───────────────────────────────────────────────────────────────

  /// Status open indicator green (#06800B)
  static const Color statusOpen = Color(0xFF06800B);

  /// Success green (WCAG-compliant on dark backgrounds)
  static const Color success = Color(0xFF27AE60);

  /// Warning amber
  static const Color warning = Color(0xFFF39C12);

  /// Error red
  static const Color error = Color(0xFFE74C3C);

  /// Info blue
  static const Color info = Color(0xFF2980B9);

  // ─── Accents ──────────────────────────────────────────────────────────────

  /// SOS button prominent red color (#E72A36)
  static const Color sosRed = Color(0xFFE72A36);

  /// Star rating gold
  static const Color starGold = Color(0xFFFFB800);

  // ─── Universals ───────────────────────────────────────────────────────────

  /// White color constant
  static const Color white = Color(0xFFFFFFFF);

  /// Transparent color constant
  static const Color transparent = Colors.transparent;
}
