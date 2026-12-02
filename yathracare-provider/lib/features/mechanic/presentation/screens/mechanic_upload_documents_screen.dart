import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/utils/document_file_helper.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/features/mechanic/presentation/widgets/mechanic_stepper_header.dart';
import 'package:yathracare_provider/features/mechanic/providers/mechanic_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/document_verification_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class MechanicUploadDocumentsScreen extends ConsumerStatefulWidget {
  const MechanicUploadDocumentsScreen({super.key});

  @override
  ConsumerState<MechanicUploadDocumentsScreen> createState() =>
      _MechanicUploadDocumentsScreenState();
}

class _MechanicUploadDocumentsScreenState
    extends ConsumerState<MechanicUploadDocumentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hydrateUploadedDocuments();
    });
  }

  Future<void> _hydrateUploadedDocuments() async {
    try {
      final completeRes =
          await ref.read(onboardingCompleteDetailsProvider.future);
      if (!mounted) return;
      final docs = completeRes.data?.documents;
      if (docs != null && docs.isNotEmpty) {
        ref
            .read(mechanicDocumentsProvider.notifier)
            .hydrateUploadedDocuments(docs);
      }
    } catch (_) {}
  }
  Future<void> _showDocumentSourceSheet(DocumentItemModel doc) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select ${doc.title}',
                  style:
                      AppTextStyles.headingSmall(color: AppColors.textPrimary)
                          .copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Supported formats: PDF, JPG, JPEG, PNG (Max 5 MB)',
                  style: AppTextStyles.caption(color: AppColors.textSecondary)
                      .copyWith(fontSize: 11),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.file_present_outlined,
                        color: AppColors.primary),
                  ),
                  title: Text(
                    'Choose File / PDF Document',
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Browse PDF, PNG, or JPG from device storage',
                    style:
                        TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickDocumentFile(doc);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.camera_alt_outlined,
                        color: AppColors.primary),
                  ),
                  title: Text(
                    'Scan / Capture with Camera',
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Take a clear photo of your document with camera',
                    style:
                        TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _captureDocumentCamera(doc);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.photo_library_outlined,
                        color: AppColors.primary),
                  ),
                  title: Text(
                    'Choose from Photo Gallery',
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Select existing document image from gallery',
                    style:
                        TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickDocumentGallery(doc);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDocumentFile(DocumentItemModel doc) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final pickedFile = result.files.single;
      if (pickedFile.path == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not access selected file path.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      await _processAndSelectFile(
        doc: doc,
        rawFile: File(pickedFile.path!),
        originalFilename: pickedFile.name,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting file: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _captureDocumentCamera(DocumentItemModel doc) async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 2400,
        maxHeight: 2400,
      );

      if (pickedFile == null) {
        return;
      }

      await _processAndSelectFile(
        doc: doc,
        rawFile: File(pickedFile.path),
        originalFilename: pickedFile.name,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Camera error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickDocumentGallery(DocumentItemModel doc) async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2400,
        maxHeight: 2400,
      );

      if (pickedFile == null) {
        return;
      }

      await _processAndSelectFile(
        doc: doc,
        rawFile: File(pickedFile.path),
        originalFilename: pickedFile.name,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gallery error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _processAndSelectFile({
    required DocumentItemModel doc,
    required File rawFile,
    required String originalFilename,
  }) async {
    ProcessedDocumentFile processed;
    try {
      processed = await DocumentFileHelper.validateAndProcessFile(
        rawFile,
        originalFilename,
      );
    } on DocumentValidationException catch (valErr) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(valErr.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to process document: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    ref.read(mechanicDocumentsProvider.notifier).selectDocumentFile(
          docId: doc.id,
          file: processed.file,
          originalName: processed.originalName,
          sizeBytes: processed.finalSizeBytes,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${doc.title} selected: ${processed.originalName} (${DocumentFileHelper.formatBytes(processed.finalSizeBytes)})',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _showDocumentPreviewDialog(DocumentItemModel doc) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final isImageFile = doc.isImage && doc.localFilePath != null;

        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppBar(
                title: Text(
                  doc.title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
              Container(
                constraints:
                    const BoxConstraints(maxHeight: 340, maxWidth: 350),
                color: isImageFile ? Colors.black : const Color(0xFFF8FAFC),
                padding:
                    isImageFile ? EdgeInsets.zero : const EdgeInsets.all(20),
                child: Center(
                  child: isImageFile
                      ? InteractiveViewer(
                          child: Image.file(
                            File(doc.localFilePath!),
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.broken_image,
                              color: Colors.white54,
                              size: 48,
                            ),
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.picture_as_pdf,
                                color: Color(0xFFDC2626),
                                size: 48,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              doc.fileName ?? 'PDF Document',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              doc.fileSizeBytes != null
                                  ? DocumentFileHelper.formatBytes(
                                      doc.fileSizeBytes!)
                                  : 'PDF Document (Ready)',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: doc.isUploaded
                                    ? const Color(0xFFECFDF5)
                                    : const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: doc.isUploaded
                                      ? const Color(0xFFA7F3D0)
                                      : const Color(0xFFBFDBFE),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    doc.isUploaded
                                        ? Icons.verified
                                        : Icons.check_circle_outline,
                                    size: 14,
                                    color: doc.isUploaded
                                        ? AppColors.success
                                        : AppColors.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    doc.isUploaded
                                        ? 'Uploaded to Server'
                                        : 'Validated Local File',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: doc.isUploaded
                                          ? AppColors.success
                                          : AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                      ),
                      icon: const Icon(Icons.refresh, size: 16),
                      label:
                          const Text('Replace', style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _showDocumentSourceSheet(doc);
                      },
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.delete_outline,
                          size: 16, color: AppColors.error),
                      label: const Text('Remove',
                          style:
                              TextStyle(fontSize: 11, color: AppColors.error)),
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        ref
                            .read(mechanicDocumentsProvider.notifier)
                            .removeDocument(doc.id);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _onContinuePressed() async {
    final uploadState = ref.read(mechanicDocumentUploadProvider);
    if (uploadState.isLoading) {
      return;
    }

    final docsModel = ref.read(mechanicDocumentsProvider);
    final personalInfo = ref.read(mechanicPersonalInfoProvider);

    final aadharDoc = docsModel.documents.firstWhere(
      (d) => d.id == 'aadhar',
      orElse: () => const DocumentItemModel(
        id: 'aadhar',
        title: 'Aadhaar Card',
        subtitle: '',
        iconSvgPath: '',
        isRequired: true,
      ),
    );

    final licenseDoc = docsModel.documents.firstWhere(
      (d) => d.id == 'license',
      orElse: () => const DocumentItemModel(
        id: 'license',
        title: 'Driving License',
        subtitle: '',
        iconSvgPath: '',
        isRequired: false,
      ),
    );

    // 1. Validate mandatory Aadhaar document
    final bool hasAadhar = aadharDoc.isUploaded ||
        (aadharDoc.localFilePath != null &&
            File(aadharDoc.localFilePath!).existsSync());

    // 2. Validate Driving License conditionally based on owns_vehicle
    final bool ownsVehicle = personalInfo.ownsVehicle;
    final bool hasLicense = licenseDoc.isUploaded ||
        (licenseDoc.localFilePath != null &&
            File(licenseDoc.localFilePath!).existsSync());

    if (!hasAadhar || (ownsVehicle && !hasLicense)) {
      final missing = <String>[];
      if (!hasAadhar) missing.add('Aadhaar Card');
      if (ownsVehicle && !hasLicense) missing.add('Driving License');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select mandatory documents: ${missing.join(' and ')}',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Submit selected documents in one multipart request
    final response = await ref
        .read(mechanicDocumentUploadProvider.notifier)
        .uploadSelectedDocuments();

    if (!mounted) return;

    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Mechanic documents uploaded successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pushNamed(AppRouter.mechanicReview);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Failed to upload mechanic documents. Please try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final docsModel = ref.watch(mechanicDocumentsProvider);
    final personalInfo = ref.watch(mechanicPersonalInfoProvider);
    final uploadState = ref.watch(mechanicDocumentUploadProvider);
    final isUploading = uploadState.isLoading;
    final bool isLicenseRequired = personalInfo.ownsVehicle;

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
              // Top Title
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upload Documents',
                    style: AppTextStyles.headingMedium(
                            color: AppColors.textPrimary)
                        .copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Verify your identity and skills to receive service requests',
                    style:
                        AppTextStyles.bodySmall(color: AppColors.textSecondary)
                            .copyWith(
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 4-Step Stepper Header (Step 3 active)
              const MechanicStepperHeader(currentStep: 3),

              const SizedBox(height: 14),

              // Document Cards (Exactly 5 fields: Aadhaar, License, Experience, Technical, Workshop Proof)
              for (final doc in docsModel.documents) ...[
                _buildDocumentUploadCard(
                  doc: doc,
                  isLicenseRequired: isLicenseRequired,
                ),
                const SizedBox(height: 10),
              ],

              const SizedBox(height: 8),

              // Security notice
              Row(
                children: [
                  const Icon(Icons.lock_outline,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Your Documents are safe and secure and will only be used for verification',
                      style:
                          AppTextStyles.caption(color: AppColors.textSecondary)
                              .copyWith(fontSize: 9),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Blue Shield Specification Box
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5FD),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD3E1FA)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_user,
                        color: AppColors.textWhite,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildShieldBullet('JPG, JPEG, PNG, PDF Supported'),
                          const SizedBox(height: 4),
                          _buildShieldBullet(
                              'Maximum file size : 5 MB per document'),
                          const SizedBox(height: 4),
                          _buildShieldBullet(
                            isLicenseRequired
                                ? 'Aadhaar Card and Driving License are required'
                                : 'Aadhaar Card is required (Driving License optional)',
                          ),
                          const SizedBox(height: 4),
                          _buildShieldBullet('Documents must be clearly visible'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Bottom Navigation Row: [BACK] on left, [CONTINUE →] on right
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: isUploading
                          ? null
                          : () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              } else {
                                Navigator.of(context).pushReplacementNamed(
                                    AppRouter.mechanicSpecialization);
                              }
                            },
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
                      text: isUploading ? 'UPLOADING...' : 'CONTINUE →',
                      height: 48,
                      borderRadius: 12,
                      isLoading: isUploading,
                      onPressed: isUploading ? null : _onContinuePressed,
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

  Widget _buildShieldBullet(String text) {
    return Row(
      children: [
        const Icon(Icons.check_circle, size: 14, color: AppColors.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style:
                AppTextStyles.bodySmall(color: AppColors.textPrimary).copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentUploadCard({
    required DocumentItemModel doc,
    required bool isLicenseRequired,
  }) {
    final bool isMandatory =
        doc.id == 'license' ? isLicenseRequired : doc.isRequired;

    final String displaySubtitle;
    if (doc.id == 'license') {
      displaySubtitle = isLicenseRequired
          ? 'Upload valid Driving License (Required - owns vehicle)'
          : 'Upload valid Driving License (Optional - no vehicle)';
    } else {
      displaySubtitle = doc.subtitle;
    }

    final bool hasFile =
        (doc.localFilePath != null && doc.localFilePath!.isNotEmpty) ||
            doc.isUploaded;
    final bool isUploading = doc.uploadStatus == DocumentUploadStatus.uploading;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMandatory
              ? (hasFile ? AppColors.success : AppColors.primary)
              : (hasFile ? AppColors.primary : AppColors.border),
          width: isMandatory ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(
                  doc.iconSvgPath,
                  width: 22,
                  height: 22,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.insert_drive_file_outlined,
                    size: 22,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: doc.title,
                            style: AppTextStyles.bodyMedium(
                                    color: AppColors.textPrimary)
                                .copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (isMandatory)
                            const TextSpan(
                              text: ' *',
                              style: TextStyle(
                                  color: AppColors.error,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                          if (!isMandatory)
                            const TextSpan(
                              text: ' (Optional)',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 9.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displaySubtitle,
                      style:
                          AppTextStyles.caption(color: AppColors.textSecondary)
                              .copyWith(fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (!hasFile)
                GestureDetector(
                  onTap: () => _showDocumentSourceSheet(doc),
                  child: Container(
                    width: 48,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAFD),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFC8D7ED),
                        width: 1.2,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.cloud_upload_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.visibility_outlined,
                          size: 20, color: AppColors.primary),
                      tooltip: 'Preview',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      onPressed: () => _showDocumentPreviewDialog(doc),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh,
                          size: 20, color: AppColors.textSecondary),
                      tooltip: 'Replace',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      onPressed: () => _showDocumentSourceSheet(doc),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 20, color: AppColors.error),
                      tooltip: 'Remove',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      onPressed: () => ref
                          .read(mechanicDocumentsProvider.notifier)
                          .removeDocument(doc.id),
                    ),
                  ],
                ),
            ],
          ),
          if (hasFile) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Icon(
                    doc.isPdf
                        ? Icons.picture_as_pdf
                        : Icons.image_outlined,
                    size: 16,
                    color: doc.isPdf
                        ? const Color(0xFFDC2626)
                        : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc.fileName ?? 'Selected Document',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (doc.fileSizeBytes != null)
                          Text(
                            '${doc.isPdf ? 'PDF' : 'Image'} • ${DocumentFileHelper.formatBytes(doc.fileSizeBytes!)}',
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isUploading)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(AppColors.primary),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: doc.isUploaded
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        doc.isUploaded ? 'UPLOADED' : 'READY',
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: doc.isUploaded
                              ? AppColors.success
                              : AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
