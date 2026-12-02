import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/features/mechanic/presentation/widgets/mechanic_stepper_header.dart';
import 'package:yathracare_provider/features/mechanic/providers/mechanic_providers.dart';

class MechanicReviewScreen extends ConsumerWidget {
  const MechanicReviewScreen({super.key});

  Future<void> _onSubmitPressed(BuildContext context, WidgetRef ref) async {
    final success = await ref.read(mechanicSubmissionProvider.notifier).submit();

    if (context.mounted) {
      if (success) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouter.mechanicDashboard,
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to submit mechanic profile. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personal = ref.watch(mechanicPersonalInfoProvider);
    final spec = ref.watch(mechanicSpecializationProvider);
    final docs = ref.watch(mechanicDocumentsProvider);
    final submissionState = ref.watch(mechanicSubmissionProvider);


    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFE),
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
                    style: AppTextStyles.headingMedium(color: AppColors.textPrimary).copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Review all your details before submission',
                    style: AppTextStyles.bodySmall(color: AppColors.textSecondary).copyWith(
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 4-Step Stepper Header (Step 4 active)
              const MechanicStepperHeader(currentStep: 4),

              const SizedBox(height: 14),

              // SECTION 1: Personal Information Card
              _buildReviewCard(
                title: 'Personal Information',
                iconData: Icons.person_outline,
                headerTrailing: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      personal.profileImagePath ?? 'assets/images/mechnanic.png',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.person,
                        size: 24,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                onEditTap: () => Navigator.of(context).pushNamed(AppRouter.mechanicPersonalInfo),
                child: Column(
                  children: [
                    _buildDetailRow('Full Name', personal.fullName),
                    _buildDetailRow('Contact Number', '+91 ${personal.contactNumber.isNotEmpty ? personal.contactNumber : personal.mobileNumber}'),
                    if (personal.whatsappNumber.isNotEmpty)
                      _buildDetailRow('WhatsApp Number', '+91 ${personal.whatsappNumber}'),
                    _buildDetailRow('Email', personal.emailAddress),
                    _buildDetailRow('Gender', personal.gender),
                    _buildDetailRow('Address', personal.address),
                    if (personal.workAreaName.isNotEmpty)
                      _buildDetailRow('Work Area Name', personal.workAreaName),
                    _buildDetailRow('ID Proof', '${personal.idType}\n${personal.idNumber}'),
                    _buildDetailRow('Language', personal.languages.join(', ')),
                    _buildDetailRow('Own a Vehicle', personal.ownsVehicle ? 'Yes' : 'No'),
                    _buildDetailRow('About Me', personal.aboutMe),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // SECTION 2: Specialization & Services Card
              _buildReviewCard(
                title: 'Specialization & Services',
                iconData: Icons.build_outlined,
                onEditTap: () => Navigator.of(context).pushNamed(AppRouter.mechanicSpecialization),
                child: Column(
                  children: [
                    _buildDetailChipsRow('Primary Specialization', spec.primarySpecializations.toList()),
                    _buildDetailChipsRow('Vehicle Categories', spec.vehicleCategories.toList()),
                    _buildDetailChipsRow('Vehicle Type', spec.vehicleTypes.toList()),
                    _buildDetailRow('Years of Experience', spec.yearsOfExperience),
                    _buildDetailRow('Jobs Completed', '${spec.jobsCompleted ?? 0}+ Jobs'),
                    _buildDetailChipsRow('Brands Experienced With', spec.brandsExperienced.toList()),
                    _buildDetailChipsRow('Service Type', spec.serviceTypes.toList()),
                    _buildDetailChipsRow('Working Days', spec.workingDays.toList()),
                    _buildDetailRow('Working Hours', '${spec.startTime}  →  ${spec.endTime}'),
                    _buildDetailChipsRow('Certifications', spec.certifications.toList()),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // SECTION 3: Uploaded Documents Card
              _buildReviewCard(
                title: 'Uploaded Documents',
                iconData: Icons.assignment_outlined,
                onEditTap: () => Navigator.of(context).pushNamed(AppRouter.mechanicUploadDocuments),
                child: Column(
                  children: [
                    for (final doc in docs.documents) ...[
                      () {
                        final bool isMandatory = doc.id == 'license'
                            ? personal.ownsVehicle
                            : doc.isRequired;
                        final bool hasDoc =
                            doc.isUploaded || doc.fileName != null;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF5FF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: SvgPicture.asset(
                                  doc.iconSvgPath,
                                  width: 18,
                                  height: 18,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                    Icons.insert_drive_file_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: doc.title,
                                            style: AppTextStyles.bodySmall(
                                                    color: AppColors.textPrimary)
                                                .copyWith(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (isMandatory)
                                            const TextSpan(
                                              text: ' *',
                                              style: TextStyle(
                                                  color: AppColors.error,
                                                  fontSize: 10),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      doc.fileName ??
                                          (doc.isUploaded
                                              ? '${doc.id}.jpeg'
                                              : 'Not uploaded'),
                                      style: AppTextStyles.caption(
                                              color: AppColors.textSecondary)
                                          .copyWith(fontSize: 9),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: hasDoc
                                      ? const Color(0xFFEAF8ED)
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      doc.isUploaded
                                          ? 'Uploaded'
                                          : (doc.fileName != null
                                              ? 'Selected'
                                              : 'Optional'),
                                      style: TextStyle(
                                        color: hasDoc
                                            ? AppColors.success
                                            : AppColors.textSecondary,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      hasDoc
                                          ? Icons.check_circle
                                          : Icons.info_outline,
                                      size: 12,
                                      color: hasDoc
                                          ? AppColors.success
                                          : AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }(),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Info Warning Notice
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5FD),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFD0DEF5)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Please Review Carefully\n',
                              style: AppTextStyles.bodySmall(color: AppColors.primary).copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: 'Make sure all the information provided is correct. Once submitted, you may not be able to edit it.',
                              style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                                fontSize: 9.5,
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
                          border: Border.all(color: AppColors.primary, width: 1.2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'BACK',
                          style: AppTextStyles.headingSmall(color: AppColors.primary).copyWith(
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

  Widget _buildReviewCard({
    required String title,
    required IconData iconData,
    Widget? headerTrailing,
    required VoidCallback onEditTap,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(iconData, size: 16, color: AppColors.primary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.bodySmall(color: AppColors.textPrimary).copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (headerTrailing != null) ...[
                headerTrailing,
                const SizedBox(width: 8),
              ],
              GestureDetector(
                onTap: onEditTap,
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(Icons.edit_outlined, size: 18, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const Divider(height: 16, color: AppColors.border),
          child,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                fontSize: 10,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall(color: AppColors.textPrimary).copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailChipsRow(String label, List<String> chips) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                fontSize: 10,
              ),
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: chips.map((c) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F5FA),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Text(
                    c,
                    style: AppTextStyles.caption(color: AppColors.textPrimary).copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
