import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Generic input prompt dialog returning [Future<String?>].
class CustomInputDialog extends StatefulWidget {
  final String title;
  final String hint;
  final bool isNumeric;

  const CustomInputDialog({
    super.key,
    required this.title,
    required this.hint,
    this.isNumeric = false,
  });

  @override
  State<CustomInputDialog> createState() => _CustomInputDialogState();
}

class _CustomInputDialogState extends State<CustomInputDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: Text(
        widget.title,
        style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
            .copyWith(fontSize: 14),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType:
            widget.isNumeric ? TextInputType.number : TextInputType.text,
        inputFormatters:
            widget.isNumeric ? [FilteringTextInputFormatter.digitsOnly] : null,
        style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
            .copyWith(fontSize: 12),
        decoration: InputDecoration(
          hintText: widget.hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Add'),
        ),
      ],
    );
  }
}
