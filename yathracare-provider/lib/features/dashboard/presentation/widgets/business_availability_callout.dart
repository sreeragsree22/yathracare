import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class BusinessAvailabilityCallout extends StatefulWidget {
  const BusinessAvailabilityCallout({
    super.key,
    required this.onDismiss,
    required this.onTurnOnNow,
  });

  final VoidCallback onDismiss;
  final VoidCallback onTurnOnNow;

  static const String storageKey = 'hide_business_open_reminder';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static bool? debugForceShow;

  static Future<bool> shouldShow() async {
    if (debugForceShow != null) return debugForceShow!;
    try {
      final val = await _storage.read(key: storageKey);
      return val != 'true';
    } catch (_) {
      return true;
    }
  }

  static Future<void> setDontShowAgain() async {
    try {
      await _storage.write(key: storageKey, value: 'true');
    } catch (_) {}
  }

  @override
  State<BusinessAvailabilityCallout> createState() =>
      _BusinessAvailabilityCalloutState();
}

class _BusinessAvailabilityCalloutState
    extends State<BusinessAvailabilityCallout> {
  bool _dontShowAgain = false;

  Future<void> _handleDismiss([bool turnOn = false]) async {
    if (_dontShowAgain) {
      await BusinessAvailabilityCallout.setDontShowAgain();
    }
    if (turnOn) {
      widget.onTurnOnNow();
    }
    widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Upward pointer triangle pointing to the toggle switch
          const Padding(
            padding: EdgeInsets.only(right: 22.0),
            child: CustomPaint(
              size: Size(14, 8),
              painter: _TrianglePainter(
                color: AppColors.surface,
                borderColor: Color(0xFFC7D9F5),
              ),
            ),
          ),

          // Callout Popover Card
          Container(
            width: 250,
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFC7D9F5), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(30),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header: Icon + Title + Close Button
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.toggle_on_outlined,
                        color: AppColors.primary,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Availability Status',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _handleDismiss(false),
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.all(2.0),
                        child: Icon(Icons.close_rounded,
                            size: 16, color: AppColors.textHint),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Explanation text
                Text(
                  'Toggle ON when your business is open to start receiving customer service requests.',
                  style: AppTextStyles.caption(color: AppColors.textSecondary)
                      .copyWith(
                    fontSize: 10.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),

                // Don't show again checkbox
                InkWell(
                  onTap: () {
                    setState(() => _dontShowAgain = !_dontShowAgain);
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: Checkbox(
                          value: _dontShowAgain,
                          activeColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3)),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          onChanged: (val) {
                            setState(() => _dontShowAgain = val ?? false);
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Don\'t show again',
                        style: AppTextStyles.caption(
                                color: AppColors.textSecondary)
                            .copyWith(
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Action Buttons: Dismiss & Turn ON
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _handleDismiss(false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Got it',
                        style: AppTextStyles.caption(
                                color: AppColors.textSecondary)
                            .copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _handleDismiss(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        elevation: 0,
                      ),
                      child: Text(
                        'Turn ON',
                        style:
                            AppTextStyles.caption(color: Colors.white).copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter({required this.color, required this.borderColor});

  final Color color;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawLine(
        Offset(0, size.height), Offset(size.width / 2, 0), borderPaint);
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width, size.height),
        borderPaint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      color != oldDelegate.color || borderColor != oldDelegate.borderColor;
}
