import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';

final class AppTextStyles {
  const AppTextStyles._();

  /// Top location bar text
  static const TextStyle locationHeader = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    color: AppColors.white,
  );

  /// Title style for "Welcome!" / "Workshops" / "Vehicle Type"
  static const TextStyle titleBold = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
  );

  /// Section header style ("Vehicle Type", "Services", "Popular Workshops Nearby")
  static const TextStyle sectionHeader = TextStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
  );

  /// Subtitle style for "Login to Continue" / "Select which type of vehicle..."
  static const TextStyle subtitle = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w400,
  );

  /// Vehicle item label ("Car", "Bike", etc.)
  static const TextStyle vehicleLabel = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
  );

  /// Service item label ("Battery", "AC", "Tyre")
  static const TextStyle serviceLabel = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w600,
  );

  /// Workshop card title ("Manoda Auto Service")
  static const TextStyle workshopTitle = TextStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
  );

  /// Workshop rating text ("4.8 (128)")
  static const TextStyle ratingText = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
  );

  /// Status open text ("Open")
  static const TextStyle openStatus = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: AppColors.statusOpen,
  );

  /// Workshop address/distance text
  static const TextStyle workshopSubtext = TextStyle(
    fontSize: 11.0,
    fontWeight: FontWeight.w400,
  );

  /// ETA Pill badge text ("15-20 mins")
  static const TextStyle etaBadge = TextStyle(
    fontSize: 11.0,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  /// Navigation bar active label
  static const TextStyle navActive = TextStyle(
    fontSize: 11.0,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  /// Navigation bar inactive label
  static const TextStyle navInactive = TextStyle(
    fontSize: 11.0,
    fontWeight: FontWeight.w400,
  );

  /// SOS Button text
  static const TextStyle sosText = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  /// Country code "+91"
  static const TextStyle countryCode = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
  );

  /// Input hint
  static const TextStyle hintText = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w400,
  );

  /// Input text
  static const TextStyle inputText = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
  );

  /// Action button text
  static const TextStyle buttonText = TextStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
    letterSpacing: 0.5,
  );

  /// Divider text
  static const TextStyle dividerText = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w400,
  );

  /// Footer text
  static const TextStyle footerText = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w500,
  );

  /// Footer link
  static const TextStyle footerLink = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );

  /// PIN digit
  static const TextStyle pinDigit = TextStyle(
    fontSize: 20.0,
    fontWeight: FontWeight.w700,
  );

  /// General body bold text
  static const TextStyle bodyBold = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.w700,
  );

  /// Search hint text
  static const TextStyle searchHint = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w400,
  );

  /// Search input text
  static const TextStyle searchInput = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
  );
}
