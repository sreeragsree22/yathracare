import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';

class OtpInputFields extends StatefulWidget {
  const OtpInputFields({
    super.key,
    required this.onChanged,
    this.value,
    this.length = 6,
  });

  final ValueChanged<String> onChanged;
  final String? value;
  final int length;

  @override
  State<OtpInputFields> createState() => _OtpInputFieldsState();
}

class _OtpInputFieldsState extends State<OtpInputFields> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (i) {
      final initialDigit = (widget.value != null && i < widget.value!.length)
          ? widget.value![i]
          : '';
      return TextEditingController(text: initialDigit);
    });
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void didUpdateWidget(OtpInputFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != oldWidget.value) {
      final current = _controllers.map((c) => c.text).join();
      if (current != widget.value) {
        for (int i = 0; i < widget.length; i++) {
          if (i < widget.value!.length) {
            _controllers[i].text = widget.value![i];
          } else {
            _controllers[i].clear();
          }
        }
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      // User pasted or typed multiple digits
      final cleanDigits = value.replaceAll(RegExp(r'[^0-9]'), '');
      for (int i = 0;
          i < cleanDigits.length && (index + i) < widget.length;
          i++) {
        _controllers[index + i].text = cleanDigits[i];
      }
      final nextIndex =
          (index + cleanDigits.length).clamp(0, widget.length - 1);
      _focusNodes[nextIndex].requestFocus();
    } else if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    final String currentOtp = _controllers.map((c) => c.text).join();
    widget.onChanged(currentOtp);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Prevent OTP boxes from over-stretching across tablet screens
        final double contentWidth =
            constraints.maxWidth > 400 ? 400 : constraints.maxWidth;
        final double maxBoxWidth =
            (contentWidth - (widget.length - 1) * 8) / widget.length;
        final double boxWidth = maxBoxWidth.clamp(38.0, 52.0);

        return Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: contentWidth,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(widget.length, (index) {
                return SizedBox(
                  width: boxWidth,
                  height: 52,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.inputBorder,
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (val) => _onDigitChanged(index, val),
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
