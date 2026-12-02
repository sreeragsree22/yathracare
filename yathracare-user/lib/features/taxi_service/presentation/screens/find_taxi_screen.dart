import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/taxi_service/data/models/taxi_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/taxi_service/presentation/screens/taxi_details_screen.dart';
import 'package:yathra_care/features/taxi_service/providers/taxi_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';

class FindTaxiScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindTaxiScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindTaxiScreen> createState() => _FindTaxiScreenState();
}

class _FindTaxiScreenState extends ConsumerState<FindTaxiScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchController.text = ref.read(taxiSearchQueryProvider);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedAddress = ref.watch(selectedAddressProvider);

    final searchQuery = ref.watch(taxiSearchQueryProvider);
    final selectedFilter = ref.watch(taxiCategoryFilterProvider);
    final allTaxis = ref.watch(taxiListProvider);

    // Filter Logic
    final filteredTaxis = allTaxis.where((t) {
      final q = searchQuery.toLowerCase();
      final matchesSearch = searchQuery.isEmpty ||
          t.name.toLowerCase().contains(q) ||
          t.category.toLowerCase().contains(q);

      final matchesFilter = selectedFilter == 'Nearby' ||
          t.category.toLowerCase() == selectedFilter.toLowerCase();

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          LocationHeaderBar(
            locationText: selectedAddress,
            onTapLocation: () => SelectAddressBottomSheet.show(context),
          ),
          const SizedBox(height: 12.0),
          const PageHeaderWithSubtitle(
            title: 'Nearest Taxis',
            subtitle: 'Available near you',
            centerTitle: true,
          ),
          const SizedBox(height: 16.0),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Search Bar (Always visible)
                  Container(
                    height: 40.0,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: cs.outline, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12.0),
                        Icon(Icons.search_rounded, color: cs.onSurfaceVariant, size: 18.0),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) => ref.read(taxiSearchQueryProvider.notifier).state = val,
                            style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Search for taxi service....',
                              hintStyle: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                              filled: false,
                            ),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18.0),
                            onPressed: () {
                              _searchController.clear();
                              ref.read(taxiSearchQueryProvider.notifier).state = '';
                            },
                          ),
                        const SizedBox(width: 4.0),
                        Container(
                          width: 40.0,
                          height: 40.0,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0552EB),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(9.0),
                              bottomRight: Radius.circular(9.0),
                            ),
                          ),
                          child: const Icon(Icons.search_rounded, color: Colors.white, size: 18.0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16.0),

                  if (widget.showFilters) ...[

                    // Filter Chips
                    SizedBox(
                      height: 32.0,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 5,
                        separatorBuilder: (_, __) => const SizedBox(width: 8.0),
                        itemBuilder: (context, index) {
                          final items = [
                            {'id': 'Nearby', 'label': 'Nearby', 'iconData': Icons.near_me_rounded, 'iconPath': null},
                            {'id': 'Sedan', 'label': 'Sedan', 'iconPath': AppIcons.sedan, 'iconData': null},
                            {'id': 'Auto', 'label': 'Auto', 'iconData': Icons.electric_rickshaw_outlined, 'iconPath': null},
                            {'id': 'SUV', 'label': 'SUV', 'iconPath': AppIcons.suv, 'iconData': null},
                            {'id': 'Hatchback', 'label': 'Hatchback', 'iconPath': AppIcons.hatchback, 'iconData': null},
                          ];
                          final item = items[index];
                          final isSelected = selectedFilter == item['id'];
                          final id = item['id'] as String;

                          double iconW = 18.0;
                          double iconH = 18.0;
                          if (id == '24/7') {
                            iconW = 17.0; iconH = 17.0;
                          } else if (id == 'Truck') {
                            iconW = 16.0; iconH = 16.0;
                          } else if (id == 'Car') {
                            iconW = 18.0; iconH = 18.0;
                          } else if (id == 'Auto') {
                            iconW = 20.0; iconH = 20.0;
                          } else if (id == 'Bike') {
                            iconW = 22.0; iconH = 22.0;
                          }

                          return InkWell(
                            onTap: () {
                              ref.read(taxiCategoryFilterProvider.notifier).state = item['id'] as String;
                            },
                            borderRadius: BorderRadius.circular(10.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF0552EB) : cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10.0),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF0552EB) : cs.outline,
                                  width: isSelected ? 1.5 : 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  if (item['iconPath'] != null)
                                    SvgPicture.asset(
                                      item['iconPath'] as String,
                                      width: iconW,
                                      height: iconH,
                                      colorFilter: ColorFilter.mode(
                                        isSelected ? Colors.white : cs.onSurface,
                                        BlendMode.srcIn,
                                      ),
                                    )
                                  else if (item['iconData'] != null)
                                    Icon(
                                      item['iconData'] as IconData,
                                      size: iconW,
                                      color: isSelected ? Colors.white : cs.onSurface,
                                    ),
                                  const SizedBox(width: 6.0),
                                  Text(
                                    item['label'] as String,
                                    style: TextStyle(
                                      fontSize: 12.0,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                      color: isSelected ? Colors.white : cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16.0),
                  ],

                  // Map Container
                  Container(
                    height: 200.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E222D) : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: cs.primary, width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14.0),
                      child: Stack(
                        children: [
                          // Vector Map Background lines drawing
                          Positioned.fill(
                            child: CustomPaint(
                              painter: MapPainter(
                                isDark: isDark,
                                lineBg: isDark ? const Color(0xFF2A2E3D) : Colors.white,
                                borderBg: isDark ? const Color(0xFF383C4D) : const Color(0xFFE0E0E0),
                              ),
                            ),
                          ),

                          // Landmarks
                          const Positioned(
                            top: 25.0,
                            left: 140.0,
                            child: Row(
                              children: [
                                Icon(Icons.location_on, color: Color(0xFF0552EB), size: 14.0),
                                SizedBox(width: 2.0),
                                Text(
                                  'City Mall',
                                  style: TextStyle(
                                    fontSize: 9.0,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0552EB),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Positioned(
                            bottom: 60.0,
                            right: 20.0,
                            child: Text(
                              'Central Park',
                              style: TextStyle(
                                fontSize: 9.0,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF27AE60),
                              ),
                            ),
                          ),

                          // Roads texts
                          Positioned(
                            top: 45.0,
                            left: 170.0,
                            child: RotationTransition(
                              turns: const AlwaysStoppedAnimation(-20 / 360),
                              child: Text(
                                'MG Road',
                                style: TextStyle(fontSize: 7.0, color: cs.onSurfaceVariant, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 50.0,
                            left: 180.0,
                            child: RotationTransition(
                              turns: const AlwaysStoppedAnimation(35 / 360),
                              child: Text(
                                'Park Street',
                                style: TextStyle(fontSize: 7.0, color: cs.onSurfaceVariant, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),

                          // Pulsating User location dot
                          Center(
                            child: Container(
                              width: 32.0,
                              height: 32.0,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0552EB).withAlpha(30),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Container(
                                  width: 12.0,
                                  height: 12.0,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0552EB),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: cs.onSurface.withAlpha(50),
                                        blurRadius: 4.0,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Car Pin 1 (Top Left): 2 min (0.4 km)
                          _buildMapCarPin(
                            context,
                            top: 25.0,
                            left: 30.0,
                            eta: '2 min',
                            dist: '0.4 km',
                          ),

                          // Car Pin 2 (Top Right): 3 min (0.5 km)
                          _buildMapCarPin(
                            context,
                            top: 30.0,
                            right: 40.0,
                            eta: '3 min',
                            dist: '0.5 km',
                          ),

                          // Car Pin 3 (Bottom Left): 4 min (0.7 km)
                          _buildMapCarPin(
                            context,
                            bottom: 25.0,
                            left: 45.0,
                            eta: '4 min',
                            dist: '0.7 km',
                          ),

                          // Car Pin 4 (Bottom Right): 5 min (1.0 km)
                          _buildMapCarPin(
                            context,
                            bottom: 20.0,
                            right: 30.0,
                            eta: '5 min',
                            dist: '1.0 km',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),

                  // Taxis Available count
                  Text(
                    '${filteredTaxis.length} Taxis available',
                    style: TextStyle(
                      fontSize: 13.0,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  // Taxi List
                  if (ref.watch(categoryBranchListProvider('taxi_service')).isLoading && allTaxis.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30.0),
                        child: CircularProgressIndicator(color: cs.primary),
                      ),
                    )
                  else if (filteredTaxis.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30.0),
                        child: Text(
                          'No taxi services found.',
                          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.0),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredTaxis.length,
                          itemBuilder: (context, index) {
                            final taxi = filteredTaxis[index];
                            return _buildTaxiCard(context, taxi);
                          },
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 2, // Highlight SOS center button
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          Navigator.pop(context);
        },
        onTapSos: () {},
      ),
    );
  }

  Widget _buildMapCarPin(
    BuildContext context, {
    double? top,
    double? bottom,
    double? left,
    double? right,
    required String eta,
    required String dist,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Speech Bubble callout
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(6.0),
              boxShadow: [
                BoxShadow(
                  color: cs.outline,
                  blurRadius: 2.0,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  eta,
                  style: TextStyle(fontSize: 7.0, fontWeight: FontWeight.bold, color: cs.onSurface),
                ),
                Text(
                  dist,
                  style: TextStyle(fontSize: 6.0, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2.0),
          // Car icon marker
          Container(
            padding: const EdgeInsets.all(3.0),
            decoration: const BoxDecoration(
              color: Color(0xFF0552EB),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.directions_car,
              size: 10.0,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaxiCard(BuildContext context, TaxiModel taxi) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final wishlistItem = WishlistItemModel.fromTaxi(taxi);
    final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TaxiDetailsScreen(taxi: taxi),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: cs.outline, width: 0.8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Image on the left with Heart Overlay
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: Container(
                    padding: const EdgeInsets.all(4.0),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: cs.outline, width: 0.8),
                    ),
                    child: AppAssetImage(
                      path: taxi.imagePath,
                      width: 90.0,
                      height: 80.0,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  top: 4.0,
                  right: 4.0,
                  child: InkWell(
                    onTap: () {
                      ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                    },
                    borderRadius: BorderRadius.circular(100.0),
                    child: Container(
                      padding: const EdgeInsets.all(4.0),
                      decoration: const BoxDecoration(
                        color: Colors.black38,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border_rounded,
                        size: 13.0,
                        color: isFav ? AppColors.sosRed : Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12.0),

            // Details in the middle & right
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Star Rating + ETA badge
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          taxi.name,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4.0),
                      const Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                      const SizedBox(width: 2.0),
                      Text(
                        '${taxi.rating}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const Spacer(),
                      // ETA badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E3A23) : const Color(0xFFD7F5DD),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Text(
                          '${taxi.etaText} away',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF00A82D),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),

                  // Category & Seater info: Sedan • 4 seater
                  Text(
                    '${taxi.category}  •  ${taxi.seatsCount} seater',
                    style: TextStyle(
                      fontSize: 11.0,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8.0),

                  // Address details with bxs_map icon + Direction & Call buttons
                  Row(
                    children: [
                      AppAssetImage(
                        path: AppIcons.bxsMap,
                        width: 13.0,
                        height: 13.0,
                        color: cs.onSurface,
                      ),
                      const SizedBox(width: 4.0),
                      Expanded(
                        child: Text(
                          taxi.locationText,
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6.0),

                      // Direction icon button
                      InkWell(
                        onTap: () async {
                          final query = Uri.encodeComponent('${taxi.name}, ${taxi.locationText}');
                          final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          }
                        },
                        borderRadius: BorderRadius.circular(20.0),
                        child: Container(
                          width: 30.0,
                          height: 30.0,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const AppAssetImage(
                            path: AppIcons.direction,
                            width: 14.0,
                            height: 14.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      // Call icon button
                      InkWell(
                        onTap: () {
                          PhoneDialerUtil.launchDialer(context, taxi.phoneNumber);
                        },
                        borderRadius: BorderRadius.circular(20.0),
                        child: Container(
                          width: 30.0,
                          height: 30.0,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.phone,
                            color: cs.primary,
                            size: 14.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MapPainter extends CustomPainter {
  final bool isDark;
  final Color lineBg;
  final Color borderBg;

  MapPainter({
    required this.isDark,
    required this.lineBg,
    required this.borderBg,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = lineBg
      ..strokeWidth = 24.0
      ..strokeCap = StrokeCap.round;

    final borderPaint = Paint()
      ..color = borderBg
      ..strokeWidth = 26.0
      ..strokeCap = StrokeCap.round;

    // Draw background grid streets
    void drawStreet(Offset start, Offset end) {
      canvas.drawLine(start, end, borderPaint);
      canvas.drawLine(start, end, linePaint);
    }

    // Horizontal street (MG Road)
    drawStreet(Offset(0, size.height * 0.25), Offset(size.width, size.height * 0.45));

    // Diagonal street (Park Street)
    drawStreet(Offset(size.width * 0.2, 0), Offset(size.width * 0.8, size.height));

    // Short connecting street
    drawStreet(Offset(size.width * 0.4, size.height * 0.33), Offset(size.width * 0.1, size.height * 0.9));
  }

  @override
  bool shouldRepaint(covariant MapPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.lineBg != lineBg ||
        oldDelegate.borderBg != borderBg;
  }
}
