import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/features/reviews/data/models/user_reviews_model.dart';

class ReviewedServiceCardWidget extends StatelessWidget {
  final ReviewedItemModel item;

  const ReviewedServiceCardWidget({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rating = item.rating > 0 ? item.rating : 5.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Branch Name & Category Pill
          Row(
            children: [
              Expanded(
                child: Text(
                  item.branchName,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8.0),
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
          const SizedBox(height: 6.0),

          // Rating Stars & Date
          Row(
            children: [
              Row(
                children: List.generate(5, (index) {
                  final isFull = (index + 1) <= rating;
                  return Icon(
                    isFull ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 16.0,
                    color: isFull ? AppColors.starGold : Colors.grey.shade400,
                  );
                }),
              ),
              const SizedBox(width: 6.0),
              Text(
                rating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              if (item.formattedDate.isNotEmpty)
                Text(
                  item.formattedDate,
                  style: TextStyle(
                    fontSize: 11.0,
                    color: cs.onSurfaceVariant,
                  ),
                ),
            ],
          ),

          if (item.bookingReference != null && item.bookingReference!.isNotEmpty) ...[
            const SizedBox(height: 4.0),
            Text(
              'Booking Ref: ${item.bookingReference}',
              style: TextStyle(
                fontSize: 11.0,
                color: cs.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            ),
          ],

          // Review Comment Text
          if (item.reviewText != null && item.reviewText!.isNotEmpty) ...[
            const SizedBox(height: 8.0),
            Text(
              item.reviewText!,
              style: TextStyle(
                fontSize: 12.5,
                color: cs.onSurface,
                height: 1.35,
              ),
            ),
          ],

          // Provider Reply (if returned from backend)
          if (item.reply != null && item.reply!.trim().isNotEmpty) ...[
            const SizedBox(height: 10.0),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(10.0),
                border: Border.all(color: AppColors.primary.withAlpha(40)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.reply_rounded, size: 14.0, color: AppColors.primary),
                      const SizedBox(width: 4.0),
                      Text(
                        'Provider Reply',
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    item.reply!.trim(),
                    style: TextStyle(
                      fontSize: 12.0,
                      color: cs.onSurface,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
