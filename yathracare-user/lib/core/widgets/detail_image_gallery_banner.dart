import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/full_screen_image_gallery_viewer.dart';
import 'package:yathra_care/features/workshops/presentation/screens/workshop_photos_gallery_screen.dart';

class DetailImageGalleryBanner extends ConsumerStatefulWidget {
  final List<String> images;
  final double height;
  final String? title;
  final String? branchId;
  final String? categorySlug;

  const DetailImageGalleryBanner({
    super.key,
    required this.images,
    this.height = 200.0,
    this.title,
    this.branchId,
    this.categorySlug,
  });

  @override
  ConsumerState<DetailImageGalleryBanner> createState() =>
      _DetailImageGalleryBannerState();
}

class _DetailImageGalleryBannerState
    extends ConsumerState<DetailImageGalleryBanner> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openFullScreenViewer(List<String> displayImages, int initialIndex) {
    if (displayImages.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenImageGalleryViewer(
          images: displayImages,
          initialIndex: initialIndex,
          title: widget.title ?? 'Photo Gallery',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final displayImages = widget.images
        .map((s) => s.trim())
        .where((s) =>
            s.isNotEmpty &&
            s.toLowerCase() != 'null' &&
            s.toLowerCase() != 'undefined')
        .toList();

    if (displayImages.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: Container(
            width: double.infinity,
            color: cs.surfaceContainerHighest,
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.photo_library_outlined,
                  size: 40.0,
                  color: cs.onSurfaceVariant.withAlpha(140),
                ),
                const SizedBox(height: 6.0),
                Text(
                  'No photos available',
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w500,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final safeIndex =
        (_currentIndex < displayImages.length) ? _currentIndex : 0;

    return Stack(
      children: [
        InkWell(
          onTap: () => _openFullScreenViewer(displayImages, safeIndex),
          borderRadius: BorderRadius.circular(16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.0),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Container(
                width: double.infinity,
                color: cs.surfaceContainerHighest,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: displayImages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return AppAssetImage(
                      path: displayImages[index],
                      width: double.infinity,
                      fit: BoxFit.cover,
                    );
                  },
                ),
              ),
            ),
          ),
        ),

        // Top Right Fullscreen Icon Indicator
        Positioned(
          top: 12.0,
          right: 12.0,
          child: InkWell(
            onTap: () => _openFullScreenViewer(displayImages, safeIndex),
            borderRadius: BorderRadius.circular(20.0),
            child: Container(
              padding: const EdgeInsets.all(6.0),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(160),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.fullscreen_rounded,
                color: Colors.white,
                size: 20.0,
              ),
            ),
          ),
        ),

        // Left Count Badge (e.g. 1/6)
        Positioned(
          left: 12.0,
          bottom: 12.0,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(160),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Text(
              '${safeIndex + 1}/${displayImages.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),

        // Right "View All" Button
        if (displayImages.length > 1)
          Positioned(
            right: 12.0,
            bottom: 12.0,
            child: InkWell(
              onTap: () => _openGalleryViewer(displayImages, safeIndex),
              borderRadius: BorderRadius.circular(12.0),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(160),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.photo_library_outlined,
                        size: 13.0, color: Colors.white),
                    SizedBox(width: 4.0),
                    Text(
                      'View All',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
