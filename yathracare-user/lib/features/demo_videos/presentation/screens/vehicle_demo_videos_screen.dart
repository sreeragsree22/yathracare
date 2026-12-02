import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/demo_videos/presentation/widgets/video_player_dialog.dart';
import 'package:yathra_care/features/demo_videos/providers/demo_videos_providers.dart';

class VehicleDemoVideosScreen extends ConsumerStatefulWidget {
  final String initialVehicleType;
  final String searchQuery;

  const VehicleDemoVideosScreen({
    super.key,
    required this.initialVehicleType,
    this.searchQuery = '',
  });

  @override
  ConsumerState<VehicleDemoVideosScreen> createState() =>
      _VehicleDemoVideosScreenState();
}

class _VehicleDemoVideosScreenState
    extends ConsumerState<VehicleDemoVideosScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _activeVehicleType;
  String _activeCategory = 'All';
  String _localSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _activeVehicleType = widget.initialVehicleType;
    _localSearchQuery = widget.searchQuery;
    _searchController.text = _localSearchQuery;
  }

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

    final vehicleCategories = [
      {'id': 'All', 'title': 'All'},
      {'id': 'Car', 'title': 'Car'},
      {'id': 'Bike', 'title': 'Bike'},
      {'id': 'Truck', 'title': 'Truck'},
      {'id': 'Bus', 'title': 'Bus'},
      {'id': 'Auto', 'title': 'Auto'},
      {'id': 'JCB', 'title': 'JCB'},
    ];

    final serviceFilters = [
      {'id': 'All', 'title': 'All'},
      {'id': 'Engine', 'title': 'Engine'},
      {'id': 'Battery', 'title': 'Battery'},
      {'id': 'Tyre', 'title': 'Tyre'},
      {'id': 'Brakes', 'title': 'Brakes'},
      {'id': 'AC', 'title': 'AC'},
    ];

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
                fontSize: 10.0,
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
                    Icon(Icons.search_rounded,
                        color: cs.onSurfaceVariant, size: 20.0),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {
                            _localSearchQuery = val;
                          });
                        },
                        style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                        decoration: InputDecoration(
                          hintText:
                              'Search for demo video title or description...',
                          hintStyle: TextStyle(
                              fontSize: 13.0, color: cs.onSurfaceVariant),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12.0),
                        ),
                      ),
                    ),
                    if (_localSearchQuery.isNotEmpty)
                      IconButton(
                        icon: Icon(Icons.clear_rounded,
                            size: 18.0, color: cs.onSurfaceVariant),
                        onPressed: () {
                          setState(() {
                            _localSearchQuery = '';
                            _searchController.clear();
                          });
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),

              // Vehicle Type Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: vehicleCategories.map((item) {
                    final isSelected =
                        _activeVehicleType.toLowerCase() ==
                            item['id']!.toLowerCase();
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(
                          item['title']!,
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : cs.onSurface,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFF0552EB),
                        backgroundColor: cs.surfaceContainerHighest,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _activeVehicleType = item['id']!;
                            });
                          }
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100.0),
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFF0552EB)
                                : cs.outline,
                            width: 0.8,
                          ),
                        ),
                        showCheckmark: false,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10.0),

              // Category / Service Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: serviceFilters.map((item) {
                    final isSelected =
                        _activeCategory.toLowerCase() ==
                            item['id']!.toLowerCase();
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(
                          item['title']!,
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : cs.onSurface,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFF0552EB),
                        backgroundColor: cs.surfaceContainerHighest,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _activeCategory = item['id']!;
                            });
                          }
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100.0),
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFF0552EB)
                                : cs.outline,
                            width: 0.8,
                          ),
                        ),
                        showCheckmark: false,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16.0),

              // Videos List (Dynamic with Loading, Empty & Error states)
              demoVideosAsync.when(
                loading: () => Container(
                  height: 200.0,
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
                data: (allVideos) {
                  final filteredVideos = allVideos.where((v) {
                    final lowerVeh = _activeVehicleType.toLowerCase();
                    final matchesVehicle = lowerVeh == 'all' ||
                        v.vehicleType == null ||
                        v.vehicleType!.isEmpty ||
                        v.vehicleType!.toLowerCase() == lowerVeh ||
                        v.title.toLowerCase().contains(lowerVeh) ||
                        v.description.toLowerCase().contains(lowerVeh);

                    final lowerCat = _activeCategory.toLowerCase();
                    final matchesCategory = lowerCat == 'all' ||
                        v.category == null ||
                        v.category!.isEmpty ||
                        v.category!.toLowerCase() == lowerCat ||
                        v.title.toLowerCase().contains(lowerCat) ||
                        v.description.toLowerCase().contains(lowerCat);

                    final q = _localSearchQuery.toLowerCase().trim();
                    final matchesSearch = q.isEmpty ||
                        v.title.toLowerCase().contains(q) ||
                        v.description.toLowerCase().contains(q);

                    return matchesVehicle && matchesCategory && matchesSearch;
                  }).toList();

                  if (filteredVideos.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Text(
                          'No demo videos match this filter.',
                          style: TextStyle(
                              color: cs.onSurfaceVariant, fontSize: 13.0),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredVideos.length,
                    itemBuilder: (context, index) {
                      final video = filteredVideos[index];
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
                    },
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
