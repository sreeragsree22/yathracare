import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Generic dialog for adding a custom option (e.g. vehicle type, category).
class AddCustomOptionDialog extends StatefulWidget {
  final String title;
  final String hint;
  final ValueChanged<String> onAdded;

  const AddCustomOptionDialog({
    super.key,
    required this.title,
    required this.hint,
    required this.onAdded,
  });

  @override
  State<AddCustomOptionDialog> createState() => _AddCustomOptionDialogState();
}

class _AddCustomOptionDialogState extends State<AddCustomOptionDialog> {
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.title,
        style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
            .copyWith(fontSize: 15),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: widget.hint,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isNotEmpty) {
              widget.onAdded(text);
            }
            Navigator.of(context).pop();
          },
          child: const Text('Add',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
