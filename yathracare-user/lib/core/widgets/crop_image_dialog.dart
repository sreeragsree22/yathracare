import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class CropImageDialog extends StatefulWidget {
  final File imageFile;

  const CropImageDialog({super.key, required this.imageFile});

  static Future<File?> show(BuildContext context, File imageFile) {
    return showDialog<File>(
      context: context,
      barrierDismissible: false,
      builder: (context) => CropImageDialog(imageFile: imageFile),
    );
  }

  @override
  State<CropImageDialog> createState() => _CropImageDialogState();
}

class _CropImageDialogState extends State<CropImageDialog> {
  final GlobalKey _cropKey = GlobalKey();
  int _turns = 0;
  bool _isCropping = false;

  void _rotateLeft() {
    setState(() => _turns = (_turns - 1) % 4);
  }

  void _rotateRight() {
    setState(() => _turns = (_turns + 1) % 4);
  }

  Future<void> _cropAndSave() async {
    setState(() => _isCropping = true);
    try {
      final boundary = _cropKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        if (mounted) Navigator.pop(context, null);
        return;
      }

      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        if (mounted) Navigator.pop(context, null);
        return;
      }

      final buffer = byteData.buffer.asUint8List();
      final tempDir = Directory.systemTemp;
      final croppedFile = File('${tempDir.path}/cropped_vehicle_${DateTime.now().millisecondsSinceEpoch}.png');
      await croppedFile.writeAsBytes(buffer);

      if (mounted) {
        Navigator.pop(context, croppedFile);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCropping = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to crop image: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Dialog(
      insetPadding: const EdgeInsets.all(16.0),
      backgroundColor: cs.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Crop & Adjust Image',
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: cs.onSurface),
                  onPressed: () => Navigator.pop(context, null),
                ),
              ],
            ),
            const SizedBox(height: 12.0),

            // Cropper Viewport with RepaintBoundary
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Container(
                width: double.infinity,
                height: 240.0,
                color: Colors.black,
                alignment: Alignment.center,
                child: RepaintBoundary(
                  key: _cropKey,
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Container(
                      color: Colors.black,
                      child: RotatedBox(
                        quarterTurns: _turns,
                        child: InteractiveViewer(
                          clipBehavior: Clip.none,
                          boundaryMargin: const EdgeInsets.all(160.0),
                          minScale: 0.2,
                          maxScale: 4.0,
                          child: Image.file(
                            widget.imageFile,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12.0),

            // Rotation Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.rotate_left_rounded),
                  color: cs.primary,
                  onPressed: _rotateLeft,
                  tooltip: 'Rotate Left',
                ),
                const SizedBox(width: 16.0),
                Text(
                  'Pinch to Zoom & Pan',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16.0),
                IconButton(
                  icon: const Icon(Icons.rotate_right_rounded),
                  color: cs.primary,
                  onPressed: _rotateRight,
                  tooltip: 'Rotate Right',
                ),
              ],
            ),
            const SizedBox(height: 16.0),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, null),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isCropping ? null : _cropAndSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                    ),
                    child: _isCropping
                        ? const SizedBox(
                            width: 18.0,
                            height: 18.0,
                            child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white),
                          )
                        : const Text('Crop & Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
