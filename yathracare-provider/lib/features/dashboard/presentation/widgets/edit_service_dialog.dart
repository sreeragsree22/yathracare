import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';

class EditServiceDialog extends StatefulWidget {
  const EditServiceDialog({
    super.key,
    required this.service,
  });

  final ServiceItemModel service;

  static Future<ServiceItemModel?> show(BuildContext context,
      {required ServiceItemModel service}) {
    return showDialog<ServiceItemModel>(
      context: context,
      barrierDismissible: true,
      builder: (context) => EditServiceDialog(service: service),
    );
  }

  @override
  State<EditServiceDialog> createState() => _EditServiceDialogState();
}

class _EditServiceDialogState extends State<EditServiceDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _locationController;
  late bool _isAvailable;
  late bool _isApproved;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.service.name);
    _categoryController = TextEditingController(text: widget.service.category);
    _locationController = TextEditingController(text: widget.service.location);
    _isAvailable = widget.service.isAvailable;
    _isApproved = widget.service.isApproved;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Edit Service',
                  style:
                      AppTextStyles.headingMedium(color: AppColors.textPrimary)
                          .copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded,
                      size: 20, color: AppColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Service Name Input
            Text('Service Name',
                style: AppTextStyles.caption(color: AppColors.textSecondary)
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.background,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.inputBorder)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.inputBorder)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.primary)),
              ),
              style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),

            // Category Input
            Text('Category',
                style: AppTextStyles.caption(color: AppColors.textSecondary)
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _categoryController,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.background,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.inputBorder)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.inputBorder)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.primary)),
              ),
              style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),

            // Location Input
            Text('Location',
                style: AppTextStyles.caption(color: AppColors.textSecondary)
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _locationController,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.background,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.inputBorder)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.inputBorder)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.primary)),
              ),
              style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 16),

            // Service Availability Switch
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Service Availability',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _isAvailable
                            ? 'Marked as Available'
                            : 'Marked as Not Available',
                        style: AppTextStyles.caption(
                          color: _isAvailable
                              ? AppColors.availableGreenText
                              : AppColors.notAvailableRedText,
                        ),
                      ),
                    ],
                  ),
                  Switch.adaptive(
                    value: _isAvailable,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) => setState(() => _isAvailable = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Admin Approval Status Switch (Interactive for Testing / Admin Simulation)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Admin Verification',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _isApproved
                            ? 'Approved by Admin'
                            : 'Pending Verification',
                        style: AppTextStyles.caption(
                          color: _isApproved
                              ? AppColors.primary
                              : AppColors.pendingAmberTitle,
                        ),
                      ),
                    ],
                  ),
                  Switch.adaptive(
                    value: _isApproved,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) => setState(() => _isApproved = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Save Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final updated = widget.service.copyWith(
                    name: _nameController.text.trim(),
                    category: _categoryController.text.trim(),
                    location: _locationController.text.trim(),
                    isAvailable: _isAvailable,
                    isApproved: _isApproved,
                  );
                  Navigator.of(context).pop(updated);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'Save Changes',
                  style: AppTextStyles.bodyMedium(color: Colors.white).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
