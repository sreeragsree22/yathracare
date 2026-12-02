import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class LanguageSelectorWidget extends StatefulWidget {
  final List<String> languages;
  final ValueChanged<String> onAddLanguage;
  final ValueChanged<String> onRemoveLanguage;
  final String label;
  final bool isRequired;

  const LanguageSelectorWidget({
    super.key,
    required this.languages,
    required this.onAddLanguage,
    required this.onRemoveLanguage,
    this.label = 'Languages Known',
    this.isRequired = true,
  });

  @override
  State<LanguageSelectorWidget> createState() => _LanguageSelectorWidgetState();
}

class _LanguageSelectorWidgetState extends State<LanguageSelectorWidget> {
  final TextEditingController _customLanguageController =
      TextEditingController();
  static const List<String> _primaryLanguages = [
    'Malayalam',
    'English',
    'Hindi'
  ];

  @override
  void dispose() {
    _customLanguageController.dispose();
    super.dispose();
  }

  void _showAddLanguageDialog() {
    _customLanguageController.clear();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Add Language',
          style: AppTextStyles.headingSmall(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: _customLanguageController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter language (e.g. Tamil, Kannada)',
            border: OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textWhite,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              final text = _customLanguageController.text.trim();
              if (text.isNotEmpty && !widget.languages.contains(text)) {
                widget.onAddLanguage(text);
              }
              Navigator.of(dialogCtx).pop();
            },
            child: const Text('Add',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customLanguages =
        widget.languages.where((l) => !_primaryLanguages.contains(l)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.label,
              style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (widget.isRequired)
              const Text(' *',
                  style: TextStyle(
                      color: AppColors.error,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Checkboxes for Malayalam, English, Hindi
            for (final lang in _primaryLanguages)
              InkWell(
                onTap: () {
                  if (widget.languages.contains(lang)) {
                    widget.onRemoveLanguage(lang);
                  } else {
                    widget.onAddLanguage(lang);
                  }
                },
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: widget.languages.contains(lang),
                          onChanged: (_) {
                            if (widget.languages.contains(lang)) {
                              widget.onRemoveLanguage(lang);
                            } else {
                              widget.onAddLanguage(lang);
                            }
                          },
                          activeColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        lang,
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontSize: 12,
                          fontWeight: widget.languages.contains(lang)
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Additional custom languages
            for (final lang in customLanguages)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5FF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFC7DCFF)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check, size: 12, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      lang,
                      style: AppTextStyles.bodySmall(color: AppColors.primary)
                          .copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => widget.onRemoveLanguage(lang),
                      child: const Icon(Icons.close,
                          size: 14, color: AppColors.primary),
                    ),
                  ],
                ),
              ),

            // Add button
            InkWell(
              onTap: _showAddLanguageDialog,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 13, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Add Language',
                      style: AppTextStyles.caption(color: AppColors.primary)
                          .copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
