import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Dialog for adding a custom highlight.
class AddHighlightDialog extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onAdd;

  const AddHighlightDialog({
    super.key,
    required this.controller,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Add Custom Highlight',
          style: AppTextStyles.headingSmall(color: AppColors.textPrimary)),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Enter highlight (e.g. Solar Powered, 24/7 Security)',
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
