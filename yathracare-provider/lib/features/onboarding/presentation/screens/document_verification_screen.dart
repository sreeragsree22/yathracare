import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/utils/document_file_helper.dart';
import 'package:yathracare_provider/core/widgets/app_button.dart';
import 'package:yathracare_provider/core/widgets/app_header.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/document_verification_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/service_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/stepper_header.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class DocumentVerificationScreen extends ConsumerStatefulWidget {
  const DocumentVerificationScreen({super.key});

  @override
  ConsumerState<DocumentVerificationScreen> createState() =>
      _DocumentVerificationScreenState();
}

class _DocumentVerificationScreenState
    extends ConsumerState<DocumentVerificationScreen> {
  String? _selectedBranchForDocs;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      final bool isAddNew = (args is Map && args['isAddNewService'] == true);
      final String? initialCat = (args is Map && args['initialServiceCategory'] is String)
          ? args['initialServiceCategory'] as String
          : null;

      if (isAddNew && initialCat != null && initialCat.isNotEmpty) {
        ref.read(activeServiceTabProvider.notifier).state = initialCat;
      } else {
        final selectedTypes = ref.read(selectedBusinessTypesProvider);
        final activeCategories =
            selectedTypes.where((b) => b != 'mechanic').toList();
        if (activeCategories.isNotEmpty) {
          ref.read(activeServiceTabProvider.notifier).state =
              activeCategories.first;
        }
      }
    });
  }

  String _getCategoryTitle(String id) {
    switch (id) {
      case 'workshop':
        return 'Workshop';
      case 'towing':
        return 'Towing';
      case 'fuel':
        return 'Fuel Service';
      case 'taxi_service':
        return 'Taxi Service';
      case 'vehicle_care':
        return 'Vehicle Care';
      case 'doorstep_service':
        return 'Doorstep Service';
      default:
        return id.replaceAll('_', ' ').toUpperCase();
    }
  }

  String _resolveBranchBusinessName(LocationItemModel loc, String catId) {
    final bDetailsMap = ref.read(perServiceBusinessDetailsProvider);
    final sDetails = bDetailsMap['${loc.id}:$catId'] ??
        bDetailsMap[loc.id] ??
        (loc.isPrimary ? bDetailsMap[catId] : null);
    final localName = sDetails?.businessName.trim();
    if (localName != null &&
        localName.isNotEmpty &&
        localName.toLowerCase() != 'pending') {
      return localName;
    }
    final serverData =
        ref.read(onboardingCompleteDetailsProvider).value?.data;
    final serverBDetail = serverData?.businessDetails['${loc.id}:$catId'] ??
        serverData?.businessDetails[catId];
    final serverName = serverBDetail?.businessName.trim();
    if (serverName != null &&
        serverName.isNotEmpty &&
        serverName.toLowerCase() != 'pending') {
      return serverName;
    }
    final providerName = serverData?.provider?.businessName.trim();
    if (providerName != null &&
        providerName.isNotEmpty &&
        providerName.toLowerCase() != 'pending') {
      return providerName;
    }
    return loc.name.isNotEmpty ? loc.name : 'Main Branch';
  }

  Future<void> _showDocumentSourceSheet({
    required String catId,
    required DocumentItemModel doc,
    String? branchId,
  }) async {
    // If branch-specific upload, verify that branch has a valid backend ID
    if (branchId != null && branchId.isNotEmpty && branchId != 'all') {
      final branches = ref.read(branchesProvider);
      final match = branches.where((b) => b.id == branchId);
      if (match.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Branch not found. Please save business details first before uploading branch documents.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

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
                  style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                      .copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Supported formats: PDF, JPG, PNG, WEBP (Max 5 MB)',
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
                    child: const Icon(Icons.file_present_outlined, color: AppColors.primary),
                  ),
                  title: Text(
                    'Choose File / PDF Document',
                    style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Browse PDF, PNG, or JPG from device storage',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickDocumentFile(catId: catId, doc: doc, branchId: branchId);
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
                    child: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
                  ),
                  title: Text(
                    'Scan / Capture with Camera',
                    style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Take a clear photo of your document with camera',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _captureDocumentCamera(catId: catId, doc: doc, branchId: branchId);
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
                    child: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
                  ),
                  title: Text(
                    'Choose from Photo Gallery',
                    style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Select existing document image from gallery',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickDocumentGallery(catId: catId, doc: doc, branchId: branchId);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDocumentFile({
    required String catId,
    required DocumentItemModel doc,
    String? branchId,
  }) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        // User canceled selection - do not mark as uploaded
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
        catId: catId,
        doc: doc,
        rawFile: File(pickedFile.path!),
        originalFilename: pickedFile.name,
        branchId: branchId,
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

  Future<void> _captureDocumentCamera({
    required String catId,
    required DocumentItemModel doc,
    String? branchId,
  }) async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 2400,
        maxHeight: 2400,
      );

      if (pickedFile == null) {
        // Canceled
        return;
      }

      await _processAndSelectFile(
        catId: catId,
        doc: doc,
        rawFile: File(pickedFile.path),
        originalFilename: pickedFile.name,
        branchId: branchId,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Camera error or permission denied: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickDocumentGallery({
    required String catId,
    required DocumentItemModel doc,
    String? branchId,
  }) async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2400,
        maxHeight: 2400,
      );

      if (pickedFile == null) {
        // Canceled
        return;
      }

      await _processAndSelectFile(
        catId: catId,
        doc: doc,
        rawFile: File(pickedFile.path),
        originalFilename: pickedFile.name,
        branchId: branchId,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gallery error or permission denied: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _processAndSelectFile({
    required String catId,
    required DocumentItemModel doc,
    required File rawFile,
    required String originalFilename,
    String? branchId,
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

    // Save locally in provider state for review before uploading
    ref.read(perServiceDocumentsProvider.notifier).selectDocumentFile(
      catId: catId,
      docId: doc.id,
      file: processed.file,
      originalFileName: processed.originalName,
      fileSizeBytes: processed.finalSizeBytes,
      branchId: branchId,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${doc.title} selected: ${processed.originalName} (${DocumentFileHelper.formatBytes(processed.finalSizeBytes)}). Tap Upload to submit.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _handleUploadDocument({
    required String catId,
    required DocumentItemModel doc,
    String? branchId,
  }) async {
    if (doc.localFilePath == null || doc.localFilePath!.isEmpty) {
      _showDocumentSourceSheet(catId: catId, doc: doc, branchId: branchId);
      return;
    }

    final file = File(doc.localFilePath!);
    if (!file.existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Local file no longer exists. Please re-select the document.'),
          backgroundColor: AppColors.error,
        ),
      );
      _showDocumentSourceSheet(catId: catId, doc: doc, branchId: branchId);
      return;
    }

    final docsNotifier = ref.read(perServiceDocumentsProvider.notifier);
    final response = await docsNotifier.uploadDocumentFile(
      catId: catId,
      docId: doc.id,
      file: file,
      originalFileName: doc.fileName,
      branchId: branchId ?? doc.branchId,
      title: doc.title,
    );

    if (mounted) {
      if (response.success && response.data.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${doc.title} uploaded successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.message.isNotEmpty
                  ? response.message
                  : 'Failed to upload ${doc.title}. Please try again.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _handleRetryUpload({
    required String catId,
    required DocumentItemModel doc,
    String? branchId,
  }) async {
    final docsNotifier = ref.read(perServiceDocumentsProvider.notifier);
    final response = await docsNotifier.retryUpload(
      catId: catId,
      docId: doc.id,
      branchId: branchId,
    );

    if (mounted && response != null) {
      if (response.success && response.data.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${doc.title} uploaded successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.message.isNotEmpty
                  ? response.message
                  : 'Retry failed. Please re-select the document.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _handleRemoveDocument({
    required String catId,
    required String docId,
    String? branchId,
  }) {
    ref
        .read(perServiceDocumentsProvider.notifier)
        .removeDocument(catId, docId, branchId: branchId);
  }

  void _showDocumentPreviewDialog(
    BuildContext context,
    DocumentItemModel doc, {
    VoidCallback? onUpload,
    VoidCallback? onReplace,
    VoidCallback? onRemove,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final hasLocalFile = doc.localFilePath != null &&
            doc.localFilePath!.isNotEmpty &&
            File(doc.localFilePath!).existsSync();
        final hasRemoteFile = (doc.remoteFileUrl != null && doc.remoteFileUrl!.isNotEmpty) ||
            (doc.remoteFilePath != null && doc.remoteFilePath!.isNotEmpty);
        final remoteUrl = (doc.remoteFileUrl != null && doc.remoteFileUrl!.isNotEmpty)
            ? doc.remoteFileUrl!
            : (doc.remoteFilePath != null ? ApiEndpoints.storageUrl(doc.remoteFilePath!) : '');
        final isImage = doc.isImage;

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppBar(
                title: Text(
                  doc.title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
                constraints: const BoxConstraints(maxHeight: 340, maxWidth: 350),
                color: isImage ? Colors.black : const Color(0xFFF8FAFC),
                padding: isImage ? EdgeInsets.zero : const EdgeInsets.all(20),
                child: Center(
                  child: isImage
                      ? InteractiveViewer(
                          child: hasLocalFile
                              ? Image.file(
                                  File(doc.localFilePath!),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.broken_image,
                                    color: Colors.white54,
                                    size: 48,
                                  ),
                                )
                              : (hasRemoteFile
                                  ? Image.network(
                                      remoteUrl,
                                      fit: BoxFit.contain,
                                      loadingBuilder:
                                          (context, child, progress) {
                                        if (progress == null) return child;
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      },
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(
                                        Icons.broken_image,
                                        color: Colors.white54,
                                        size: 48,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.white54,
                                      size: 48,
                                    )),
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
                                  ? DocumentFileHelper.formatBytes(doc.fileSizeBytes!)
                                  : 'PDF Document (Ready)',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: doc.isUploaded ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: doc.isUploaded ? const Color(0xFFA7F3D0) : const Color(0xFFBFDBFE),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    doc.isUploaded ? Icons.verified : Icons.check_circle_outline,
                                    size: 14,
                                    color: doc.isUploaded ? AppColors.success : AppColors.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    doc.isUploaded ? 'Uploaded to Server' : 'Validated Local File',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: doc.isUploaded ? AppColors.success : AppColors.primary,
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (!doc.isUploaded && onUpload != null)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        icon: const Icon(Icons.cloud_upload_outlined, size: 16),
                        label: const Text('Upload Now', style: TextStyle(fontSize: 11)),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          onUpload();
                        },
                      ),
                    if (onReplace != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Replace', style: TextStyle(fontSize: 11)),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          onReplace();
                        },
                      ),
                    if (onRemove != null)
                      TextButton.icon(
                        icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                        label: const Text('Remove', style: TextStyle(fontSize: 11, color: AppColors.error)),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          onRemove();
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

  Future<void> _onSubmitPressed(BuildContext context) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isAddNew = (args is Map && args['isAddNewService'] == true);
    final String? initialCat = (args is Map && args['initialServiceCategory'] is String)
        ? args['initialServiceCategory'] as String
        : null;

    final List<String> activeCategories;
    if (isAddNew && args is Map && args['selectedServiceCategories'] is List) {
      activeCategories = (args['selectedServiceCategories'] as List)
          .map<String>((e) => ServiceIdentifiers.normalize(e.toString()))
          .where((e) => e.isNotEmpty && e != 'mechanic' && e != 'driver')
          .toList();
    } else {
      final selectedTypes = ref.read(selectedBusinessTypesProvider);
      activeCategories = selectedTypes
          .where((b) => b != 'mechanic' && b != 'driver')
          .map<String>((b) => ServiceIdentifiers.normalize(b))
          .where((b) => b.isNotEmpty)
          .toList();
    }
    if (activeCategories.isEmpty && initialCat != null && initialCat.isNotEmpty) {
      activeCategories.add(ServiceIdentifiers.normalize(initialCat));
    } else if (activeCategories.isEmpty) {
      activeCategories.add('workshop');
    }

      final branches = ref.read(branchesProvider);
      final docsNotifier = ref.read(perServiceDocumentsProvider.notifier);

      // Validate that Aadhaar Card is either already uploaded or has a local file ready to upload
      bool isAadhaarReady = false;
      for (final catId in activeCategories) {
        final catTitle = _getCategoryTitle(catId);
        final commonDocs =
            docsNotifier.getDocuments(catId, catTitle, branchId: null);
        final matchingAadhar = commonDocs.where(
          (d) => d.id == 'aadhar' || d.title.toLowerCase().contains('aadhaar'),
        );
        if (matchingAadhar.isNotEmpty) {
          final aadharDoc = matchingAadhar.first;
          final hasLocal = aadharDoc.localFilePath != null &&
              aadharDoc.localFilePath!.isNotEmpty &&
              File(aadharDoc.localFilePath!).existsSync();
          if (aadharDoc.isUploaded || hasLocal) {
            isAadhaarReady = true;
            break;
          }
        }
      }

      if (!isAadhaarReady) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Aadhaar Card is required. Please upload your Aadhaar Card to proceed.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      // Automatically upload any pending selected documents across ALL branches before continuing
      for (final catId in activeCategories) {
        final catTitle = _getCategoryTitle(catId);
        final offeringBranches = branches
            .where((b) => b.enabledServiceCategoryIds.contains(catId))
            .toList();
        final targetBranches = offeringBranches;

        // 1. Upload pending documents for each branch
        for (final b in targetBranches) {
          final branchDocs =
              docsNotifier.getDocuments(catId, catTitle, branchId: b.id);
          final pendingBranchDocs = branchDocs
              .where((d) => d.uploadStatus == DocumentUploadStatus.selected)
              .toList();

          for (final doc in pendingBranchDocs) {
            if (doc.localFilePath != null) {
              final file = File(doc.localFilePath!);
              if (file.existsSync()) {
                await docsNotifier.uploadDocumentFile(
                  catId: catId,
                  docId: doc.id,
                  file: file,
                  originalFileName: doc.fileName,
                  branchId: b.id,
                  title: doc.title,
                );
              }
            }
          }
        }

        // 2. Upload pending documents for common/null branch (Owner Documents: Aadhaar, Driving License)
        final commonDocs =
            docsNotifier.getDocuments(catId, catTitle, branchId: null);
        final pendingCommonDocs = commonDocs
            .where((d) => d.uploadStatus == DocumentUploadStatus.selected)
            .toList();

        for (final doc in pendingCommonDocs) {
          if (doc.localFilePath != null) {
            final file = File(doc.localFilePath!);
            if (file.existsSync()) {
              await docsNotifier.uploadDocumentFile(
                catId: catId,
                docId: doc.id,
                file: file,
                originalFileName: doc.fileName,
                branchId: null,
                title: doc.title,
              );
            }
          }
        }
      }

      // Post-upload check: ensure Aadhaar is uploaded
      bool isAadhaarUploaded = false;
      for (final catId in activeCategories) {
        final catTitle = _getCategoryTitle(catId);
        final commonDocs =
            docsNotifier.getDocuments(catId, catTitle, branchId: null);
        final matchingAadhar = commonDocs.where(
          (d) => d.id == 'aadhar' || d.title.toLowerCase().contains('aadhaar'),
        );
        if (matchingAadhar.isNotEmpty && matchingAadhar.first.isUploaded) {
          isAadhaarUploaded = true;
          break;
        }
      }

      if (!isAadhaarUploaded) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Aadhaar Card is required. Please upload your Aadhaar Card to proceed.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      if (context.mounted) {
        final args = ModalRoute.of(context)?.settings.arguments;
        final bool isFromProfile = (args is Map && args['fromProfile'] == true);
        if (isFromProfile) {
          Navigator.of(context).pop();
        } else {
          await Navigator.of(context).pushNamed(
            AppRouter.providerProfile,
            arguments: <String, dynamic>{
              'showSubmitForApproval': true,
              'isAddNewService': isAddNew,
              'initialServiceCategory': initialCat ??
                  (activeCategories.isNotEmpty ? activeCategories.first : null),
              'selectedServiceCategories': activeCategories,
              'initialBranchId': _selectedBranchForDocs,
            },
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final bool isAddNew = (args is Map && args['isAddNewService'] == true);
    final String? initialCat = (args is Map && args['initialServiceCategory'] is String)
        ? args['initialServiceCategory'] as String
        : null;

    final List<String> activeCategories;
    if (isAddNew && args is Map && args['selectedServiceCategories'] is List) {
      activeCategories = (args['selectedServiceCategories'] as List)
          .map<String>((e) => ServiceIdentifiers.normalize(e.toString()))
          .where((e) => e.isNotEmpty && e != 'mechanic' && e != 'driver')
          .toList();
    } else {
      final selectedTypes = ref.watch(selectedBusinessTypesProvider);
      activeCategories = selectedTypes
          .where((b) => b != 'mechanic' && b != 'driver')
          .map<String>((b) => ServiceIdentifiers.normalize(b))
          .where((b) => b.isNotEmpty)
          .toList();
    }
    if (activeCategories.isEmpty && initialCat != null && initialCat.isNotEmpty) {
      activeCategories.add(ServiceIdentifiers.normalize(initialCat));
    } else if (activeCategories.isEmpty) {
      activeCategories.add('workshop');
    }

    var activeCatId = ref.watch(activeServiceTabProvider);
    if (!activeCategories.contains(activeCatId)) {
      activeCatId = (initialCat != null && activeCategories.contains(initialCat))
          ? initialCat
          : activeCategories.first;
    }

    final int currentIndex = activeCategories.indexOf(activeCatId);
    final bool isLastTab = currentIndex == (activeCategories.length - 1);
    final catTitle = _getCategoryTitle(activeCatId);

    // Watch docsMap to ensure reactive updates
    ref.watch(perServiceDocumentsProvider);
    final docsNotifier = ref.read(perServiceDocumentsProvider.notifier);

    final branches = ref.watch(branchesProvider);
    final offeringBranches = branches
        .where((b) =>
            b.isCategoryEnabled(activeCatId) ||
            (b.isPrimary && b.enabledServiceCategoryIds.isEmpty))
        .toList();
    final locations =
        offeringBranches.map((b) => b.toLocationItemModel()).toList();

    // Default to the first branch if not set or invalid
    if (locations.isNotEmpty) {
      if (_selectedBranchForDocs == null ||
          _selectedBranchForDocs == 'all' ||
          !locations.any((l) => l.id == _selectedBranchForDocs)) {
        _selectedBranchForDocs = locations.first.id;
      }
    }

    final selectedLoc = locations.isNotEmpty
        ? locations.firstWhere((l) => l.id == _selectedBranchForDocs,
            orElse: () => locations.first)
        : null;

    final branchDocs = selectedLoc != null
        ? docsNotifier.getDocuments(
            activeCatId,
            catTitle,
            branchId: selectedLoc.id,
          )
        : <DocumentItemModel>[];

    // Owner Documents (Aadhaar & Driving License) are provider-level common documents (branchId: null).
    // Always accessible across all 17 services regardless of branch selection.
    final ownerDocs = docsNotifier.getDocuments(
      activeCatId,
      catTitle,
      branchId: null,
    );

    final currentDocs = [...ownerDocs, ...branchDocs];

    final int totalDocs = currentDocs.length;
    final int uploadedDocs = currentDocs.where((d) => d.isUploaded).length;
    final int pendingDocs = totalDocs - uploadedDocs;

    final completionMap = ref.watch(serviceCompletionMapProvider);
    final Map<String, bool> statusMap = {};
    for (final entry in completionMap.entries) {
      statusMap[entry.key] = entry.value.isDocsComplete;
    }

    final bool isFromProfile = (args is Map && args['fromProfile'] == true);

    return PopScope(
      canPop: !isFromProfile,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(context).pop();
      },
      child: Scaffold(
      backgroundColor: const Color(0xFFD6E0FC),
      body: SafeArea(
        top: true,
        bottom: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Top Header + 5-Step Stepper Bar
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFD6E0FC),
                      Color(0xFFF9F8FD),
                    ],
                  ),
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppHeader(),
                    StepperHeader(currentStep: 5),
                    SizedBox(height: 4),
                  ],
                ),
              ),

              // Sticky Service Navigation Tabs Bar
              ServiceNavigationTabsBar(
                selectedCategoryIds: activeCategories.toSet(),
                activeCategoryId: activeCatId,
                completionStatusMap: statusMap,
                onTabSelected: (newCatId) {
                  ref.read(activeServiceTabProvider.notifier).state = newCatId;
                },
              ),

              // Content Body
              Container(
                color: AppColors.background,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$catTitle Document Verification',
                      style: AppTextStyles.headingMedium(
                              color: AppColors.textPrimary)
                          .copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Upload required permits and compliance certificates for $catTitle',
                      style: AppTextStyles.bodySmall(
                              color: AppColors.textSecondary)
                          .copyWith(
                        fontSize: 10.5,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Status Indicator Bar for Active Service
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF5FD),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFC7DCFF)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatusChip('Uploaded',
                              '$uploadedDocs/$totalDocs', AppColors.primary),
                          _buildStatusChip(
                              'Pending',
                              '$pendingDocs',
                              pendingDocs > 0
                                  ? AppColors.warning
                                  : AppColors.success),
                        ],
                      ),
                    ),

                    if (locations.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Select Location to Verify Documents:',
                        style: AppTextStyles.caption(
                                color: AppColors.textSecondary)
                            .copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (int i = 0; i < locations.length; i++) ...[
                              () {
                                final loc = locations[i];
                                final isSelected =
                                    _selectedBranchForDocs == loc.id;
                                return GestureDetector(
                                  key:
                                      ValueKey('doc_branch_badge_${loc.id}_$i'),
                                  onTap: () => setState(
                                      () => _selectedBranchForDocs = loc.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    margin: const EdgeInsets.only(right: 6),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.surface,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.inputBorder,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          loc.isPrimary
                                              ? Icons.home_work_outlined
                                              : Icons.storefront_outlined,
                                          size: 13,
                                          color: isSelected
                                              ? Colors.white
                                              : AppColors.textPrimary,
                                        ),
                                        const SizedBox(width: 4),
                                        Builder(builder: (context) {
                                          final bizName = _resolveBranchBusinessName(loc, activeCatId);
                                          final label = bizName.isNotEmpty &&
                                                  bizName.toLowerCase() != 'pending' &&
                                                  bizName != loc.name
                                              ? '$bizName (${loc.name})'
                                              : (loc.name.isNotEmpty ? loc.name : 'Branch ${i + 1}');
                                          return Text(
                                            label,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: isSelected
                                                  ? Colors.white
                                                  : AppColors.textPrimary,
                                            ),
                                          );
                                        }),
                                        const SizedBox(width: 4),
                                        Icon(
                                          loc.isDocumentVerified
                                              ? Icons.check_circle
                                              : Icons.pending,
                                          size: 12,
                                          color: isSelected
                                              ? Colors.white
                                              : (loc.isDocumentVerified
                                                  ? AppColors.success
                                                  : AppColors.warning),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }(),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    const SizedBox(height: 6),

                    if (ownerDocs.isNotEmpty) ...[
                      Text(
                        'Owner Documents',
                        style: AppTextStyles.bodyMedium(
                                color: AppColors.textPrimary)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final doc in ownerDocs) ...[
                        _buildDocumentCard(
                          context: context,
                          doc: doc,
                          onSelectTap: () => _showDocumentSourceSheet(
                            catId: activeCatId,
                            doc: doc,
                          ),
                          onUploadTap: () => _handleUploadDocument(
                            catId: activeCatId,
                            doc: doc,
                          ),
                          onPreviewTap: () => _showDocumentPreviewDialog(
                            context,
                            doc,
                            onUpload: () => _handleUploadDocument(
                              catId: activeCatId,
                              doc: doc,
                            ),
                            onReplace: () => _showDocumentSourceSheet(
                              catId: activeCatId,
                              doc: doc,
                            ),
                            onRemove: () => _handleRemoveDocument(
                              catId: activeCatId,
                              docId: doc.id,
                            ),
                          ),
                          onRetryTap: () => _handleRetryUpload(
                            catId: activeCatId,
                            doc: doc,
                          ),
                          onRemoveTap: () => _handleRemoveDocument(
                            catId: activeCatId,
                            docId: doc.id,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 4),
                    ],

                    if (selectedLoc != null) ...[
                      // Branch Specific Document Section
                      ..._buildSelectedBranchDocSection(
                        context: context,
                        activeCatId: activeCatId,
                        selectedLoc: selectedLoc,
                        branchDocs: branchDocs,
                      ),
                    ],

                    const SizedBox(height: 8),

                    // Format Info Box
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF5FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFC7DCFF)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Supported formats: JPG, PNG, PDF (Max file size 5MB per document)',
                              style: AppTextStyles.bodySmall(
                                      color: AppColors.primary)
                                  .copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Bottom Action Buttons: BACK & NEXT / CONTINUE
                    () {
                      final int currentBranchIndex = selectedLoc != null
                          ? locations.indexWhere((l) => l.id == selectedLoc.id)
                          : -1;
                      final bool isMultiBranch = locations.length > 1;
                      final bool hasNextBranch = isMultiBranch &&
                          currentBranchIndex >= 0 &&
                          currentBranchIndex < locations.length - 1;

                      final String buttonText;
                      if (hasNextBranch) {
                        buttonText = 'NEXT';
                      } else if (!isLastTab) {
                        buttonText = 'NEXT SERVICE';
                      } else {
                        buttonText = 'CONTINUE';
                      }

                      return Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                final args = ModalRoute.of(context)?.settings.arguments;
                                final bool isFromProfile = (args is Map && args['fromProfile'] == true);
                                if (isFromProfile) {
                                  Navigator.of(context).pop();
                                  return;
                                }
                                if (currentBranchIndex > 0) {
                                  setState(() {
                                    _selectedBranchForDocs =
                                        locations[currentBranchIndex - 1].id;
                                  });
                                } else if (currentIndex > 0) {
                                  final prevCat =
                                      activeCategories[currentIndex - 1];
                                  ref
                                      .read(activeServiceTabProvider.notifier)
                                      .state = prevCat;
                                  final prevOffering = branches
                                      .where((b) =>
                                          b.isCategoryEnabled(prevCat) ||
                                          (b.isPrimary &&
                                              b.enabledServiceCategoryIds
                                                  .isEmpty))
                                      .toList();
                                  if (prevOffering.isNotEmpty) {
                                    setState(() {
                                      _selectedBranchForDocs =
                                          prevOffering.last.id;
                                    });
                                  }
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: AppColors.primary, width: 1.2),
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
                              text: buttonText,
                              height: 46,
                              borderRadius: 12,
                              isLoading: _isSubmitting,
                              icon: Icon(
                                (buttonText == 'CONTINUE')
                                    ? Icons.fact_check_outlined
                                    : AppIcons.arrowForward,
                                size: 18,
                                color: AppColors.textWhite,
                              ),
                              onPressed: _isSubmitting ? null : () {
                                if (hasNextBranch) {
                                  // Advance to next branch
                                  setState(() {
                                    _selectedBranchForDocs =
                                        locations[currentBranchIndex + 1].id;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          'Switched to ${locations[currentBranchIndex + 1].name}'),
                                      duration:
                                          const Duration(milliseconds: 900),
                                      backgroundColor: AppColors.primary,
                                    ),
                                  );
                                } else if (!isLastTab) {
                                  final nextCat =
                                      activeCategories[currentIndex + 1];
                                  ref
                                      .read(activeServiceTabProvider.notifier)
                                      .state = nextCat;
                                  final nextOffering = branches
                                      .where((b) =>
                                          b.isCategoryEnabled(nextCat) ||
                                          (b.isPrimary &&
                                              b.enabledServiceCategoryIds
                                                  .isEmpty))
                                      .toList();
                                  if (nextOffering.isNotEmpty) {
                                    setState(() {
                                      _selectedBranchForDocs =
                                          nextOffering.first.id;
                                    });
                                  }
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          'Switched to ${_getCategoryTitle(nextCat)}'),
                                      duration:
                                          const Duration(milliseconds: 900),
                                      backgroundColor: AppColors.primary,
                                    ),
                                  );
                                } else {
                                  _onSubmitPressed(context);
                                }
                              },
                            ),
                          ),
                        ],
                      );
                    }(),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildStatusChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
            fontSize: 9.5,
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentCard({
    required BuildContext context,
    required DocumentItemModel doc,
    required VoidCallback onSelectTap,
    VoidCallback? onUploadTap,
    VoidCallback? onPreviewTap,
    VoidCallback? onRetryTap,
    VoidCallback? onRemoveTap,
  }) {
    final bool isUploaded = doc.isUploaded;
    final bool isUploading = doc.uploadStatus == DocumentUploadStatus.uploading;
    final bool isFailed = doc.uploadStatus == DocumentUploadStatus.failed;
    final bool isSelected = doc.uploadStatus == DocumentUploadStatus.selected ||
        (!isUploaded && doc.localFilePath != null && doc.localFilePath!.isNotEmpty);

    Color borderColor;
    if (isFailed) {
      borderColor = AppColors.error;
    } else if (isUploaded) {
      borderColor = AppColors.success;
    } else if (isSelected) {
      borderColor = AppColors.primary;
    } else {
      borderColor = AppColors.border;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: (isUploaded || isFailed || isSelected) ? 1.2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isFailed
                      ? AppColors.error.withAlpha(20)
                      : (isUploaded
                          ? AppColors.success.withAlpha(20)
                          : (isSelected
                              ? AppColors.primary.withAlpha(20)
                              : AppColors.primary.withAlpha(15))),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(
                  doc.iconSvgPath,
                  width: 20,
                  height: 20,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    isFailed
                        ? Icons.error_outline
                        : (isUploaded
                            ? Icons.verified
                            : (doc.isPdf
                                ? Icons.picture_as_pdf
                                : Icons.description_outlined)),
                    size: 20,
                    color: isFailed
                        ? AppColors.error
                        : (isUploaded ? AppColors.success : AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            doc.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium(
                                    color: AppColors.textPrimary)
                                .copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (doc.isRequired) ...[
                          const SizedBox(width: 3),
                          const Text('*',
                              style: TextStyle(
                                  color: AppColors.error, fontSize: 11)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doc.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(
                              color: AppColors.textSecondary)
                          .copyWith(
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isUploading)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.textWhite,
                        ),
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Uploading',
                        style: TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              else if (isFailed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onRetryTap != null)
                      InkWell(
                        onTap: onRetryTap,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.refresh,
                                  size: 13, color: AppColors.textWhite),
                              SizedBox(width: 3),
                              Text(
                                'Retry',
                                style: TextStyle(
                                  color: AppColors.textWhite,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: onSelectTap,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.inputBorder),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.folder_open,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                )
              else if (isUploaded)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check,
                              size: 12, color: AppColors.textWhite),
                          SizedBox(width: 3),
                          Text(
                            'Uploaded',
                            style: TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onRemoveTap != null) ...[
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: onRemoveTap,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 12,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ],
                )
              else if (isSelected)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onUploadTap != null)
                      InkWell(
                        onTap: onUploadTap,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.cloud_upload_outlined,
                                  size: 12, color: AppColors.textWhite),
                              SizedBox(width: 4),
                              Text(
                                'Upload',
                                style: TextStyle(
                                  color: AppColors.textWhite,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (onRemoveTap != null) ...[
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: onRemoveTap,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 12,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ],
                )
              else
                InkWell(
                  onTap: onSelectTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.upload_file,
                          size: 13,
                          color: AppColors.textWhite,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Upload',
                          style: TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (doc.fileName != null && doc.fileName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: isFailed
                    ? const Color(0xFFFEF2F2)
                    : (isUploaded
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFEFF6FF)),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isFailed
                      ? const Color(0xFFFECACA)
                      : (isUploaded
                          ? const Color(0xFFBBF7D0)
                          : const Color(0xFFBFDBFE)),
                ),
              ),
              child: Row(
                children: [
                  if (doc.isImage && doc.localFilePath != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.file(
                        File(doc.localFilePath!),
                        width: 24,
                        height: 24,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else
                    Icon(
                      isFailed
                          ? Icons.error_outline
                          : (isUploaded
                              ? Icons.check_circle_outline
                              : (doc.isPdf
                                  ? Icons.picture_as_pdf
                                  : Icons.attachment)),
                      size: 14,
                      color: isFailed
                          ? AppColors.error
                          : (isUploaded
                              ? AppColors.success
                              : (doc.isPdf
                                  ? const Color(0xFFDC2626)
                                  : AppColors.primary)),
                    ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${doc.fileName}${doc.fileSizeBytes != null ? ' (${DocumentFileHelper.formatBytes(doc.fileSizeBytes!)})' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isFailed
                            ? AppColors.error
                            : (isUploaded
                                ? AppColors.success
                                : AppColors.textPrimary),
                      ),
                    ),
                  ),
                  if (onPreviewTap != null &&
                      (doc.localFilePath != null ||
                          (doc.remoteFilePath != null &&
                              doc.remoteFilePath!.isNotEmpty) ||
                          doc.isUploaded)) ...[
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: onPreviewTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.visibility_outlined,
                                size: 12, color: AppColors.primary),
                            SizedBox(width: 2),
                            Text(
                              'Preview',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: onSelectTap,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      child: const Icon(Icons.refresh,
                          size: 14, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (isFailed &&
              doc.errorMessage != null &&
              doc.errorMessage!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              doc.errorMessage!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }



  List<Widget> _buildSelectedBranchDocSection({
    required BuildContext context,
    required String activeCatId,
    required LocationItemModel selectedLoc,
    required List<DocumentItemModel> branchDocs,
  }) {
    return [
      Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF5FD),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFBED4FA)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.storefront_outlined,
                  size: 16, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Builder(builder: (context) {
                    final bizName = _resolveBranchBusinessName(selectedLoc, activeCatId);
                    final title = bizName.isNotEmpty &&
                            bizName.toLowerCase() != 'pending' &&
                            bizName != selectedLoc.name
                        ? '$bizName (${selectedLoc.name})'
                        : 'Branch: ${selectedLoc.name}';
                    return Text(
                      title,
                      style: AppTextStyles.bodyMedium(color: AppColors.primary)
                          .copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    );
                  }),
                  Text(
                    selectedLoc.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(color: AppColors.textSecondary)
                        .copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      for (final doc in branchDocs) ...[
        _buildDocumentCard(
          context: context,
          doc: doc,
          onSelectTap: () => _showDocumentSourceSheet(
            catId: activeCatId,
            doc: doc,
            branchId: selectedLoc.id,
          ),
          onUploadTap: () => _handleUploadDocument(
            catId: activeCatId,
            doc: doc,
            branchId: selectedLoc.id,
          ),
          onPreviewTap: () => _showDocumentPreviewDialog(
            context,
            doc,
            onUpload: () => _handleUploadDocument(
              catId: activeCatId,
              doc: doc,
              branchId: selectedLoc.id,
            ),
            onReplace: () => _showDocumentSourceSheet(
              catId: activeCatId,
              doc: doc,
              branchId: selectedLoc.id,
            ),
            onRemove: () => _handleRemoveDocument(
              catId: activeCatId,
              docId: doc.id,
              branchId: selectedLoc.id,
            ),
          ),
          onRetryTap: () => _handleRetryUpload(
            catId: activeCatId,
            doc: doc,
            branchId: selectedLoc.id,
          ),
          onRemoveTap: () => _handleRemoveDocument(
            catId: activeCatId,
            docId: doc.id,
            branchId: selectedLoc.id,
          ),
        ),
        const SizedBox(height: 10),
      ],
    ];
  }
}
