import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_text_styles.dart';
import 'package:yathra_care/core/widgets/app_button.dart';
import 'package:yathra_care/features/auth/providers/auth_provider.dart';

class OtpInputSection extends ConsumerStatefulWidget {
  const OtpInputSection({super.key});

  @override
  ConsumerState<OtpInputSection> createState() => _OtpInputSectionState();
}

class _OtpInputSectionState extends ConsumerState<OtpInputSection> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onDigitChanged(int index, String value) {
    if (value.isNotEmpty) {
      if (index < 3) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else {
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }

    final code = _controllers.map((c) => c.text).join();
    ref.read(authNotifierProvider.notifier).setOtpCode(code);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final authNotifier = ref.read(authNotifierProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16.0),
        const Text(
          'Enter the OTP',
          style: AppTextStyles.subtitle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            4,
            (index) => SizedBox(
              width: 56.0,
              height: 56.0,
              child: TextField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: AppTextStyles.pinDigit,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(1),
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: (val) => _onDigitChanged(index, val),
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.zero,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(color: AppColors.border, width: 1.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                  fillColor: AppColors.background,
                  filled: true,
                ),
              ),
            ),
          ),
        ),
        if (authState.errorMessage != null) ...[
          const SizedBox(height: 8.0),
          Text(
            authState.errorMessage!,
            style: const TextStyle(color: Colors.red, fontSize: 12.0),
          ),
        ],
        const SizedBox(height: 32.0),
        AppButton(
          text: 'SUBMIT',
          isLoading: authState.isLoading,
          onPressed: () => authNotifier.verifyOtp(),
        ),
        const SizedBox(height: 16.0),
        TextButton(
          onPressed: () => authNotifier.backToPhoneInput(),
          child: const Text(
            'Change Mobile Number',
            style: AppTextStyles.footerLink,
          ),
        ),
      ],
    );
  }
}
