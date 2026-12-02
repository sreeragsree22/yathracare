import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/core/widgets/app_header.dart';
import 'package:yathracare_provider/features/auth/data/models/auth_state_model.dart';
import 'package:yathracare_provider/features/auth/presentation/widgets/debug_console_overlay.dart';
import 'package:yathracare_provider/features/auth/presentation/widgets/otp_input_fields.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  bool _isOtpSent = false;
  Timer? _timer;
  int _secondsRemaining = 300;

  @override
  void initState() {
    super.initState();
    final authState = ref.read(authNotifierProvider);
    if (authState.phoneNumber.isNotEmpty) {
      _phoneController.text = authState.phoneNumber;
    }
    if (authState.status == AuthStatus.otpSent) {
      _isOtpSent = true;
      _secondsRemaining = authState.expiresIn > 0 ? authState.expiresIn : 300;
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        if (mounted) {
          setState(() {
            _secondsRemaining--;
          });
        }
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

  void _handleChangePhone() {
    setState(() {
      _isOtpSent = false;
      _timer?.cancel();
    });
    ref.read(authNotifierProvider.notifier).setOtp('');
  }

  Future<void> _handleSendOtp() async {
    if (ref.read(authNotifierProvider).isLoading) return;
    final notifier = ref.read(authNotifierProvider.notifier);
    notifier.setPhoneNumber(_phoneController.text.trim());
    final bool success = await notifier.sendOtp();
    if (success && mounted) {
      final authState = ref.read(authNotifierProvider);
      setState(() {
        _isOtpSent = true;
        _secondsRemaining = authState.expiresIn > 0 ? authState.expiresIn : 300;
      });
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(authState.successMessage ?? 'OTP generated successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _handleResendOtp() async {
    final authState = ref.read(authNotifierProvider);
    if (_secondsRemaining > 0 || authState.isLoading) return;
    final notifier = ref.read(authNotifierProvider.notifier);
    final bool success = await notifier.resendOtp();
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
    if (ref.read(authNotifierProvider).isLoading) return;
    final notifier = ref.read(authNotifierProvider.notifier);
    final bool success = await notifier.verifyOtp();
    if (success && mounted) {
      final authState = ref.read(authNotifierProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(authState.successMessage ?? 'OTP verified successfully'),
          backgroundColor: AppColors.success,
        ),
      );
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

    return Scaffold(
      backgroundColor: const Color(0xFFD6E8FD),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 600;

          if (isTablet) {
            final double availableContentHeight = constraints.maxHeight - 70;
            final double cardEstimatedHeight = _isOtpSent ? 460 : 360;
            final double remainingSpace =
                availableContentHeight - cardEstimatedHeight;
            final double topPadding = remainingSpace > 0
                ? (remainingSpace * 0.58).clamp(140.0, 320.0)
                : 20.0;

            return SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Stack(
                children: [
                  // Full Background Hero Illustration - covers screen seamlessly without cutoff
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

                  // App Header: Logo on Left, Need Help on Right
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: AppHeader(),
                    ),
                  ),

                  // Partner With Yatra Care Text - positioned in higher section under the logo
                  Positioned(
                    top: 85,
                    left: 24,
                    right: 24,
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Partner With Yatra Care',
                            style: AppTextStyles.headingMedium(
                                    color: AppColors.textPrimary)
                                .copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                          Text(
                            'Grow Your Business',
                            style: AppTextStyles.headingMedium(
                                    color: AppColors.primary)
                                .copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Join thousands of trusted service providers\nand reach more customers every day.',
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
                  ),

                  // Scrollable Tablet Content - Form is centered, positioned gracefully down
                  Positioned.fill(
                    top: 70,
                    child: SafeArea(
                      top: false,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(24, topPadding, 24, 40),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 26, vertical: 24),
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
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Welcome!',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.headingLarge(
                                            color: AppColors.textPrimary)
                                        .copyWith(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Login to your provider Account',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodyMedium(
                                            color: AppColors.textSecondary)
                                        .copyWith(
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  _buildMobileSection(authNotifier),
                                  if (_isOtpSent) ...[
                                    const SizedBox(height: 18),
                                    _buildOtpSection(authState, authNotifier),
                                  ],
                                  if (authState.errorMessage != null) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: AppColors.error.withAlpha(20),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color:
                                                AppColors.error.withAlpha(80)),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.error_outline,
                                              size: 16, color: AppColors.error),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              authState.errorMessage!,
                                              style: AppTextStyles.bodySmall(
                                                      color: AppColors.error)
                                                  .copyWith(fontSize: 11),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 22),
                                  _buildActionsSection(authState),
                                  if (kDebugMode) const DebugConsoleSection(),
                                ],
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

          // Mobile Layout
          return SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 380,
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
                  top: 90,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Partner With Yatra Care',
                        style: AppTextStyles.headingMedium(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        'Grow Your Business',
                        style: AppTextStyles.headingMedium(
                                color: AppColors.primary)
                            .copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Join thousands of trusted service providers\nand reach more customers every day.',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textSecondary)
                            .copyWith(
                          fontSize: 10.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned.fill(
                  top: 70,
                  child: SafeArea(
                    top: false,
                    child: LayoutBuilder(
                      builder: (context, cardConstraints) {
                        final double bottomInset =
                            MediaQuery.of(context).viewInsets.bottom;
                        final double defaultOffset = _isOtpSent
                            ? (cardConstraints.maxHeight > 750 ? 190.0 : 125.0)
                            : (cardConstraints.maxHeight > 680 ? 240.0 : 180.0);
                        final double topOffset =
                            bottomInset > 0 ? 16.0 : defaultOffset;

                        return SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16, topOffset, 16, 20),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(36),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x24000000),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      'Welcome!',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.headingLarge(
                                              color: AppColors.textPrimary)
                                          .copyWith(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Login to your provider Account',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.bodyMedium(
                                              color: AppColors.textSecondary)
                                          .copyWith(
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _buildMobileSection(authNotifier),
                                if (_isOtpSent) ...[
                                  const SizedBox(height: 14),
                                  _buildOtpSection(authState, authNotifier),
                                ],
                                if (authState.errorMessage != null) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withAlpha(20),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: AppColors.error.withAlpha(80)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.error_outline,
                                            size: 16, color: AppColors.error),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            authState.errorMessage!,
                                            style: AppTextStyles.bodySmall(
                                                    color: AppColors.error)
                                                .copyWith(fontSize: 11),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 18),
                                _buildActionsSection(authState),
                                if (kDebugMode) const DebugConsoleSection(),
                              ],
                            ),
                          ),
                        );
                      },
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

  Widget _buildMobileSection(AuthNotifier authNotifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Mobile Number',
              style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_isOtpSent)
              GestureDetector(
                onTap: _handleChangePhone,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit_outlined,
                      size: 13,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Change',
                      style: AppTextStyles.actionLink().copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              )
            else
              GestureDetector(
                onTap: _handleSendOtp,
                child: Text(
                  'Send OTP',
                  style: AppTextStyles.actionLink().copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: _isOtpSent ? const Color(0xFFF7FAFE) : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.inputBorder,
              width: 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SvgPicture.asset(
                  AppImages.indiaFlagSvg,
                  width: 26,
                  height: 18,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Text('🇮🇳'),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '+91',
                style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                    .copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: 6),
              Container(
                height: 18,
                width: 1,
                color: AppColors.border,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  enabled: !_isOtpSent,
                  keyboardType: TextInputType.phone,
                  onChanged: (val) => authNotifier.setPhoneNumber(val),
                  style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                      .copyWith(
                    fontSize: 12,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter your Mobile Number',
                    hintStyle:
                        AppTextStyles.inputHint(color: AppColors.textHint)
                            .copyWith(
                      fontSize: 11,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOtpSection(AuthStateModel authState, AuthNotifier authNotifier) {
    final bool canResend = _secondsRemaining == 0 && !authState.isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter the OTP',
          style:
              AppTextStyles.inputLabel(color: AppColors.textPrimary).copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        OtpInputFields(
          length: 6,
          value: authState.otp,
          onChanged: (val) => authNotifier.setOtp(val),
        ),
        if (kDebugMode) const DebugOtpBanner(),
        const SizedBox(height: 10),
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
        const SizedBox(height: 6),
        Text(
          'We’ll send a 6 digit OTP to your mobile Number',
          style:
              AppTextStyles.bodySmall(color: AppColors.textSecondary).copyWith(
            fontSize: 9.5,
          ),
        ),
      ],
    );
  }

  Widget _buildActionsSection(AuthStateModel authState) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton(
          text: _isOtpSent ? 'VERIFY OTP' : 'SEND OTP',
          isLoading: authState.isLoading,
          height: 48,
          borderRadius: 12,
          icon: const Icon(
            AppIcons.arrowForward,
            size: 18,
            color: AppColors.textWhite,
          ),
          onPressed: authState.isLoading
              ? null
              : (_isOtpSent ? _handleVerifyOtp : _handleSendOtp),
        ),
      ],
    );
  }
}
