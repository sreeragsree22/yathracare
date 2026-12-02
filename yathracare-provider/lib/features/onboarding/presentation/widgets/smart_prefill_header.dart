import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class SmartPrefillHeader extends StatelessWidget {
  const SmartPrefillHeader({
    super.key,
    required this.currentServiceTitle,
    this.prefilledFromTitle,
    this.isManuallyEdited = false,
    required this.onApplyToAll,
    required this.onCopyFromAnother,
    required this.onResetToPrefilled,
  });

  final String currentServiceTitle;
  final String? prefilledFromTitle;
  final bool isManuallyEdited;
  final VoidCallback onApplyToAll;
  final VoidCallback onCopyFromAnother;
  final VoidCallback onResetToPrefilled;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isManuallyEdited
            ? const Color(0xFFFFF7ED)
            : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isManuallyEdited
              ? const Color(0xFFFDBA74)
              : const Color(0xFFBFDBFE),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isManuallyEdited ? Icons.edit_note : Icons.auto_awesome,
            size: 16,
            color:
                isManuallyEdited ? const Color(0xFFEA580C) : AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isManuallyEdited
                      ? 'Customized for $currentServiceTitle'
                      : (prefilledFromTitle != null
                          ? 'Prefilled from $prefilledFromTitle'
                          : 'Configuring $currentServiceTitle'),
                  style: AppTextStyles.bodyMedium(
                    color: isManuallyEdited
                        ? const Color(0xFFC2410C)
                        : AppColors.primary,
                  ).copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  isManuallyEdited
                      ? 'Manual changes preserved for this service'
                      : 'Shared data prefilled to save time',
                  style: AppTextStyles.caption(
                    color: isManuallyEdited
                        ? const Color(0xFF9A3412)
                        : AppColors.textSecondary,
                  ).copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              size: 18,
              color: AppColors.primary,
            ),
            onSelected: (value) {
              if (value == 'apply_all') onApplyToAll();
              if (value == 'copy_from') onCopyFromAnother();
              if (value == 'reset') onResetToPrefilled();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'apply_all',
                child: Row(
                  children: [
                    Icon(Icons.copy_all, size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('Apply to All Services',
                        style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'copy_from',
                child: Row(
                  children: [
                    Icon(Icons.content_copy,
                        size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('Copy From Another Service',
                        style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              if (isManuallyEdited)
                const PopupMenuItem(
                  value: 'reset',
                  child: Row(
                    children: [
                      Icon(Icons.restart_alt, size: 16, color: AppColors.error),
                      SizedBox(width: 8),
                      Text('Reset to Prefilled Values',
                          style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
