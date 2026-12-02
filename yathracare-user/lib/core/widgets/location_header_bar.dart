import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_text_styles.dart';

class LocationHeaderBar extends StatelessWidget {
  final String locationText;
  final VoidCallback? onTapLocation;

  const LocationHeaderBar({
    super.key,
    this.locationText = 'Venjaramoodu , Trivandrum, Kerala, 695015',
    this.onTapLocation,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      // Dark: very dark header; Light: solid black header (brand style)
      color: isDark ? const Color(0xFF0D0D0D) : AppColors.headerBackground,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: SafeArea(
        bottom: false,
        child: InkWell(
          onTap: onTapLocation,
          child: Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.primary, size: 18.0),
              const SizedBox(width: 8.0),
              Expanded(
                child: Text(
                  locationText,
                  style: AppTextStyles.locationHeader,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4.0),
              const Icon(Icons.arrow_drop_down, color: AppColors.white, size: 20.0),
            ],
          ),
        ),
      ),
    );
  }
}
