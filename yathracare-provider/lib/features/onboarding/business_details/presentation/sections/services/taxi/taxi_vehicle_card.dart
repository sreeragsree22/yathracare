import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';

/// Card widget to display an added taxi fleet vehicle.
class TaxiVehicleCard extends StatelessWidget {
  final TaxiVehicleItem vehicle;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleAvailable;

  const TaxiVehicleCard({
    super.key,
    required this.vehicle,
    required this.onDelete,
    required this.onToggleAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inputBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(4),
            child: vehicle.imagePath.isNotEmpty
                ? Image.asset(
                    vehicle.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.local_taxi_rounded,
                      color: AppColors.primary,
                      size: 26,
                    ),
                  )
                : const Icon(
                    Icons.local_taxi_rounded,
                    color: AppColors.primary,
                    size: 26,
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        vehicle.modelName,
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => onToggleAvailable(!vehicle.isAvailable),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: vehicle.isAvailable
                              ? const Color(0xFFE2F9E5)
                              : const Color(0xFFFFDCDA),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          vehicle.isAvailable ? 'Available' : 'Busy',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: vehicle.isAvailable
                                ? const Color(0xFF06800B)
                                : const Color(0xFFE72A36),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${vehicle.vehicleType} • ${vehicle.seatingCapacity} Seats • ${vehicle.color}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                size: 18, color: AppColors.error),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
