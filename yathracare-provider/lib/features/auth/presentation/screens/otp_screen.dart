import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/core/widgets/app_header.dart';
import 'package:yathracare_provider/features/auth/presentation/widgets/debug_console_overlay.dart';
import 'package:yathracare_provider/features/auth/presentation/widgets/otp_input_fields.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, this.mobileNumber});

  final String? mobileNumber;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  Timer? _timer;
  int _secondsRemaining = 300;

  @override
  void initState() {
    super.initState();
    final authState = ref.read(authNotifierProvider);
    _secondsRemaining = authState.expiresIn > 0 ? authState.expiresIn : 300;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _handleResendOtp() async {
    if (_secondsRemaining > 0) return;
    final notifier = ref.read(authNotifierProvider.notifier);
    final success = await notifier.resendOtp();
    if (success && mounted) {
      final updatedState = ref.read(authNotifierProvider);
      setState(() {
        _secondsRemaining =
            updatedState.expiresIn > 0 ? updatedState.expiresIn : 300;
      });
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(updatedState.successMessage ?? 'OTP resent successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _handleVerifyOtp() async {
    final notifier = ref.read(authNotifierProvider.notifier);
    final success = await notifier.verifyOtp();
    if (success && mounted) {
      final authState = ref.read(authNotifierProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(authState.successMessage ?? 'OTP verified successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      // Navigate to provider onboarding / app flow
      final destination = AppRouter.resolveInitialRoute(authState.provider);
      Navigator.of(context).pushNamedAndRemoveUntil(
        destination,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final displayMobile = widget.mobileNumber ?? authState.phoneNumber;

    return Scaffold(
      backgroundColor: const Color(0xFFD6E8FD),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 600;

          if (isTablet) {
            return SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      AppImages.loginHero,
                      alignment: Alignment.topCenter,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFFF8FAFE),
                      ),
                    ),
                  ),
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: AppHeader(),
                    ),
                  ),
                  Positioned.fill(
                    top: 70,
                    child: SafeArea(
                      top: false,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 40),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 26, vertical: 26),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x24000000),
                                    blurRadius: 16,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: _buildOtpContent(
                                authState: authState,
                                authNotifier: authNotifier,
                                displayMobile: displayMobile,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Mobile View
          return SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 340,
                  child: Image.asset(
                    AppImages.loginHero,
                    alignment: Alignment.topCenter,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFD6E8FD),
                    ),
                  ),
                ),
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: AppHeader(),
                  ),
                ),
                Positioned(
                  top: 85,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verification Code',
                        style: AppTextStyles.headingMedium(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enter the 6-digit OTP sent to your registered mobile number.',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textSecondary)
                            .copyWith(
                          fontSize: 11,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 250,
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x24000000),
                          blurRadius: 14,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: _buildOtpContent(
                        authState: authState,
                        authNotifier: authNotifier,
                        displayMobile: displayMobile,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOtpContent({
    required dynamic authState,
    required dynamic authNotifier,
    required String displayMobile,
  }) {
    final bool canResend = _secondsRemaining == 0 && !authState.isLoading;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withAlpha(20),
                ),
                child: const Icon(Icons.arrow_back,
                    size: 18, color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Verify Mobile',
              style: AppTextStyles.headingMedium(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Mobile Number Confirmation Row with Edit Option
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAFE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.phone_android_rounded,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    '+91 $displayMobile',
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Change',
                        style: AppTextStyles.caption(color: AppColors.primary)
                            .copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Text(
          'Enter 6-Digit OTP',
          style:
              AppTextStyles.inputLabel(color: AppColors.textPrimary).copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),

        // 6-Digit OTP Boxes
        OtpInputFields(
          length: 6,
          value: authState.otp,
          onChanged: (val) => authNotifier.setOtp(val),
        ),
        if (kDebugMode) const DebugOtpBanner(),

        const SizedBox(height: 14),

        // Countdown and Resend Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 14,
                  color: _secondsRemaining > 0
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatTime(_secondsRemaining),
                  style: AppTextStyles.caption(
                    color: _secondsRemaining > 0
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ).copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: canResend ? _handleResendOtp : null,
              child: Text(
                'Resend OTP',
                style: AppTextStyles.actionLink().copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: canResend
                      ? AppColors.primary
                      : AppColors.textSecondary.withAlpha(120),
                ),
              ),
            ),
          ],
        ),

        if (authState.errorMessage != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.error.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.error.withAlpha(80)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline,
                    size: 16, color: AppColors.error),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    authState.errorMessage!,
                    style: AppTextStyles.bodySmall(color: AppColors.error)
                        .copyWith(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 24),

        AppButton(
          text: 'VERIFY & CONTINUE',
          isLoading: authState.isLoading,
          height: 48,
          borderRadius: 12,
          icon: const Icon(
            AppIcons.arrowForward,
            size: 18,
            color: AppColors.textWhite,
          ),
          onPressed: _handleVerifyOtp,
        ),
        if (kDebugMode) const DebugConsoleSection(),
      ],
    );
  }
}
