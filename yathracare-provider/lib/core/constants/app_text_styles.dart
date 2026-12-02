import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';

final class AppTextStyles {
  const AppTextStyles._();

  static TextStyle headingLarge({Color color = AppColors.textPrimary}) {
    return GoogleFonts.poppins(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.3,
    );
  }

  static TextStyle headingMedium({Color color = AppColors.textPrimary}) {
    return GoogleFonts.poppins(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: color,
      height: 1.3,
    );
  }

  static TextStyle headingSmall({Color color = AppColors.textPrimary}) {
    return GoogleFonts.poppins(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: color,
      height: 1.3,
    );
  }

  static TextStyle bodyMedium({Color color = AppColors.textPrimary}) {
    return GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: color,
      height: 1.4,
    );
  }

  static TextStyle bodySmall({Color color = AppColors.textSecondary}) {
    return GoogleFonts.poppins(
      fontSize: 10,
      fontWeight: FontWeight.w400,
      color: color,
      height: 1.4,
    );
  }

  static TextStyle caption({Color color = AppColors.textSecondary}) {
    return GoogleFonts.poppins(
      fontSize: 9,
      fontWeight: FontWeight.w400,
      color: color,
      height: 1.3,
    );
  }

  static TextStyle buttonText({Color color = AppColors.textWhite}) {
    return GoogleFonts.poppins(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: color,
      letterSpacing: 0.5,
    );
  }

  static TextStyle inputLabel({Color color = AppColors.textPrimary}) {
    return GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: color,
    );
  }

  static TextStyle inputHint({Color color = AppColors.textHint}) {
    return GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  static TextStyle actionLink({Color color = AppColors.primary}) {
    return GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }
}
