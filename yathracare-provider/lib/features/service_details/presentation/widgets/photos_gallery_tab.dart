import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/network/dio_client.dart';

class PhotosGalleryTab extends StatelessWidget {
  const PhotosGalleryTab({
    super.key,
    required this.photos,
  });

  final List<String> photos;

  @override
  Widget build(BuildContext context) {
    final validPhotos = photos.where((p) {
      final t = p.trim();
      return t.isNotEmpty &&
          !t.toLowerCase().startsWith('photo ') &&
          t.toLowerCase() != 'photo';
    }).toList();

    if (validPhotos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0, horizontal: 16.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_library_outlined, size: 40, color: AppColors.textHint),
              SizedBox(height: 8),
              Text(
                'No photos available for this branch',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: validPhotos.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10.0,
          mainAxisSpacing: 10.0,
          childAspectRatio: 1.15,
        ),
        itemBuilder: (context, index) {
          final photoPath = validPhotos[index];
          return GestureDetector(
            onTap: () => _showPhotoPreview(context, photoPath),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.0),
              child: Container(
                color: const Color(0xFFE2E8F0),
                child: GalleryPhotoItem(photoPath: photoPath),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showPhotoPreview(BuildContext context, String photoPath) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              maxScale: 3.5,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 1.2,
                  child: GalleryPhotoItem(photoPath: photoPath),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.of(dialogCtx).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GalleryPhotoItem extends StatefulWidget {
  final String photoPath;

  const GalleryPhotoItem({
    super.key,
    required this.photoPath,
  });

  @override
  State<GalleryPhotoItem> createState() => _GalleryPhotoItemState();
}

class _GalleryPhotoItemState extends State<GalleryPhotoItem> {
  static final Map<String, Uint8List> _bytesCache = {};

  int _attemptIndex = 0;
  late List<String> _candidates;
  Uint8List? _loadedBytes;
  bool _isLoading = false;
  String? _activeFetchCandidate;

  @override
  void initState() {
    super.initState();
    _candidates = _buildCandidates(widget.photoPath);
    _initCurrentCandidate();
  }

  @override
  void didUpdateWidget(covariant GalleryPhotoItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoPath != widget.photoPath) {
      _attemptIndex = 0;
      _loadedBytes = null;
      _isLoading = false;
      _activeFetchCandidate = null;
      _candidates = _buildCandidates(widget.photoPath);
      _initCurrentCandidate();
    }
  }

  void _initCurrentCandidate() {
    if (_candidates.isEmpty || _attemptIndex >= _candidates.length) return;
    final current = _candidates[_attemptIndex];

    // Check if in-memory cache has this URL
    if (_bytesCache.containsKey(current)) {
      _loadedBytes = _bytesCache[current];
      return;
    }

    // If it's a network URL, trigger asynchronous fetch via Dio
    if (current.startsWith('http://') || current.startsWith('https://')) {
      _fetchNetworkImage(current);
    }
  }

  Future<void> _fetchNetworkImage(String url) async {
    if (_activeFetchCandidate == url) return;
    _activeFetchCandidate = url;
    _isLoading = true;

    try {
      final response = await DioClient.instance.dio.get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          sendTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 15),
          validateStatus: (status) => status != null && status < 400,
        ),
      );

      if (response.statusCode == 200 &&
          response.data != null &&
          response.data!.isNotEmpty) {
        final bytes = Uint8List.fromList(response.data!);
        _bytesCache[url] = bytes;
        if (mounted && _activeFetchCandidate == url) {
          setState(() {
            _loadedBytes = bytes;
            _isLoading = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('⚠️ [GalleryPhotoItem] Dio fetch failed on candidate $url: $e');
    }

    // If Dio fetch fails, advance to next candidate
    if (mounted && _activeFetchCandidate == url) {
      _isLoading = false;
      _nextAttempt();
    }
  }

  static List<String> _buildCandidates(String raw) {
    final list = <String>[];
    final trimmed = raw.trim();
    if (trimmed.isEmpty ||
        trimmed.toLowerCase().startsWith('photo ') ||
        trimmed.toLowerCase() == 'photo') {
      return list;
    }

    void addUnique(String s) {
      final t = s.trim();
      if (t.isNotEmpty && !list.contains(t)) {
        list.add(t);
      }
    }

    // 1. If asset path, prioritize directly
    if (trimmed.startsWith('assets/')) {
      addUnique(trimmed);
      return list;
    }

    // 2. If local device file, check if it exists
    final isLocal = trimmed.startsWith('/data/') ||
        trimmed.startsWith('/storage/emulated/') ||
        trimmed.startsWith('file://') ||
        trimmed.startsWith('content://') ||
        RegExp(r'^[a-zA-Z]:[/\\]').hasMatch(trimmed);
    if (isLocal) {
      try {
        final f = File(trimmed.replaceFirst('file://', ''));
        if (f.existsSync() && f.lengthSync() > 0) {
          addUnique(f.path);
          return list;
        }
      } catch (_) {}
    }

    // Extract relative storage path
    String relPath = trimmed;
    if (relPath.startsWith('http://') || relPath.startsWith('https://')) {
      final uri = Uri.tryParse(relPath);
      if (uri != null) {
        final path = uri.path;
        if (path.contains('/storage/app/public/')) {
          relPath = path.substring(path.indexOf('/storage/app/public/') + 20);
        } else if (path.contains('/storage/')) {
          relPath = path.substring(path.indexOf('/storage/') + 9);
        } else if (path.contains('/public/')) {
          relPath = path.substring(path.indexOf('/public/') + 8);
        }
      }
    }
    while (relPath.startsWith('/')) {
      relPath = relPath.substring(1);
    }
    if (relPath.startsWith('public/storage/')) relPath = relPath.substring(15);
    if (relPath.startsWith('storage/app/public/')) relPath = relPath.substring(19);
    if (relPath.startsWith('app/public/')) relPath = relPath.substring(11);
    if (relPath.startsWith('public/')) relPath = relPath.substring(7);
    if (relPath.startsWith('storage/')) relPath = relPath.substring(8);

    // 3. Verified Hostinger LiteSpeed physical storage path (/storage/app/public/)
    if (relPath.isNotEmpty &&
        !relPath.startsWith('http') &&
        !relPath.contains(':/') &&
        !relPath.startsWith('assets/')) {
      addUnique('https://relaxplzz.com/yatracare/storage/app/public/$relPath');
    }

    // 4. Resolved storage URL via ApiEndpoints
    final resolved = ApiEndpoints.storageUrl(trimmed);
    if (resolved.isNotEmpty &&
        (resolved.startsWith('http://') || resolved.startsWith('https://'))) {
      addUnique(resolved);
      if (resolved.startsWith('http://')) {
        addUnique(resolved.replaceFirst('http://', 'https://'));
      }
    }

    // 5. Raw string if it's already an HTTP URL
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      addUnique(trimmed);
    }

    // 6. Secondary fallback variants if needed
    if (relPath.isNotEmpty &&
        !relPath.startsWith('http') &&
        !relPath.contains(':/') &&
        !relPath.startsWith('assets/')) {
      addUnique('https://relaxplzz.com/yatracare/storage/$relPath');
      addUnique('https://relaxplzz.com/yatracare/public/storage/$relPath');
      addUnique('https://relaxplzz.com/storage/app/public/$relPath');
      addUnique('https://relaxplzz.com/storage/$relPath');
      addUnique('https://relaxplzz.com/public/storage/$relPath');
    }

    return list;
  }

  void _nextAttempt() {
    if (_attemptIndex + 1 < _candidates.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _attemptIndex++;
            _loadedBytes = null;
            _isLoading = false;
            _activeFetchCandidate = null;
          });
          _initCurrentCandidate();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_candidates.isEmpty || _attemptIndex >= _candidates.length) {
      return _buildFallback();
    }

    final current = _candidates[_attemptIndex];

    // 1. If bytes already loaded via DioClient, render with Image.memory
    if (_loadedBytes != null && _loadedBytes!.isNotEmpty) {
      return Image.memory(
        _loadedBytes!,
        fit: BoxFit.cover,
        errorBuilder: (_, error, __) {
          _nextAttempt();
          return _buildLoadingOrFallback();
        },
      );
    }

    // 2. Check if local file exists
    try {
      final file = File(current);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, error, __) {
            _nextAttempt();
            return _buildLoadingOrFallback();
          },
        );
      }
    } catch (_) {}

    // 3. Network URL handling: show loading while Dio fetches, or fallback to Image.network
    if (current.startsWith('http://') || current.startsWith('https://')) {
      if (_isLoading) {
        return _buildLoadingOrFallback();
      }

      // Secondary render path with Image.network
      return Image.network(
        current,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildLoadingOrFallback();
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint(
              '⚠️ [GalleryPhotoItem] Image.network also failed on: $current ($error)');
          _nextAttempt();
          return _buildLoadingOrFallback();
        },
      );
    }

    // 4. Check if asset image
    if (current.startsWith('assets/')) {
      return Image.asset(
        current,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          _nextAttempt();
          return _buildLoadingOrFallback();
        },
      );
    }

    return _buildFallback();
  }

  Widget _buildLoadingOrFallback() {
    if (_attemptIndex + 1 < _candidates.length || _isLoading) {
      return Container(
        color: const Color(0xFFE2E8F0),
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    return _buildFallback();
  }

  Widget _buildFallback() {
    return Container(
      color: AppColors.primaryLight,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.primary,
          size: 28,
        ),
      ),
    );
  }
}
