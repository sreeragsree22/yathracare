import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class BusinessOpenReminderDialog extends StatefulWidget {
  const BusinessOpenReminderDialog({
    super.key,
    required this.onTurnOnNow,
  });

  final VoidCallback onTurnOnNow;

  static const String _storageKey = 'hide_business_open_reminder';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<bool> shouldShow() async {
    try {
      final val = await _storage.read(key: _storageKey);
      return val != 'true';
    } catch (_) {
      return true;
    }
  }

  static Future<void> showIfRequired(BuildContext context,
      {required VoidCallback onTurnOnNow}) async {
    final should = await shouldShow();
    if (!should || !context.mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => BusinessOpenReminderDialog(onTurnOnNow: onTurnOnNow),
    );
  }

  @override
  State<BusinessOpenReminderDialog> createState() =>
      _BusinessOpenReminderDialogState();
}

class _BusinessOpenReminderDialogState
    extends State<BusinessOpenReminderDialog> {
  bool _dontShowAgain = false;

  Future<void> _handleDismiss([bool turnOn = false]) async {
    if (_dontShowAgain) {
      try {
        await BusinessOpenReminderDialog._storage.write(
          key: BusinessOpenReminderDialog._storageKey,
          value: 'true',
        );
      } catch (_) {}
    }
    if (mounted) {
      Navigator.pop(context);
    }
    if (turnOn) {
      widget.onTurnOnNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.toggle_on_outlined,
                color: AppColors.primary,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              'Business Status Reminder',
              style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Message
            Text(
              'Please remember to toggle the ON/OFF button at the top header to "ON" when your business is open to start receiving service requests.',
              style: AppTextStyles.bodyMedium(color: AppColors.textSecondary)
                  .copyWith(
                fontSize: 12,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Don't show again checkbox
            InkWell(
              onTap: () {
                setState(() => _dontShowAgain = !_dontShowAgain);
              },
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _dontShowAgain,
                        activeColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                        onChanged: (val) {
                          setState(() => _dontShowAgain = val ?? false);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Don\'t show again',
                      style:
                          AppTextStyles.caption(color: AppColors.textSecondary)
                              .copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _handleDismiss(false),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Got It',
                      style:
                          AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                              .copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleDismiss(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Turn ON Now',
                      style: AppTextStyles.bodyMedium(color: Colors.white)
                          .copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
