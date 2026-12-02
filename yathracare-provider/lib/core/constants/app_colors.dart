import 'package:flutter/material.dart';

final class AppColors {
  const AppColors._();

  // Brand Primary
  static const Color primary = Color(0xFF0045D5);
  static const Color primaryLight = Color(0xFFEAF1FF);
  static const Color primaryDark = Color(0xFF003099);

  // Background & Surfaces
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Dark Theme Background & Surfaces
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkCardBackground = Color(0xFF252525);

  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Dark Text Colors
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color inputBorder = Color(0xFFCBD5E1);
  static const Color divider = Color(0xFFE2E8F0);

  // Badges & Banners
  static const Color badgeBackground = Color(0xFFF2F7FF);
  static const Color badgeBorder = Color(0xFFA0BFFF);
  static const Color badgeText = Color(0xFF0045D5);

  static const Color infoBannerBackground = Color(0xFFE7F1FF);
  static const Color infoBannerText = Color(0xFF64748B);

  // Status & Utility
  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
  static const Color shadow = Color(0x1A000000);

  // Hero Background Gradients
  static const LinearGradient loginHeroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFD6E8FD),
      Color(0xFFF4F8FD),
    ],
  );

  static const LinearGradient businessHeroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFD6E0FC),
      Color(0xFFF9F8FD),
    ],
  );

  // Dashboard & Reviews Specific Colors
  static const Color cardBorder = Color(0xFFE4EFFC);
  static const Color textDarkBlue = Color(0xFF002972);
  static const Color textHeadingBlue = Color(0xFF285194);
  static const Color textSubBlue = Color(0xFF4769A7);
  static const Color ratingStarYellow = Color(0xFFFDBE39);

  // Service Status Badges
  static const Color availableGreenBg = Color(0xFFDAF6DB);
  static const Color availableGreenText = Color(0xFF06800B);
  static const Color notAvailableRedBg = Color(0xFFFBC3B5);
  static const Color notAvailableRedText = Color(0xFFE72A36);

  // Approval Pending Banner
  static const Color pendingAmberBg = Color(0xFFFFF6E9);
  static const Color pendingAmberBorder = Color(0xFFFDEAC9);
  static const Color pendingAmberTitle = Color(0xFF8F582D);
  static const Color pendingAmberIcon = Color(0xFFFDB116);
  static const Color pendingAmberText = Color(0xFF676464);

  // Filter Chips
  static const Color filterChipInactiveBg = Color(0xFFECF4FB);
  static const Color filterChipInactiveText = Color(0xFF4769A7);

  // Bottom Nav & Actions
  static const Color sosRed = Color(0xFFE72A36);
  static const Color bottomNavActive = Color(0xFF1D52C1);
  static const Color bottomNavInactive = Color(0xFF000000);
  static const Color actionIconBlue = Color(0xFF0045D5);

  // Stat Cards Gradients & Borders
  static const Color statTotalServicesStart = Color(0xFFEAF2FF);
  static const Color statTotalServicesEnd = Color(0xFFD6E4FC);
  static const Color statTotalServicesBorder = Color(0xFFCCE0FF);

  static const Color statActiveServicesStart = Color(0xFFF0F9F8);
  static const Color statActiveServicesEnd = Color(0xFFE5FDFD);
  static const Color statActiveServicesBorder = Color(0xFFDFF9F9);

  static const Color statPendingStart = Color(0xFFFFF8EE);
  static const Color statPendingEnd = Color(0xFFF9E6C9);
  static const Color statPendingBorder = Color(0xFFFEE8CC);

  static const Color statRatingStart = Color(0xFFF2F6FE);
  static const Color statRatingEnd = Color(0xFFDAE4F8);
  static const Color statRatingBorder = Color(0xFFE0EBFD);

  // Service Rewards Gradient & Accents
  static const LinearGradient rewardsCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1E52C3),
      Color(0xFF2C74EC),
      Color(0xFF388DF8),
    ],
  );
  static const Color ratingProgressCyan = Color(0xFF4FF6EE);
  static const Color ratingRingMintGreen = Color(0xFF6AE5B9);
  static const Color ratingTrackBlue = Color(0xFF1445A2);
}
