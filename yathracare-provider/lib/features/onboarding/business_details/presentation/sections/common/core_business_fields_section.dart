import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Top core business fields: Business Name and Owner Name.
class CoreBusinessFieldsSection extends StatelessWidget {
  final String categoryTitle;
  final TextEditingController businessNameController;
  final TextEditingController ownerNameController;
  final ValueChanged<String>? onBusinessNameChanged;
  final ValueChanged<String>? onOwnerNameChanged;

  const CoreBusinessFieldsSection({
    super.key,
    required this.categoryTitle,
    required this.businessNameController,
    required this.ownerNameController,
    this.onBusinessNameChanged,
    this.onOwnerNameChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Business Name Field
        _buildRequiredLabel('$categoryTitle Business Name'),
        const SizedBox(height: 6),
        _buildTextField(
          controller: businessNameController,
          hintText: 'e.g. ABC $categoryTitle Motors',
          onChanged: onBusinessNameChanged,
        ),

        const SizedBox(height: 16),

        // Owner Name Field
        _buildRequiredLabel('Owner Name'),
        const SizedBox(height: 6),
        _buildTextField(
          controller: ownerNameController,
          hintText: 'e.g. John Davis',
          onChanged: onOwnerNameChanged,
        ),
      ],
    );
  }

  Widget _buildRequiredLabel(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style:
              AppTextStyles.inputLabel(color: AppColors.textPrimary).copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Text(
          '*',
          style: TextStyle(
              color: AppColors.error,
              fontSize: 12,
              fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
          .copyWith(fontSize: 12),
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
            .copyWith(fontSize: 11.5),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// Bottom core business contact fields: Working Days, Working Hours, Contact Number, WhatsApp Number, Email.
class CoreBusinessContactSection extends StatelessWidget {
  final TextEditingController workingDaysController;
  final TextEditingController workingHoursController;
  final TextEditingController contactNumberController;
  final TextEditingController whatsappNumberController;
  final TextEditingController emailController;
  final bool sameAsContactNumber;
  final ValueChanged<String>? onWorkingDaysChanged;
  final ValueChanged<String>? onWorkingHoursChanged;
  final ValueChanged<String>? onContactNumberChanged;
  final ValueChanged<String>? onWhatsappNumberChanged;
  final ValueChanged<bool>? onSameAsContactChanged;
  final ValueChanged<String>? onEmailChanged;

  const CoreBusinessContactSection({
    super.key,
    required this.workingDaysController,
    required this.workingHoursController,
    required this.contactNumberController,
    required this.whatsappNumberController,
    required this.emailController,
    required this.sameAsContactNumber,
    this.onWorkingDaysChanged,
    this.onWorkingHoursChanged,
    this.onContactNumberChanged,
    this.onWhatsappNumberChanged,
    this.onSameAsContactChanged,
    this.onEmailChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Working Days & Hours Row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRequiredLabel('Working Days'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: workingDaysController,
                    hintText: 'e.g. Mon-Sun',
                    onChanged: onWorkingDaysChanged,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRequiredLabel('Working Hours'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: workingHoursController,
                    hintText: 'e.g. 09:00 AM - 09:00 PM',
                    onChanged: onWorkingHoursChanged,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Contact Number Field
        _buildRequiredLabel('Contact Number'),
        const SizedBox(height: 6),
        _buildPhoneField(
          controller: contactNumberController,
          hintText: 'Enter 10-digit contact number',
          prefixIcon: const Icon(AppIcons.phone,
              size: 16, color: AppColors.textSecondary),
          onChanged: onContactNumberChanged,
        ),

        const SizedBox(height: 16),

        // WhatsApp Number Field
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildRequiredLabel('WhatsApp Number'),
            InkWell(
              onTap: () {
                onSameAsContactChanged?.call(!sameAsContactNumber);
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 20,
                    width: 20,
                    child: Checkbox(
                      value: sameAsContactNumber,
                      activeColor: AppColors.primary,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4)),
                      onChanged: (val) {
                        onSameAsContactChanged?.call(val ?? false);
                      },
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Same as Contact',
                    style: AppTextStyles.caption(color: AppColors.textSecondary)
                        .copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _buildPhoneField(
          controller: whatsappNumberController,
          hintText: 'Enter 10-digit WhatsApp number',
          prefixIcon: SvgPicture.asset(
            AppIcons.whatsappSvg,
            width: 16,
            height: 16,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.chat_bubble_outline,
              size: 16,
              color: Color(0xFF25D366),
            ),
          ),
          onChanged: onWhatsappNumberChanged,
        ),

        const SizedBox(height: 16),

        // Email Address
        _buildRequiredLabel('Email Address'),
        const SizedBox(height: 6),
        _buildTextField(
          controller: emailController,
          hintText: 'example123@gmail.com',
          keyboardType: TextInputType.emailAddress,
          onChanged: onEmailChanged,
        ),
      ],
    );
  }

  Widget _buildRequiredLabel(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style:
              AppTextStyles.inputLabel(color: AppColors.textPrimary).copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Text(
          '*',
          style: TextStyle(
              color: AppColors.error,
              fontSize: 12,
              fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
          .copyWith(fontSize: 12),
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
            .copyWith(fontSize: 11.5),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildPhoneField({
    required TextEditingController controller,
    required String hintText,
    Widget? prefixIcon,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (prefixIcon != null) ...[
                  prefixIcon,
                  const SizedBox(width: 6),
                ],
                Text(
                  '+91',
                  style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                      .copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(Icons.keyboard_arrow_down,
                    size: 14, color: AppColors.textSecondary),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 20,
            color: AppColors.inputBorder,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              onChanged: onChanged,
              style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                  .copyWith(fontSize: 12),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
                    .copyWith(fontSize: 11.5),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
