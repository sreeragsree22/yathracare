import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/features/reviews/data/models/user_reviews_model.dart';

class ToReviewCardWidget extends StatelessWidget {
  final ToReviewItemModel item;
  final VoidCallback onWriteReview;

  const ToReviewCardWidget({
    super.key,
    required this.item,
    required this.onWriteReview,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 14.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline.withAlpha(50)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon badge container on left
          Container(
            width: 72.0,
            height: 84.0,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: const Icon(
              Icons.car_repair_rounded,
              color: AppColors.primary,
              size: 32.0,
            ),
          ),
          const SizedBox(width: 12.0),

          // Details on right
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title & Category Pill Row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.serviceName,
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6.0),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        borderRadius: BorderRadius.circular(6.0),
                      ),
                      child: Text(
                        item.categorySlug.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4.0),

                // Branch Name
                Row(
                  children: [
                    Icon(Icons.storefront_outlined, size: 13.0, color: cs.onSurfaceVariant),
                    const SizedBox(width: 4.0),
                    Expanded(
                      child: Text(
                        item.branchName,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4.0),

                // Specs: Vehicle Details • Completed Date
                Row(
                  children: [
                    Icon(Icons.directions_car_outlined, size: 13.0, color: cs.onSurfaceVariant),
                    const SizedBox(width: 4.0),
                    Expanded(
                      child: Text(
                        item.vehicleDetails != null && item.vehicleDetails!.isNotEmpty
                            ? '${item.vehicleDetails!} • ${item.formattedDate}'
                            : (item.bookingNumber.isNotEmpty
                                ? '${item.bookingNumber} • ${item.formattedDate}'
                                : item.formattedDate),
                        style: TextStyle(
                          fontSize: 11.0,
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (item.totalAmount != null && item.totalAmount! > 0) ...[
                  const SizedBox(height: 2.0),
                  Text(
                    'Total: ₹${item.totalAmount!.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: cs.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 8.0),

                // Blue Write a Review Button
                SizedBox(
                  height: 32.0,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.0)),
                    ),
                    onPressed: onWriteReview,
                    child: const Text(
                      'Write a Review',
                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
