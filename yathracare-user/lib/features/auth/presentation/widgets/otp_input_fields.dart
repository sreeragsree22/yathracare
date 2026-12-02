import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpInputFields extends StatefulWidget {
  final int length;
  final String? value;
  final ValueChanged<String> onChanged;

  const OtpInputFields({
    super.key,
    this.length = 6,
    this.value,
    required this.onChanged,
  });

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
      // Handle paste
      final cleanDigits = value.replaceAll(RegExp(r'[^0-9]'), '');
      for (int i = 0; i < cleanDigits.length && (index + i) < widget.length; i++) {
        _controllers[index + i].text = cleanDigits[i];
      }
      final nextIndex = (index + cleanDigits.length).clamp(0, widget.length - 1);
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
    final cs = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (index) {
        return Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 50.0, minWidth: 36.0),
            height: 52.0,
            margin: const EdgeInsets.symmetric(horizontal: 3.0),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10.0),
              border: Border.all(
                color: _controllers[index].text.isNotEmpty
                    ? cs.primary
                    : cs.outline,
                width: _controllers[index].text.isNotEmpty ? 1.4 : 0.8,
              ),
            ),
            child: TextField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 1,
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (val) => _onDigitChanged(index, val),
            ),
          ),
        );
      }),
    );
  }
}
