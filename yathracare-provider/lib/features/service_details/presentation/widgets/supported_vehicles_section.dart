import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class SupportedVehiclesSection extends StatelessWidget {
  const SupportedVehiclesSection({
    super.key,
    required this.vehicles,
  });

  final List<String> vehicles;

  static String formatVehicleLabel(String raw) {
    switch (raw.toLowerCase().replaceAll(' ', '_')) {
      case '2_wheeler':
      case 'two_wheeler':
        return '2 Wheeler';
      case '3_wheeler':
      case 'three_wheeler':
        return '3 Wheeler';
      case '4_wheeler':
      case 'four_wheeler':
        return '4 Wheeler';
      case 'heavy_vehicle':
      case 'commercial':
        return 'Heavy / Commercial';
      default:
        return raw.replaceAll('_', ' ').split(' ').map((word) {
          if (word.isEmpty) return '';
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        }).join(' ');
    }
  }

  static IconData getVehicleIcon(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('2') || lower.contains('two') || lower.contains('bike')) {
      return Icons.two_wheeler_outlined;
    }
    if (lower.contains('heavy') || lower.contains('truck') || lower.contains('commercial')) {
      return Icons.local_shipping_outlined;
    }
    return Icons.directions_car_outlined;
  }

  @override
  Widget build(BuildContext context) {
    if (vehicles.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'Supported Vehicles',
            style: AppTextStyles.headingSmall(color: AppColors.textDarkBlue).copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14.0,
            ),
          ),
        ),
        const SizedBox(height: 10.0),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: vehicles.map((v) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F6FE),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFD6E2F0), width: 1.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      getVehicleIcon(v),
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formatVehicleLabel(v),
                      style: AppTextStyles.caption(color: AppColors.textPrimary).copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12.0,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

