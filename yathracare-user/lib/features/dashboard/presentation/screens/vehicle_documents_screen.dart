import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/dashboard/data/models/vehicle_document_model.dart';
import 'package:yathra_care/features/dashboard/data/repositories/vehicle_document_repository.dart';
import 'package:yathra_care/features/dashboard/presentation/providers/vehicle_document_providers.dart';
import 'package:yathra_care/features/dashboard/presentation/widgets/document_preview_dialog.dart';
import 'package:yathra_care/features/dashboard/presentation/widgets/vehicle_document_card_widget.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';

class VehicleDocumentsScreen extends ConsumerStatefulWidget {
  final String vehicleId;

  const VehicleDocumentsScreen({
    super.key,
    required this.vehicleId,
  });

  @override
  ConsumerState<VehicleDocumentsScreen> createState() => _VehicleDocumentsScreenState();
}

class _VehicleDocumentsScreenState extends ConsumerState<VehicleDocumentsScreen> {
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(vehicleDocumentsProvider.notifier).loadDocuments(widget.vehicleId);
    });
  }

  void _handleUploadDocument(VehicleDocumentModel doc) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (ctx) => _DocumentUploadModal(
        vehicleId: widget.vehicleId,
        document: doc,
        onUploaded: () {
          ref.read(vehicleDocumentsProvider.notifier).loadDocuments(widget.vehicleId);
        },
      ),
    );
  }

  void _handlePreviewDocument(VehicleDocumentModel doc) {
    DocumentPreviewDialog.show(
      context,
      document: doc,
      onDownload: () => _handleDownloadDocument(doc),
    );
  }

  Future<void> _handleDownloadDocument(VehicleDocumentModel doc) async {
    final effectiveUrl = doc.effectiveFileUrl ?? doc.effectivePreviewUrl;
    final hasLocal = doc.localFilePath != null && File(doc.localFilePath!).existsSync();

    if (hasLocal) {
      final openRes = await OpenFilex.open(doc.localFilePath!);
      if (openRes.type != ResultType.done && mounted) {
        Share.shareXFiles([XFile(doc.localFilePath!)], text: doc.displayName);
      }
      return;
    }

    if (effectiveUrl == null || effectiveUrl.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No download URL available for this document.'),
            backgroundColor: AppColors.sosRed,
          ),
        );
      }
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 18.0,
              height: 18.0,
              child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white),
            ),
            const SizedBox(width: 12.0),
            Expanded(child: Text('Downloading ${doc.displayName}...')),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );

    try {
      final downloadedFile = await ref
          .read(vehicleDocumentsProvider.notifier)
          .downloadDocument(
            vehicleId: widget.vehicleId,
            document: doc,
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${doc.displayName} saved successfully!'),
          backgroundColor: Colors.green.shade700,
          action: SnackBarAction(
            label: 'OPEN',
            textColor: Colors.white,
            onPressed: () async {
              final res = await OpenFilex.open(downloadedFile.path);
              if (res.type != ResultType.done) {
                Share.shareXFiles([XFile(downloadedFile.path)], text: doc.displayName);
              }
            },
          ),
          duration: const Duration(seconds: 5),
        ),
      );

      final openResult = await OpenFilex.open(downloadedFile.path);
      if (openResult.type != ResultType.done) {
        Share.shareXFiles([XFile(downloadedFile.path)], text: doc.displayName);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      final err = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download ${doc.displayName}: $err'),
          backgroundColor: AppColors.sosRed,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _handleDeleteDocument(VehicleDocumentModel doc) {
    final isCustomAdded = doc.id.startsWith('doc_') ||
        (doc.documentType != 'aadhaar' && doc.documentType != 'driving_license' && doc.documentType != 'rc_book');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${doc.displayName}?'),
        content: Text(
          isCustomAdded
              ? 'Are you sure you want to remove this document from your vehicle?'
              : 'Are you sure you want to remove this uploaded document from your vehicle?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sosRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                if (doc.id.isNotEmpty && !doc.id.startsWith('placeholder_') && !doc.id.startsWith('doc_rc_') && !doc.id.startsWith('doc_insurance_') && !doc.id.startsWith('doc_puc_') && !doc.id.startsWith('doc_fitness_')) {
                  await ref.read(vehicleDocumentsProvider.notifier).deleteDocumentById(
                        vehicleId: widget.vehicleId,
                        docId: doc.id,
                        documentType: doc.documentType,
                      );
                } else if (isCustomAdded) {
                  ref.read(vehicleDocumentsProvider.notifier).removeDocumentPermanently(
                        vehicleId: widget.vehicleId,
                        docId: doc.id,
                      );
                } else {
                  ref.read(vehicleDocumentsProvider.notifier).deleteDocument(
                        vehicleId: widget.vehicleId,
                        documentType: doc.documentType,
                        docId: doc.id,
                      );
                }
              } catch (e) {
                debugPrint('ℹ️ [Delete document API error]: $e');
              }
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${doc.displayName} removed successfully')),
                );
              }
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _showAddNewDocumentBottomSheet() {
    final docsList = ref.read(vehicleDocumentsProvider)[widget.vehicleId] ??
        ref.read(vehicleDocumentsProvider.notifier).getDocumentsForVehicle(widget.vehicleId);

    final existingTypes = docsList
        .where((d) => d.status == DocumentStatus.uploaded)
        .map((d) => d.documentType.toLowerCase())
        .toSet();

    String selectedType = 'rc_book';
    if (!existingTypes.contains('rc_book')) {
      selectedType = 'rc_book';
    } else if (!existingTypes.contains('insurance')) {
      selectedType = 'insurance';
    } else if (!existingTypes.contains('aadhaar')) {
      selectedType = 'aadhaar';
    } else if (!existingTypes.contains('driving_license')) {
      selectedType = 'driving_license';
    } else {
      selectedType = 'other';
    }

    String initialTitle = 'RC Book';
    if (selectedType == 'insurance') {
      initialTitle = 'Insurance Card';
    } else if (selectedType == 'aadhaar') {
      initialTitle = 'Aadhaar Card';
    } else if (selectedType == 'driving_license') {
      initialTitle = 'Driving License';
    } else if (selectedType == 'other') {
      initialTitle = '';
    }

    final nameController = TextEditingController(text: initialTitle);
    final numberController = TextEditingController();
    final issuerController = TextEditingController();
    DateTime? expiryDate;
    File? selectedFile;
    String? selectedFileName;
    int? selectedFileSize;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setSheetState) {
            final cs = Theme.of(dialogCtx).colorScheme;

            void onChipTap(String type, String label) {
              if (existingTypes.contains(type) && type != 'other') {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$label is already added'),
                    backgroundColor: AppColors.sosRed,
                    duration: const Duration(seconds: 2),
                  ),
                );
                return;
              }
              setSheetState(() {
                selectedType = type;
                if (type == 'insurance') {
                  nameController.text = 'Insurance Card';
                } else if (type == 'aadhaar') {
                  nameController.text = 'Aadhaar Card';
                } else if (type == 'driving_license') {
                  nameController.text = 'Driving License';
                } else if (type == 'rc_book') {
                  nameController.text = 'RC Book';
                } else {
                  nameController.text = '';
                }
              });
            }

            Widget buildTypeChip(
              String type,
              String label,
              IconData icon,
              String currentSelected,
              bool isAlreadyAdded,
            ) {
              final isSelected = type == currentSelected;
              final Color textColor = isAlreadyAdded
                  ? Colors.grey.shade500
                  : (isSelected ? Colors.white : AppColors.primary);
              final Color bgColor = isAlreadyAdded
                  ? Colors.grey.withAlpha(25)
                  : (isSelected ? AppColors.primary : AppColors.primary.withAlpha(15));
              final Color borderColor = isAlreadyAdded
                  ? Colors.grey.withAlpha(60)
                  : (isSelected ? AppColors.primary : AppColors.primary.withAlpha(50));

              return InkWell(
                onTap: () => onChipTap(type, label),
                borderRadius: BorderRadius.circular(20.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: borderColor, width: 1.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAlreadyAdded ? Icons.check_circle_outline_rounded : icon,
                        size: 14.0,
                        color: textColor,
                      ),
                      const SizedBox(width: 5.0),
                      Text(
                        isAlreadyAdded ? '$label (Added)' : label,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            Future<void> pickFile() async {
              try {
                final result = await FilePicker.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['pdf', 'jpg', 'jpeg'],
                );
                if (result != null && result.files.isNotEmpty) {
                  final picked = result.files.first;
                  if (picked.size > VehicleDocumentConfig.maxDocumentSizeBytes) {
                    if (dialogCtx.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('File exceeds ${VehicleDocumentConfig.formattedMaxSize} limit'),
                          backgroundColor: AppColors.sosRed,
                        ),
                      );
                    }
                    return;
                  }
                  if (picked.path != null) {
                    setSheetState(() {
                      selectedFile = File(picked.path!);
                      selectedFileName = picked.name;
                      selectedFileSize = picked.size;
                    });
                  }
                }
              } catch (e) {
                debugPrint('Error picking file: $e');
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20.0,
                right: 20.0,
                top: 20.0,
                bottom: MediaQuery.of(dialogCtx).viewInsets.bottom + 24.0,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40.0,
                        height: 4.0,
                        decoration: BoxDecoration(
                          color: cs.outline.withAlpha(80),
                          borderRadius: BorderRadius.circular(2.0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Add New Document',
                          style: TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(dialogCtx),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),

                    // Document Type Selector Chips
                    Text(
                      'Document Type',
                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.onSurface),
                    ),
                    const SizedBox(height: 8.0),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        buildTypeChip('insurance', 'Insurance Card', Icons.shield_outlined, selectedType, existingTypes.contains('insurance')),
                        buildTypeChip('aadhaar', 'Aadhaar Card', Icons.badge_outlined, selectedType, existingTypes.contains('aadhaar')),
                        buildTypeChip('driving_license', 'Driving License', Icons.card_membership_outlined, selectedType, existingTypes.contains('driving_license')),
                        buildTypeChip('rc_book', 'RC Book', Icons.menu_book_outlined, selectedType, existingTypes.contains('rc_book')),
                        buildTypeChip('other', 'Other Document', Icons.description_outlined, selectedType, false),
                      ],
                    ),
                    const SizedBox(height: 14.0),

                    // Document Name Field
                    Text(
                      'Document Name',
                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.onSurface),
                    ),
                    const SizedBox(height: 6.0),
                    TextField(
                      controller: nameController,
                      style: TextStyle(fontSize: 13.0, color: cs.onSurface),
                      decoration: InputDecoration(
                        hintText: 'e.g. Aadhaar Card, Driving License, etc.',
                        hintStyle: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                        isDense: true,
                        filled: true,
                        fillColor: cs.surfaceContainerHighest,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12.0),

                    // Document Number Field
                    Text(
                      'Document Number',
                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.onSurface),
                    ),
                    const SizedBox(height: 6.0),
                    TextField(
                      controller: numberController,
                      style: TextStyle(fontSize: 13.0, color: cs.onSurface),
                      decoration: InputDecoration(
                        hintText: 'e.g. 8392-1049-9838',
                        hintStyle: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                        isDense: true,
                        filled: true,
                        fillColor: cs.surfaceContainerHighest,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12.0),

                    // Issuing Authority Field
                    Text(
                      'Issuing Authority',
                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.onSurface),
                    ),
                    const SizedBox(height: 6.0),
                    TextField(
                      controller: issuerController,
                      style: TextStyle(fontSize: 13.0, color: cs.onSurface),
                      decoration: InputDecoration(
                        hintText: 'e.g. Unique Identification Authority Of India(UIDAI)',
                        hintStyle: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                        isDense: true,
                        filled: true,
                        fillColor: cs.surfaceContainerHighest,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12.0),

                    // Expiry Date Field
                    Text(
                      'Expiry Date',
                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.onSurface),
                    ),
                    const SizedBox(height: 6.0),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: dialogCtx,
                          initialDate: expiryDate ?? DateTime.now().add(const Duration(days: 365)),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2050),
                        );
                        if (picked != null) {
                          setSheetState(() => expiryDate = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(10.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10.0),
                          border: Border.all(color: cs.outline.withAlpha(40)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, size: 16.0, color: cs.primary),
                            const SizedBox(width: 8.0),
                            Expanded(
                              child: Text(
                                expiryDate != null ? VehicleDocumentModel.formatDate(expiryDate!) : 'Select Expiry Date',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: expiryDate != null ? cs.onSurface : cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (expiryDate != null)
                              InkWell(
                                onTap: () => setSheetState(() => expiryDate = null),
                                child: Icon(Icons.close_rounded, size: 16.0, color: cs.onSurfaceVariant),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14.0),

                    // Attach Document Field (PDF, JPG, JPEG <= 5MB)
                    Text(
                      'Attach Document (PDF, JPG, JPEG • Max 5 MB)',
                      style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.onSurface),
                    ),
                    const SizedBox(height: 6.0),
                    InkWell(
                      onTap: pickFile,
                      borderRadius: BorderRadius.circular(10.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                        decoration: BoxDecoration(
                          color: selectedFile != null ? Colors.green.withAlpha(20) : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10.0),
                          border: Border.all(
                            color: selectedFile != null ? Colors.green : cs.outline.withAlpha(50),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selectedFile != null ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                              size: 18.0,
                              color: selectedFile != null ? Colors.green : cs.primary,
                            ),
                            const SizedBox(width: 8.0),
                            Expanded(
                              child: Text(
                                selectedFile != null
                                    ? '$selectedFileName (${selectedFileSize != null ? (selectedFileSize! / (1024 * 1024)).toStringAsFixed(2) : "0"} MB)'
                                    : 'Attach Document',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  color: selectedFile != null ? Colors.green.shade800 : cs.onSurface,
                                  fontWeight: selectedFile != null ? FontWeight.w600 : FontWeight.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (selectedFile != null)
                              InkWell(
                                onTap: () => setSheetState(() {
                                  selectedFile = null;
                                  selectedFileName = null;
                                  selectedFileSize = null;
                                }),
                                child: const Icon(Icons.close, size: 16.0, color: Colors.grey),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // Add Document Button
                    SizedBox(
                      width: double.infinity,
                      height: 48.0,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                        ),
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final name = nameController.text.trim();
                                if (name.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter a document name'),
                                      backgroundColor: AppColors.sosRed,
                                    ),
                                  );
                                  return;
                                }

                                final isNameAlreadyAdded = docsList.any(
                                  (d) => d.displayName.trim().toLowerCase() == name.toLowerCase() && d.status == DocumentStatus.uploaded,
                                );
                                if (isNameAlreadyAdded) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('$name is already added'),
                                      backgroundColor: AppColors.sosRed,
                                    ),
                                  );
                                  return;
                                }

                                setSheetState(() => isSubmitting = true);

                                try {
                                  final numStr = numberController.text.trim();
                                  final issuerStr = issuerController.text.trim();
                                  final safeType = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '_');
                                  final docType = safeType.isEmpty ? 'other' : safeType;

                                  await ref.read(vehicleDocumentsProvider.notifier).uploadDocumentFile(
                                    vehicleId: widget.vehicleId,
                                    documentType: docType,
                                    file: selectedFile,
                                    title: name,
                                    documentNumber: numStr.isNotEmpty ? numStr : null,
                                    expiryDate: expiryDate,
                                    issuer: issuerStr.isNotEmpty ? issuerStr : null,
                                  );

                                  await ref.read(vehicleDocumentsProvider.notifier).loadDocuments(widget.vehicleId);

                                  if (dialogCtx.mounted) {
                                    Navigator.pop(dialogCtx);
                                  }

                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('$name added successfully!'),
                                        backgroundColor: Colors.green.shade700,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  setSheetState(() => isSubmitting = false);
                                  if (dialogCtx.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Failed to add document: $e'),
                                        backgroundColor: AppColors.sosRed,
                                      ),
                                    );
                                  }
                                }
                              },
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20.0,
                                height: 20.0,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0),
                              )
                            : const Text('Add Document', style: TextStyle(fontSize: 15.0, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);

    // Get vehicle info
    final vehiclesList = ref.watch(userVehiclesListProvider);
    final vehicle = vehiclesList.firstWhere(
      (v) => v.id == widget.vehicleId,
      orElse: () => ProfileVehicleState(
        id: widget.vehicleId,
        name: 'Selected Vehicle',
        regNumber: '',
        specs: '',
      ),
    );

    // Get documents for this vehicle
    final allDocsMap = ref.watch(vehicleDocumentsProvider);
    final documents = ref.read(vehicleDocumentsProvider.notifier).getDocumentsForVehicle(widget.vehicleId);
    final docsToDisplay = allDocsMap[widget.vehicleId] ?? documents;

    final filteredDocs = docsToDisplay.where((doc) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return doc.displayName.toLowerCase().contains(q) ||
          doc.issuerText.toLowerCase().contains(q) ||
          (doc.fileName != null && doc.fileName!.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: _isSearching
            ? TextField(
                autofocus: true,
                style: TextStyle(color: cs.onSurface),
                decoration: InputDecoration(
                  hintText: 'Search document...',
                  hintStyle: TextStyle(color: cs.onSurfaceVariant),
                  border: InputBorder.none,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : Text(
                'Documents',
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search, color: cs.onSurface),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8.0),

            // Selected Vehicle Header Banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: AppColors.primary.withAlpha(50)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.directions_car_rounded, color: AppColors.primary, size: 20.0),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: Text(
                        vehicle.regNumber.isNotEmpty
                            ? '${vehicle.name} (${vehicle.regNumber})'
                            : vehicle.name,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12.0),

            // Section Title & Add New Doc Button Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Vehicle Documents',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _showAddNewDocumentBottomSheet,
                    icon: const Icon(Icons.add_rounded, size: 16.0),
                    label: const Text('Add New Doc', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10.0),

            // Document List
            Expanded(
              child: filteredDocs.isEmpty
                  ? Center(
                      child: Text(
                        'No documents match your search',
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: filteredDocs.length,
                      itemBuilder: (context, index) {
                        final doc = filteredDocs[index];
                        return VehicleDocumentCardWidget(
                          document: doc,
                          onTapPreview: () => _handlePreviewDocument(doc),
                          onTapUpload: () => _handleUploadDocument(doc),
                          onTapDownload: () => _handleDownloadDocument(doc),
                          onTapDelete: () => _handleDeleteDocument(doc),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          Navigator.pop(context);
        },
        onTapSos: () {},
      ),
    );
  }
}

/// Interactive File Picker and Document Upload Modal
class _DocumentUploadModal extends ConsumerStatefulWidget {
  final String vehicleId;
  final VehicleDocumentModel document;
  final VoidCallback onUploaded;

  const _DocumentUploadModal({
    required this.vehicleId,
    required this.document,
    required this.onUploaded,
  });

  @override
  ConsumerState<_DocumentUploadModal> createState() => _DocumentUploadModalState();
}

class _DocumentUploadModalState extends ConsumerState<_DocumentUploadModal> {
  late TextEditingController _numberController;
  DateTime? _expiryDate;
  File? _selectedFile;
  String? _selectedFileName;
  int? _selectedFileSize;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(
      text: widget.document.documentNumber ?? widget.document.policyNumber ?? '',
    );
    _expiryDate = widget.document.expiryDate;
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg'],
      );
      if (result != null && result.files.isNotEmpty) {
        final picked = result.files.first;
        if (picked.size > VehicleDocumentConfig.maxDocumentSizeBytes) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('File exceeds ${VehicleDocumentConfig.formattedMaxSize} limit'),
                backgroundColor: AppColors.sosRed,
              ),
            );
          }
          return;
        }
        if (picked.path != null) {
          setState(() {
            _selectedFile = File(picked.path!);
            _selectedFileName = picked.name;
            _selectedFileSize = picked.size;
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
    }
  }

  Future<void> _handleUpload() async {
    if (_selectedFile == null && widget.document.status != DocumentStatus.uploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please attach a document file (PDF, JPG, or JPEG)'),
          backgroundColor: AppColors.sosRed,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final numStr = _numberController.text.trim();
      await ref.read(vehicleDocumentsProvider.notifier).uploadDocumentFile(
        vehicleId: widget.vehicleId,
        documentType: widget.document.documentType,
        file: _selectedFile,
        title: widget.document.displayName,
        documentNumber: numStr.isNotEmpty ? numStr : widget.document.documentNumber,
        expiryDate: _expiryDate,
        issuer: widget.document.issuerText.isNotEmpty ? widget.document.issuerText : null,
      );

      widget.onUploaded();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.document.displayName} uploaded successfully!'),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload document: $e'),
            backgroundColor: AppColors.sosRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20.0,
        right: 20.0,
        top: 20.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.0,
                height: 4.0,
                decoration: BoxDecoration(
                  color: cs.outline.withAlpha(80),
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Upload ${widget.document.displayName}',
                    style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: cs.onSurface),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            Text(
              'Requirements: PDF, JPG, or JPEG format, max size 5 MB',
              style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16.0),

            // Document / Policy Number Field
            Text(
              widget.document.documentType == 'insurance' ? 'Policy Number' : 'Document Number',
              style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.onSurface),
            ),
            const SizedBox(height: 6.0),
            TextField(
              controller: _numberController,
              style: TextStyle(fontSize: 13.0, color: cs.onSurface),
              decoration: InputDecoration(
                hintText: 'Enter document number',
                hintStyle: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                isDense: true,
                filled: true,
                fillColor: cs.surfaceContainerHighest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12.0),

            // Expiry Date Picker Field
            Text(
              'Expiry Date',
              style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.onSurface),
            ),
            const SizedBox(height: 6.0),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2050),
                );
                if (picked != null) {
                  setState(() => _expiryDate = picked);
                }
              },
              borderRadius: BorderRadius.circular(10.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: cs.outline.withAlpha(40)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 16.0, color: cs.primary),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        _expiryDate != null ? VehicleDocumentModel.formatDate(_expiryDate!) : 'Select Expiry Date',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: _expiryDate != null ? cs.onSurface : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (_expiryDate != null)
                      InkWell(
                        onTap: () => setState(() => _expiryDate = null),
                        child: Icon(Icons.close_rounded, size: 16.0, color: cs.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14.0),

            // Attach Document Field
            Text(
              'Attach Document (PDF, JPG, JPEG)',
              style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: cs.onSurface),
            ),
            const SizedBox(height: 6.0),
            InkWell(
              onTap: _pickDocument,
              borderRadius: BorderRadius.circular(10.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                decoration: BoxDecoration(
                  color: _selectedFile != null ? Colors.green.withAlpha(20) : cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(
                    color: _selectedFile != null ? Colors.green : cs.outline.withAlpha(50),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _selectedFile != null ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                      size: 18.0,
                      color: _selectedFile != null ? Colors.green : cs.primary,
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        _selectedFile != null
                            ? '$_selectedFileName (${_selectedFileSize != null ? (_selectedFileSize! / (1024 * 1024)).toStringAsFixed(2) : "0"} MB)'
                            : (widget.document.fileName != null
                                ? 'Current: ${widget.document.fileName}'
                                : 'Attach Document (Max 5 MB)'),
                        style: TextStyle(
                          fontSize: 12.0,
                          color: _selectedFile != null ? Colors.green.shade800 : cs.onSurface,
                          fontWeight: _selectedFile != null ? FontWeight.w600 : FontWeight.normal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_selectedFile != null)
                      InkWell(
                        onTap: () => setState(() {
                          _selectedFile = null;
                          _selectedFileName = null;
                          _selectedFileSize = null;
                        }),
                        child: const Icon(Icons.close, size: 16.0, color: Colors.grey),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20.0),

            // Upload Button
            SizedBox(
              width: double.infinity,
              height: 48.0,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                ),
                onPressed: _isUploading ? null : _handleUpload,
                child: _isUploading
                    ? const SizedBox(
                        width: 20.0,
                        height: 20.0,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0),
                      )
                    : const Text('Upload Document', style: TextStyle(fontSize: 15.0, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
