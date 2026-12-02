import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Dialog for adding a custom tyre brand.
class AddTyreBrandDialog extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onAdd;

  const AddTyreBrandDialog({
    super.key,
    required this.controller,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Add Tyre Brand',
          style: AppTextStyles.headingSmall(color: AppColors.textPrimary)),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Enter tyre brand (e.g. Yokohama, Pirelli)',
          hintStyle: AppTextStyles.inputHint(color: AppColors.textHint),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textWhite,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            final text = controller.text.trim();
            if (text.isNotEmpty) {
              onAdd(text);
              Navigator.of(context).pop();
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
