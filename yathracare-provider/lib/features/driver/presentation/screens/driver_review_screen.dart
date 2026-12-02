import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/features/driver/presentation/widgets/driver_stepper_header.dart';
import 'package:yathracare_provider/features/driver/providers/driver_providers.dart';

class DriverReviewScreen extends ConsumerWidget {
  const DriverReviewScreen({super.key});

  Future<void> _onSubmitPressed(BuildContext context, WidgetRef ref) async {
    final success = await ref.read(driverSubmissionProvider.notifier).submit();
    if (!context.mounted) return;

    if (success) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Column(
            children: [
              Icon(Icons.check_circle_rounded,
                  color: AppColors.success, size: 54),
              SizedBox(height: 10),
              Text(
                'Application Submitted!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const Text(
            'Your driver profile has been submitted for verification by Yatra Care Admin. You can now access your Driver Dashboard.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRouter.driverDashboard,
                  (route) => false,
                );
              },
              child: const Text('GO TO DASHBOARD',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to submit driver profile. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(driverPersonalInfoProvider);
    final docsModel = ref.watch(driverDocumentsProvider);
    final submissionState = ref.watch(driverSubmissionProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        top: true,
        bottom: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Title (No top back arrow)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Review & Submit',
                    style: AppTextStyles.headingMedium(
                            color: AppColors.textPrimary)
                        .copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Review all your details before submission',
                    style:
                        AppTextStyles.bodySmall(color: AppColors.textSecondary)
                            .copyWith(
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 3-Step Stepper Header (Step 3 active)
              const DriverStepperHeader(currentStep: 3),

              const SizedBox(height: 14),

              // Personal Information Card (Matches Screenshot 4)
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x10000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Row with Avatar & Edit Icon
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_outline,
                                size: 20, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Personal Information',
                              style: AppTextStyles.headingSmall(
                                      color: AppColors.textPrimary)
                                  .copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset(
                                info.profileImagePath ??
                                    'assets/images/driver.png',
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  width: 36,
                                  height: 36,
                                  color: AppColors.primary.withAlpha(30),
                                  child: const Icon(Icons.person,
                                      color: AppColors.primary, size: 20),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRouter.driverPersonalInfo),
                              child: const Icon(Icons.edit_outlined,
                                  size: 18, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 10),

                    _buildInfoRow('Full Name', info.fullName),
                    _buildInfoRow('Mobile Number', '+91-${info.mobileNumber}'),
                    _buildInfoRow('Email', info.emailAddress),
                    _buildInfoRow('Age', '${info.age} Years'),
                    _buildInfoRow('Gender', info.gender),
                    _buildInfoRow('Address', info.address),
                    _buildInfoRow('ID Proof', info.idNumber),
                    _buildInfoRow(
                        'Years of Experience', info.yearsOfExperience),
                    _buildInfoRow('Availability', info.availability),
                    _buildInfoRow('Language', info.languages.join(', ')),
                    _buildInfoRow('Brands Experienced With',
                        info.brandsExperienced.join(', ')),
                    _buildInfoRow('Vehicle Categories',
                        info.vehicleCategories.join(', ')),
                    _buildInfoRow(
                        'Services Offered', info.servicesOffered.join(', ')),
                    _buildInfoRow(
                      'Service Highlights',
                      [
                        if (info.safeAndTrusted) 'Safe & Trusted',
                        if (info.onTimeService) 'On-Time Service',
                        if (info.cleanAndHygiene) 'Clean & Hygiene',
                      ].join(', '),
                    ),
                    _buildInfoRow('About Me', info.aboutMe),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Uploaded Documents Card (Matches Screenshot 4)
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x10000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.insert_drive_file_outlined,
                                size: 18, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Uploaded Documents',
                              style: AppTextStyles.headingSmall(
                                      color: AppColors.textPrimary)
                                  .copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRouter.driverUploadDocuments),
                          child: const Icon(Icons.edit_outlined,
                              size: 18, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 8),
                    for (final doc in docsModel.documents) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF5FF),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(Icons.assignment_outlined,
                                      size: 16, color: AppColors.primary),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: doc.title,
                                            style: AppTextStyles.bodyMedium(
                                                    color:
                                                        AppColors.textPrimary)
                                                .copyWith(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (doc.isRequired)
                                            const TextSpan(
                                              text: ' *',
                                              style: TextStyle(
                                                  color: AppColors.error,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      doc.fileName ?? '${doc.id}.jpeg',
                                      style: AppTextStyles.caption(
                                              color: AppColors.textSecondary)
                                          .copyWith(fontSize: 9),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF8EE),
                                borderRadius: BorderRadius.circular(6),
                                border:
                                    Border.all(color: const Color(0xFFBBE5B3)),
                              ),
                              child: const Row(
                                children: [
                                  Text(
                                    'Uploaded',
                                    style: TextStyle(
                                        fontSize: 9.5,
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(Icons.check_circle,
                                      size: 12, color: AppColors.success),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (doc != docsModel.documents.last)
                        const Divider(height: 1, color: AppColors.border),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Blue Notice Banner (Matches Screenshot 4)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFC7DCFF)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Please Review Carefully',
                            style: AppTextStyles.bodyMedium(
                                    color: AppColors.primary)
                                .copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Make sure all the information provided is correct. Once submitted, you may not be able to edit it',
                            style: AppTextStyles.caption(
                                    color: AppColors.textSecondary)
                                .copyWith(
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Bottom Navigation Row: [BACK] on left, [SUBMIT & COMPLETE →] on right
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: AppColors.primary, width: 1.2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'BACK',
                          style: AppTextStyles.headingSmall(
                                  color: AppColors.primary)
                              .copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: 'SUBMIT & COMPLETE →',
                      height: 48,
                      borderRadius: 12,
                      isLoading: submissionState.isLoading,
                      onPressed: () => _onSubmitPressed(context, ref),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTextStyles.caption(color: AppColors.textSecondary)
                  .copyWith(fontSize: 10),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
