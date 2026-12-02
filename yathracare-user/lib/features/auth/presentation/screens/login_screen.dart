import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_text_styles.dart';
import 'package:yathra_care/core/widgets/app_button.dart';
import 'package:yathra_care/core/widgets/app_text_field.dart';
import 'package:yathra_care/features/auth/data/models/auth_state.dart';
import 'package:yathra_care/features/auth/presentation/widgets/mechanic_header_widget.dart';
import 'package:yathra_care/features/auth/presentation/widgets/otp_input_fields.dart';
import 'package:yathra_care/features/auth/presentation/widgets/user_details_input_section.dart';
import 'package:yathra_care/features/auth/providers/auth_provider.dart';
import 'package:yathra_care/features/home/presentation/screens/home_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final TextEditingController _phoneController;
  Timer? _countdownTimer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    final initialPhone = ref.read(authNotifierProvider).mobile;
    _phoneController = TextEditingController(text: initialPhone);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _phoneController.dispose();
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _countdownTimer?.cancel();
    setState(() {
      _remainingSeconds = seconds > 0 ? seconds : 300;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  String _formatRemainingTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      // Start or restart countdown when OTP is successfully sent
      if (next.step == AuthStep.otpVerification &&
          (previous?.step != AuthStep.otpVerification || next.expiresIn != previous?.expiresIn)) {
        _startCountdown(next.expiresIn);
      }

      // If mobile updated externally, sync controller
      if (next.mobile != _phoneController.text && next.step == AuthStep.phoneInput) {
        _phoneController.text = next.mobile;
      }

      // Navigate directly to HomeScreen on successful authentication
      if (next.step == AuthStep.authenticated) {
        _countdownTimer?.cancel();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    });

    final authState = ref.watch(authNotifierProvider);
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final isOtpSent = authState.isOtpSent;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: authState.isUserDetails
            ? const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: UserDetailsInputSection(),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
              // Header Graphic
              const MechanicHeaderWidget(),
              const SizedBox(height: 24.0),

              // Mobile Number Input Field
              AppTextField(
                controller: _phoneController,
                hintText: 'Enter your Mobile Number',
                keyboardType: TextInputType.phone,
                onChanged: (val) {
                  authNotifier.setMobile(val);
                },
                prefixWidget: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3.0),
                      child: SvgPicture.asset(
                        AppIcons.indiaFlag,
                        width: 24.0,
                        height: 16.0,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    const Text(
                      '+91',
                      style: AppTextStyles.countryCode,
                    ),
                    const SizedBox(width: 8.0),
                    Container(
                      width: 1.0,
                      height: 20.0,
                      color: AppColors.border,
                    ),
                  ],
                ),
              ),

              // On-Page OTP Verification Section (appears on the same page once OTP is sent)
              if (isOtpSent) ...[
                const SizedBox(height: 20.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Enter the OTP',
                      style: AppTextStyles.subtitle.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: authState.isLoading
                          ? null
                          : () {
                              _countdownTimer?.cancel();
                              authNotifier.backToPhoneInput();
                            },
                      child: const Text(
                        'Change Number',
                        style: AppTextStyles.footerLink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),

                // Prefilled and Editable 6-digit OTP Field
                OtpInputFields(
                  length: 6,
                  value: authState.otpCode,
                  onChanged: (val) => authNotifier.setOtpCode(val),
                ),
                const SizedBox(height: 10.0),

                // Expiry Timer & Resend Option
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_remainingSeconds > 0)
                      Row(
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 15.0,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4.0),
                          Text(
                            'Expires in ${_formatRemainingTime(_remainingSeconds)}',
                            style: TextStyle(
                              fontSize: 12.0,
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )
                    else
                      const Text(
                        'OTP Expired',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: (authState.isLoading || _remainingSeconds > 270)
                          ? null
                          : () => authNotifier.sendOtp(),
                      child: Text(
                        'Resend OTP',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: (authState.isLoading || _remainingSeconds > 270)
                              ? cs.outline
                              : cs.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // Informational Success Message
              if (authState.infoMessage != null && authState.errorMessage == null) ...[
                const SizedBox(height: 10.0),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2F9E5),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: Color(0xFF06800B), size: 16.0),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Text(
                          authState.infoMessage!,
                          style: const TextStyle(
                            color: Color(0xFF06800B),
                            fontSize: 12.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Error Message Banner
              if (authState.errorMessage != null) ...[
                const SizedBox(height: 10.0),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDEDEC),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 16.0),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Text(
                          authState.errorMessage!,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 12.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24.0),

              // Submit / Verify Button (Prevents duplicate submissions via isLoading)
              AppButton(
                text: 'SUBMIT',
                isLoading: authState.isLoading,
                onPressed: () {
                  if (isOtpSent) {
                    authNotifier.verifyOtp();
                  } else {
                    authNotifier.sendOtp();
                  }
                },
              ),

              const SizedBox(height: 24.0),
            ],
          ),
        ),
      ),
    );
  }
}
