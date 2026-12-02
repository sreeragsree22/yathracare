import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/vehicle_scrap/data/models/vehicle_scrap_model.dart';
import 'package:yathra_care/features/vehicle_scrap/presentation/screens/vehicle_scrap_details_screen.dart';
import 'package:yathra_care/features/vehicle_scrap/providers/vehicle_scrap_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class FindVehicleScrapScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindVehicleScrapScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindVehicleScrapScreen> createState() => _FindVehicleScrapScreenState();
}

class _FindVehicleScrapScreenState extends ConsumerState<FindVehicleScrapScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);
    final scrapServices = ref.watch(vehicleScrapServicesProvider);
    final activeFilter = ref.watch(vehicleScrapFilterCategoryProvider);
    final searchQuery = ref.watch(vehicleScrapSearchQueryProvider);
    final currentTab = ref.watch(currentTabProvider);

    final filteredServices = scrapServices.where((s) {
      if (searchQuery.isNotEmpty &&
          !s.name.toLowerCase().contains(searchQuery.toLowerCase()) &&
          !s.locationText.toLowerCase().contains(searchQuery.toLowerCase())) {
        return false;
      }
      if (activeFilter == 'Best Price') {
        return s.badges.any((b) => b.toLowerCase().contains('best'));
      } else if (activeFilter == 'Certified') {
        return s.isVerified;
      } else if (activeFilter == 'Free Pickup') {
        return s.badges.any((b) => b.toLowerCase().contains('pickup'));
      }
      return true;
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
          PageHeaderWithSubtitle(
            title: 'Vehicle Scrap',
            subtitle: 'Find the best vehicle scrap buyers near you',
            centerTitle: true,
            onBackPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                ref.read(currentTabProvider.notifier).state = 0;
              }
            },
          ),
          const SizedBox(height: 12.0),

          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search Bar with Blue Search Button (Always visible)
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
                              onChanged: (val) {
                                ref.read(vehicleScrapSearchQueryProvider.notifier).state = val;
                              },
                              style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                              decoration: InputDecoration(
                                hintText: 'Search for Vehicle scrap service.....',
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
                            onTap: () {},
                            child: Container(
                              width: 48.0,
                              height: 48.0,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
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
                    const SizedBox(height: 16.0),

                    if (widget.showFilters) ...[
                      // Filter Badges Row
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              context: context,
                              label: 'Nearby',
                              icon: Icon(Icons.near_me_rounded, size: 16.0, color: activeFilter == 'Nearby' ? Colors.white : AppColors.primary),
                              isSelected: activeFilter == 'Nearby',
                              onTap: () => ref.read(vehicleScrapFilterCategoryProvider.notifier).state = 'Nearby',
                            ),
                            const SizedBox(width: 8.0),
                            _buildFilterChip(
                              context: context,
                              label: 'Best Price',
                              svgIcon: AppIcons.bestPrice,
                              isSelected: activeFilter == 'Best Price',
                              onTap: () => ref.read(vehicleScrapFilterCategoryProvider.notifier).state = 'Best Price',
                            ),
                            const SizedBox(width: 8.0),
                            _buildFilterChip(
                              context: context,
                              label: 'Certified',
                              svgIcon: AppIcons.verified,
                              isSelected: activeFilter == 'Certified',
                              onTap: () => ref.read(vehicleScrapFilterCategoryProvider.notifier).state = 'Certified',
                            ),
                            const SizedBox(width: 8.0),
                            _buildFilterChip(
                              context: context,
                              label: 'Free Pickup',
                              svgIcon: AppIcons.truck,
                              isSelected: activeFilter == 'Free Pickup',
                              onTap: () => ref.read(vehicleScrapFilterCategoryProvider.notifier).state = 'Free Pickup',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16.0),
                    ],

                    // Map Banner Container
                    Container(
                      height: 110.0,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                        image: const DecorationImage(
                          image: AssetImage(AppImages.serviceLocation),
                          fit: BoxFit.cover,
                          opacity: 0.85,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            left: 12.0,
                            bottom: 12.0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(20),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.location_on, color: AppColors.primary, size: 18.0),
                                  const SizedBox(width: 6.0),
                                  Text(
                                    '${scrapServices.length} Scrap Buyers\nNearby',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            right: 12.0,
                            bottom: 12.0,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Opening Scrap Buyers Map View...')),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: const Icon(Icons.map_outlined, size: 14.0),
                              label: const Text(
                                'View Map',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14.0),

                    // Cards Listing / States
                    if (ref.watch(categoryBranchListProvider('vehicle_scrap')).isLoading && scrapServices.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40.0),
                          child: CircularProgressIndicator(color: cs.primary),
                        ),
                      )
                    else if (filteredServices.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40.0),
                          child: Text(
                            'No vehicle scrap services found in your area.',
                            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.0),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredServices.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 14.0),
                        itemBuilder: (context, index) {
                          final item = filteredServices[index];
                          return _buildScrapCard(context, item);
                        },
                      ),
                    const SizedBox(height: 20.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        },
        onTapSos: () {},
      ),
    );
  }

  Widget _buildFilterChip({
    required BuildContext context,
    required String label,
    Widget? icon,
    String? svgIcon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: isSelected ? AppColors.primary : cs.outline,
            width: 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (svgIcon != null)
              SvgPicture.asset(
                svgIcon,
                width: 16.0,
                height: 16.0,
                colorFilter: ColorFilter.mode(
                  isSelected ? Colors.white : AppColors.primary,
                  BlendMode.srcIn,
                ),
              )
            else if (icon != null)
              icon,
            const SizedBox(width: 6.0),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrapCard(BuildContext context, VehicleScrapModel service) {
    final cs = Theme.of(context).colorScheme;
    final wishlistItem = WishlistItemModel.fromVehicleScrap(service);
    final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VehicleScrapDetailsScreen(service: service),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: cs.outline, width: 0.8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Image Block with Heart Wishlist
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: AppAssetImage(
                    path: service.imagePath,
                    width: 110.0,
                    height: 135.0,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: () {
                      ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4.0),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? AppColors.sosRed : Colors.grey[700],
                        size: 16.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12.0),

            // Right Info Details Block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Verified Badge
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          service.name,
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (service.isVerified) ...[
                        const SizedBox(width: 4.0),
                        const AppAssetImage(
                          path: AppIcons.verified,
                          width: 15.0,
                          height: 15.0,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4.0),

                  // Rating, Lighter Distance & Available badge
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                      const SizedBox(width: 2.0),
                      Text(
                        '${service.rating}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          ' • ${service.distanceText}',
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w400,
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4.0),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 2.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2F9E5),
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        child: const Text(
                          '+ Available',
                          style: TextStyle(
                            fontSize: 9.0,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF06800B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),

                  // Location Row
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, color: cs.onSurfaceVariant, size: 13.0),
                      const SizedBox(width: 3.0),
                      Expanded(
                        child: Text(
                          service.locationText,
                          style: TextStyle(
                            fontSize: 11.0,
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),

                  // Badges Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: service.badges.map((b) {
                        return Container(
                          margin: const EdgeInsets.only(right: 6.0),
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                b.toLowerCase().contains('pickup') ? Icons.local_shipping_outlined : Icons.sell_outlined,
                                size: 12.0,
                                color: cs.onSurface,
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                b,
                                style: TextStyle(
                                  fontSize: 10.0,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10.0),

                  // Bottom Action Bar inside card: 5 mins badge, Directions, Call button at right (Matching Towing Card Style)
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.access_time, color: Colors.white, size: 12.0),
                            SizedBox(width: 4.0),
                            Text(
                              '5 mins',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.0,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),

                      // Directions Button (PrimaryContainer Circle)
                      InkWell(
                        onTap: () {},
                        borderRadius: BorderRadius.circular(20.0),
                        child: Container(
                          width: 32.0,
                          height: 32.0,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const AppAssetImage(
                            path: AppIcons.direction,
                            width: 15.0,
                            height: 15.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),

                      // Call Button (PrimaryContainer Circle)
                      InkWell(
                        onTap: () => PhoneDialerUtil.launchDialer(context, service.phoneNumber),
                        borderRadius: BorderRadius.circular(20.0),
                        child: Container(
                          width: 32.0,
                          height: 32.0,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.phone, color: cs.primary, size: 15.0),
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
