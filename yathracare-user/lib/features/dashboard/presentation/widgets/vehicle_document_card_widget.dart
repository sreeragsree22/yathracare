import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/dashboard/data/models/vehicle_document_model.dart';

class VehicleDocumentCardWidget extends StatelessWidget {
  final VehicleDocumentModel document;
  final VoidCallback onTapPreview;
  final VoidCallback onTapUpload;
  final VoidCallback onTapDownload;
  final VoidCallback onTapDelete;

  const VehicleDocumentCardWidget({
    super.key,
    required this.document,
    required this.onTapPreview,
    required this.onTapUpload,
    required this.onTapDownload,
    required this.onTapDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isUploaded = document.isUploaded;

    // Document image & exact dimension configuration for both left section and bottom-right section
    final isInsurance = document.documentType == 'insurance' || document.documentType == 'insurance_card';
    final isAadhaar = document.documentType == 'aadhaar' || document.documentType == 'pollution' || document.documentType == 'puc';
    final isDrivingLicense = document.documentType == 'driving_license';
    final isRcBook = document.documentType == 'rc_book';
    final isInsuranceOrCustom = isInsurance || (!isAadhaar && !isDrivingLicense && !isRcBook);

    String bgImagePath = AppImages.aadhaarRm;
    double docWidth = 54.0;
    double docHeight = 48.0;
    double bgRight = 8.0;

    if (isAadhaar) {
      bgImagePath = AppImages.aadhaarRm;
      docWidth = 70.0;
      docHeight = 49.0;
      bgRight = 0.0;
    } else if (isDrivingLicense) {
      bgImagePath = AppImages.drivingLicenseRm;
      docWidth = 52.0;
      docHeight = 58.0;
      bgRight = 8.0;
    } else if (isRcBook) {
      bgImagePath = AppImages.rcBookRm;
      docWidth = 53.0;
      docHeight = 38.0;
      bgRight = 8.0;
    } else {
      docWidth = 54.0;
      docHeight = 48.0;
      bgRight = 8.0;
    }

    final displayNumber = document.displayMaskedNumber;

    Widget buildLogoWidget() {
      if (isInsuranceOrCustom) {
        return Container(
          width: docWidth,
          height: docHeight,
          decoration: BoxDecoration(
            color: const Color(0xFF0552EB).withAlpha(20),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: const Color(0xFF0552EB).withAlpha(60)),
          ),
          child: const Center(
            child: Icon(
              Icons.shield_outlined,
              color: Color(0xFF0552EB),
              size: 28.0,
            ),
          ),
        );
      }
      return Container(
        width: docWidth,
        height: docHeight,
        padding: const EdgeInsets.all(2.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: cs.outline.withAlpha(40)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6.0),
          child: AppAssetImage(
            path: bgImagePath,
            width: docWidth - 4.0,
            height: docHeight - 4.0,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cs.outline.withAlpha(50)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8.0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.0),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.0),
          onTap: isUploaded ? onTapPreview : onTapUpload,
          child: Stack(
            children: [
              // Background Document Asset Image on Bottom Right Section (Opacity: 16%)
              Positioned(
                right: bgRight,
                bottom: 4.0,
                child: Opacity(
                  opacity: 0.16,
                  child: isInsuranceOrCustom
                      ? const Icon(
                          Icons.shield_rounded,
                          size: 50.0,
                          color: Color(0xFF0552EB),
                        )
                      : AppAssetImage(
                          path: bgImagePath,
                          width: docWidth,
                          height: docHeight,
                          fit: BoxFit.contain,
                        ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Row: Logo, Title, Status Badge & Three-dot Menu Popup
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        buildLogoWidget(),
                        const SizedBox(width: 8.0),

                        // Document Name
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              document.displayName,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6.0),

                        // Status Badge
                        Container(
                          width: isUploaded ? 72.0 : 86.0,
                          height: 22.0,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isUploaded ? const Color(0xFFE2F9E5) : const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Text(
                            isUploaded ? 'Uploaded' : 'Not Uploaded',
                            style: TextStyle(
                              fontSize: 10.0,
                              fontWeight: FontWeight.bold,
                              color: isUploaded ? const Color(0xFF06800B) : const Color(0xFFE72A36),
                            ),
                          ),
                        ),

                        // Three-dot Menu Popup
                        PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert_rounded, size: 20.0, color: cs.onSurfaceVariant),
                          onSelected: (val) {
                            if (val == 'preview') {
                              onTapPreview();
                            } else if (val == 'download') {
                              onTapDownload();
                            } else if (val == 'upload') {
                              onTapUpload();
                            } else if (val == 'delete') {
                              onTapDelete();
                            }
                          },
                          itemBuilder: (context) {
                            if (isUploaded) {
                              return const [
                                PopupMenuItem(
                                  value: 'preview',
                                  child: Row(
                                    children: [
                                      Icon(Icons.visibility_rounded, size: 18.0),
                                      SizedBox(width: 8.0),
                                      Text('View / Preview'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'download',
                                  child: Row(
                                    children: [
                                      Icon(Icons.download_rounded, size: 18.0),
                                      SizedBox(width: 8.0),
                                      Text('Download File'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'upload',
                                  child: Row(
                                    children: [
                                      Icon(Icons.upload_file_rounded, size: 18.0),
                                      SizedBox(width: 8.0),
                                      Text('Re-upload Document'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded, size: 18.0, color: Colors.red),
                                      SizedBox(width: 8.0),
                                      Text('Remove Document', style: TextStyle(color: Colors.red)),
                                    ],
                                  ),
                                ),
                              ];
                            } else {
                              return const [
                                PopupMenuItem(
                                  value: 'upload',
                                  child: Row(
                                    children: [
                                      Icon(Icons.upload_file_rounded, size: 18.0),
                                      SizedBox(width: 8.0),
                                      Text('Upload Document'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded, size: 18.0, color: Colors.red),
                                      SizedBox(width: 8.0),
                                      Text('Remove Document', style: TextStyle(color: Colors.red)),
                                    ],
                                  ),
                                ),
                              ];
                            }
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 10.0),

                    // Card Number (Masking Number)
                    Text(
                      displayNumber,
                      style: TextStyle(
                        fontSize: 13.0,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),

                    const SizedBox(height: 6.0),

                    // Issuer Subtitle text
                    Text(
                      document.issuerText,
                      style: TextStyle(
                        fontSize: 11.0,
                        color: cs.onSurfaceVariant.withAlpha(178),
                      ),
                    ),

                    // Dates (Starting & Ending / Expiry)
                    if (document.formattedDateRange != null) ...[
                      const SizedBox(height: 8.0),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(6.0),
                          border: Border.all(color: cs.outline.withAlpha(60)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_month_outlined, size: 13.0, color: cs.primary),
                            const SizedBox(width: 6.0),
                            Text(
                              document.formattedDateRange!,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
