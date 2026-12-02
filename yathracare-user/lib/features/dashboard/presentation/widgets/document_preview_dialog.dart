import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/features/dashboard/data/models/vehicle_document_model.dart';

class DocumentPreviewDialog extends StatefulWidget {
  final VehicleDocumentModel document;
  final VoidCallback onDownload;

  const DocumentPreviewDialog({
    super.key,
    required this.document,
    required this.onDownload,
  });

  static Future<void> show(
    BuildContext context, {
    required VehicleDocumentModel document,
    required VoidCallback onDownload,
  }) {
    return showDialog(
      context: context,
      useSafeArea: true,
      barrierDismissible: true,
      builder: (_) => DocumentPreviewDialog(
        document: document,
        onDownload: onDownload,
      ),
    );
  }

  @override
  State<DocumentPreviewDialog> createState() => _DocumentPreviewDialogState();
}

class _DocumentPreviewDialogState extends State<DocumentPreviewDialog> {
  int _reloadKey = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final doc = widget.document;
    final effectiveUrl = doc.effectivePreviewUrl ?? doc.effectiveFileUrl;
    final hasLocal = doc.localFilePath != null && File(doc.localFilePath!).existsSync();

    return Dialog.fullscreen(
      backgroundColor: cs.surface,
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          backgroundColor: cs.surface,
          elevation: 0.5,
          leading: IconButton(
            icon: Icon(Icons.close_rounded, color: cs.onSurface),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Close',
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                doc.displayName,
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              Text(
                doc.displayMaskedNumber,
                style: TextStyle(
                  fontSize: 11.5,
                  color: cs.onSurfaceVariant,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share_outlined, size: 22.0),
              tooltip: 'Share Document',
              onPressed: () {
                if (hasLocal) {
                  Share.shareXFiles([XFile(doc.localFilePath!)], text: doc.displayName);
                } else if (effectiveUrl != null) {
                  Share.shareUri(Uri.parse(effectiveUrl));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No file or URL available to share')),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.download_rounded, size: 22.0),
              tooltip: 'Download File',
              onPressed: widget.onDownload,
            ),
          ],
        ),
        body: SafeArea(
          child: _buildBody(context, cs, doc, effectiveUrl, hasLocal),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ColorScheme cs,
    VehicleDocumentModel doc,
    String? effectiveUrl,
    bool hasLocal,
  ) {
    if (!doc.hasFile && !hasLocal) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.folder_off_outlined, size: 64.0, color: cs.onSurfaceVariant.withAlpha(120)),
              const SizedBox(height: 16.0),
              Text(
                'No File Attached',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: cs.onSurface),
              ),
              const SizedBox(height: 8.0),
              Text(
                'No preview or file URL was returned by the server for this document record.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    if (hasLocal) {
      final localFile = File(doc.localFilePath!);
      if (doc.isImage) {
        return InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Center(
            child: Image.file(
              localFile,
              fit: BoxFit.contain,
            ),
          ),
        );
      }
      return _buildPdfOrGenericCard(context, cs, doc, isDownloaded: true);
    }

    if (doc.isImage && effectiveUrl != null) {
      return InteractiveViewer(
        key: ValueKey(_reloadKey),
        minScale: 0.5,
        maxScale: 4.0,
        child: Center(
          child: Image.network(
            effectiveUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              final expected = loadingProgress.expectedTotalBytes;
              final loaded = loadingProgress.cumulativeBytesLoaded;
              final progress = expected != null && expected > 0 ? loaded / expected : null;
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 16.0),
                    Text(
                      'Loading preview...',
                      style: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                  child: Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: cs.outline.withAlpha(50)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.broken_image_rounded, size: 56.0, color: AppColors.sosRed),
                        const SizedBox(height: 14.0),
                        Text(
                          'Preview Unavailable (HTTP 404)',
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          'The document image URL returned by the server could not be loaded. The file is missing or inaccessible on the server storage.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14.0),
                        Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(color: cs.outline.withAlpha(40)),
                          ),
                          child: SelectableText(
                            effectiveUrl,
                            style: TextStyle(
                              fontSize: 11.0,
                              fontFamily: 'monospace',
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _reloadKey++;
                                });
                              },
                              icon: const Icon(Icons.refresh_rounded, size: 16.0),
                              label: const Text('Retry'),
                            ),
                            const SizedBox(width: 12.0),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: widget.onDownload,
                              icon: const Icon(Icons.download_rounded, size: 16.0),
                              label: const Text('Try Download'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return _buildPdfOrGenericCard(context, cs, doc, isDownloaded: false);
  }

  Widget _buildPdfOrGenericCard(
    BuildContext context,
    ColorScheme cs,
    VehicleDocumentModel doc, {
    required bool isDownloaded,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: cs.outline.withAlpha(50)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72.0,
                height: 72.0,
                decoration: BoxDecoration(
                  color: (doc.isPdf ? Colors.red : AppColors.primary).withAlpha(25),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  doc.isPdf ? Icons.picture_as_pdf_rounded : Icons.description_rounded,
                  size: 40.0,
                  color: doc.isPdf ? Colors.red : AppColors.primary,
                ),
              ),
              const SizedBox(height: 16.0),
              Text(
                doc.displayName,
                style: TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 6.0),
              Text(
                doc.fileName ?? (doc.isPdf ? 'document.pdf' : 'document'),
                style: TextStyle(
                  fontSize: 13.0,
                  color: cs.onSurfaceVariant,
                ),
              ),
              if (doc.formattedDateRange != null) ...[
                const SizedBox(height: 10.0),
                Text(
                  doc.formattedDateRange!,
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                  ),
                ),
              ],
              const SizedBox(height: 20.0),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  onPressed: widget.onDownload,
                  icon: Icon(
                    isDownloaded ? Icons.open_in_new_rounded : Icons.download_rounded,
                    size: 18.0,
                  ),
                  label: Text(
                    isDownloaded ? 'Open Downloaded File' : 'Download & Open Document',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
