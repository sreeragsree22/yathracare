import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/demo_videos/presentation/screens/vehicle_demo_videos_screen.dart';
import 'package:yathra_care/features/demo_videos/presentation/widgets/video_player_dialog.dart';
import 'package:yathra_care/features/demo_videos/providers/demo_videos_providers.dart';

class DemoVideosLandingScreen extends ConsumerStatefulWidget {
  const DemoVideosLandingScreen({super.key});

  @override
  ConsumerState<DemoVideosLandingScreen> createState() => _DemoVideosLandingScreenState();
}

class _DemoVideosLandingScreenState extends ConsumerState<DemoVideosLandingScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _vehicleTypes = const [
    {'name': 'Car', 'image': AppImages.car},
    {'name': 'Bike', 'image': AppImages.bike},
    {'name': 'Bus', 'image': AppImages.bus},
    {'name': 'Truck', 'image': AppImages.truck},
    {'name': 'Auto', 'image': AppImages.auto},
    {'name': 'JCB', 'image': AppImages.jcb},
    {'name': 'Tanker', 'image': AppImages.tanker},
    {'name': 'Ev', 'image': AppImages.ev},
    {'name': 'Bicycle', 'image': AppImages.bicycle},
    {'name': 'Road Roller', 'image': AppImages.roadRoller},
    {'name': 'Boat', 'image': AppImages.boat},
    {'name': 'Crane', 'image': AppImages.crane},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final demoVideosAsync = ref.watch(demoVideosAsyncProvider);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'Demo Videos',
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              'Learn basic vehicle fixes with AI-powered videos.',
              style: TextStyle(
                fontSize: 10.5,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12.0),

              // Search Bar
              Container(
                height: 48.0,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: cs.outline, width: 0.8),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12.0),
                    Icon(Icons.search_rounded, color: cs.onSurfaceVariant, size: 20.0),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                        onSubmitted: (val) {
                          if (val.trim().isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VehicleDemoVideosScreen(
                                  initialVehicleType: 'Car',
                                  searchQuery: val,
                                ),
                              ),
                            );
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Search for Vehicle Type or preferences.....',
                          hintStyle: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          filled: false,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        if (_searchController.text.trim().isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VehicleDemoVideosScreen(
                                initialVehicleType: 'Car',
                                searchQuery: _searchController.text,
                              ),
                            ),
                          );
                        }
                      },
                      child: Container(
                        width: 48.0,
                        height: 48.0,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0552EB),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(9.0),
                            bottomRight: Radius.circular(9.0),
                          ),
                        ),
                        child: const Icon(Icons.search_rounded, color: Colors.white, size: 22.0),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20.0),

              // Vehicle Type Header
              Text(
                'Vehicle Type',
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                'Select which type of vehicle you want',
                style: TextStyle(
                  fontSize: 11.0,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14.0),

              // 4 columns per row for Vehicle Types with compact & consistent spacing
              ...List.generate((_vehicleTypes.length / 4).ceil(), (rowIndex) {
                final startIndex = rowIndex * 4;
                final endIndex = (startIndex + 4) > _vehicleTypes.length ? _vehicleTypes.length : startIndex + 4;
                final rowItems = _vehicleTypes.sublist(startIndex, endIndex);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    children: List.generate(4, (colIndex) {
                      if (colIndex < rowItems.length) {
                        final vehicle = rowItems[colIndex];
                        return Expanded(
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VehicleDemoVideosScreen(
                                    initialVehicleType: vehicle['name']!,
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 52.0,
                                  height: 52.0,
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHighest,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: cs.outline, width: 0.8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: cs.onSurface.withAlpha(5),
                                        blurRadius: 4.0,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(7.0),
                                      child: AppAssetImage(
                                        path: vehicle['image']!,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5.0),
                                Text(
                                  vehicle['name']!,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      } else {
                        return const Expanded(child: SizedBox());
                      }
                    }),
                  ),
                );
              }),
              const SizedBox(height: 8.0),

              // Popular Videos Header
              Text(
                'Popular Videos',
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 12.0),

              // Dynamic List of Video Cards
              demoVideosAsync.when(
                loading: () => Container(
                  height: 180.0,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF0552EB),
                  ),
                ),
                error: (error, _) => Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: cs.outline.withAlpha(80)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.error_outline_rounded,
                              color: cs.error, size: 22.0),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: Text(
                              'Failed to load demo videos',
                              style: TextStyle(
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8.0),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () =>
                              ref.refresh(demoVideosAsyncProvider),
                          icon: const Icon(Icons.refresh_rounded, size: 16.0),
                          label: const Text('Retry'),
                        ),
                      ),
                    ],
                  ),
                ),
                data: (videos) {
                  if (videos.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30.0),
                        child: Text(
                          'No demo videos available.',
                          style: TextStyle(
                              color: cs.onSurfaceVariant, fontSize: 13.0),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: videos.map((video) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: InkWell(
                          onTap: () =>
                              AppVideoLauncher.playVideo(context, video),
                          borderRadius: BorderRadius.circular(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      video.title,
                                      style: TextStyle(
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.bold,
                                        color: cs.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (video.durationText.isNotEmpty) ...[
                                    const SizedBox(width: 8.0),
                                    Row(
                                      children: [
                                        Icon(Icons.access_time_rounded,
                                            size: 13.0,
                                            color: cs.onSurfaceVariant),
                                        const SizedBox(width: 3.0),
                                        Text(
                                          video.durationText,
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            color: cs.onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                              if (video.description.isNotEmpty) ...[
                                const SizedBox(height: 3.0),
                                Text(
                                  video.description,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 8.0),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12.0),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (video.thumbnailUrl.isNotEmpty)
                                      Image.network(
                                        video.thumbnailUrl,
                                        width: double.infinity,
                                        height: 160.0,
                                        fit: BoxFit.cover,
                                        loadingBuilder:
                                            (context, child, progress) {
                                          if (progress == null) return child;
                                          return Container(
                                            width: double.infinity,
                                            height: 160.0,
                                            color: cs.surfaceContainerHighest,
                                            child: const Center(
                                              child: SizedBox(
                                                width: 24.0,
                                                height: 24.0,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.0,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        errorBuilder: (_, __, ___) =>
                                            Container(
                                          width: double.infinity,
                                          height: 160.0,
                                          color: Colors.black26,
                                          child: const Center(
                                            child: Icon(
                                              Icons.videocam_rounded,
                                              color: Colors.white60,
                                              size: 40.0,
                                            ),
                                          ),
                                        ),
                                      )
                                    else
                                      Container(
                                        width: double.infinity,
                                        height: 160.0,
                                        color: Colors.black26,
                                        child: const Center(
                                          child: Icon(
                                            Icons.videocam_rounded,
                                            color: Colors.white60,
                                            size: 40.0,
                                          ),
                                        ),
                                      ),
                                    Container(
                                      width: double.infinity,
                                      height: 160.0,
                                      color: Colors.black.withAlpha(40),
                                    ),
                                    Container(
                                      width: 40.0,
                                      height: 40.0,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Color(0xFF0552EB),
                                        size: 26.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 16.0),
            ],
          ),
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
