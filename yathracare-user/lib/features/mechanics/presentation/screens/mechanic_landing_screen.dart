import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/core/widgets/vehicle_item_widget.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/mechanics/presentation/screens/find_mechanic_screen.dart';
import 'package:yathra_care/features/mechanics/presentation/screens/mechanic_profile_screen.dart';
import 'package:yathra_care/features/mechanics/presentation/widgets/mechanic_card_widget.dart';
import 'package:yathra_care/features/mechanics/providers/mechanic_providers.dart';
import 'package:yathra_care/features/vehicles/presentation/screens/vehicle_selection_screen.dart';

class MechanicLandingScreen extends ConsumerWidget {
  final bool showFilters;

  const MechanicLandingScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);
    final mechanicsList = ref.watch(mechanicsProvider);
    final currentTab = ref.watch(currentTabProvider);

    final vehicleTypes = [
      {'name': 'Car', 'image': AppImages.car},
      {'name': 'Bike', 'image': AppImages.bike},
      {'name': 'Bus', 'image': AppImages.bus},
      {'name': 'Truck', 'image': AppImages.truck},
      {'name': 'Auto', 'image': AppImages.auto},
      {'name': 'JCB', 'image': AppImages.jcb},
      {'name': 'Tanker', 'image': AppImages.tanker},
      {'name': 'Ev', 'image': AppImages.ev},
    ];

    const servicesOffered = [
      {'name': 'AC Repair', 'icon': AppIcons.acIcon},
      {'name': 'Engine Repair', 'icon': AppIcons.engine},
      {'name': 'Tyre Service', 'icon': AppIcons.tyre},
      {'name': 'Battery Service', 'icon': AppIcons.battery},
      {'name': 'Electrical', 'icon': AppIcons.electrical},
    ];

    final sectionHeadingStyle = TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
    );

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          // Reused Location Header Bar
          LocationHeaderBar(
            locationText: selectedAddress,
            onTapLocation: () => SelectAddressBottomSheet.show(context),
          ),
          const SizedBox(height: 8.0),

          // Header Title ("Mechanical Person")
          const PageHeaderWithSubtitle(
            title: 'Mechanical Person',
            centerTitle: true,
          ),
          const SizedBox(height: 10.0),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar Trigger
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FindMechanicScreen(showFilters: showFilters),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(10.0),
                    child: Container(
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
                            child: Text(
                              'Search for Vehicle Type, Services Type......',
                              style: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            width: 48.0,
                            height: 48.0,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(9.0),
                                bottomRight: Radius.circular(9.0),
                              ),
                            ),
                            child: Icon(Icons.search_rounded, color: cs.onPrimary, size: 22.0),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14.0),

                  // Vehicle Type Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Vehicle Type',
                        style: sectionHeadingStyle,
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const VehicleSelectionScreen()),
                          );
                        },
                        borderRadius: BorderRadius.circular(20.0),
                        child: Container(
                          width: 30.0,
                          height: 30.0,
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            shape: BoxShape.circle,
                            border: Border.all(color: cs.outline, width: 0.8),
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 16.0,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),

                  // Vehicle Type Grid
                  GridView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: vehicleTypes.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10.0,
                      mainAxisSpacing: 10.0,
                      childAspectRatio: 0.76,
                    ),
                    itemBuilder: (context, index) {
                      final item = vehicleTypes[index];
                      return VehicleItemWidget(
                        title: item['name']!,
                        iconPath: item['image']!,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FindMechanicScreen(
                                initialVehicleType: item['name']!,
                                showFilters: showFilters,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 14.0),

                  // Services Offered Header
                  Text(
                    'Services Offered',
                    style: sectionHeadingStyle,
                  ),
                  const SizedBox(height: 10.0),

                  // Services Offered Horizontal List
                  SizedBox(
                    height: 64.0,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: servicesOffered.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10.0),
                      itemBuilder: (context, index) {
                        final service = servicesOffered[index];
                        return InkWell(
                          onTap: () {
                            ref.read(selectedMechanicCategoryFilterProvider.notifier).state =
                                service['name']!;
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const FindMechanicScreen()),
                            );
                          },
                          borderRadius: BorderRadius.circular(12.0),
                          child: Container(
                            width: 96.0,
                            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(
                                color: cs.outline,
                                width: 0.8,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ShaderMask(
                                  shaderCallback: (Rect bounds) {
                                    return const LinearGradient(
                                      colors: [Color(0xFF0552EB), Color(0xFF292C3D)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ).createShader(bounds);
                                  },
                                  child: AppAssetImage(
                                    path: service['icon']!,
                                    width: 22.0,
                                    height: 22.0,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  service['name']!,
                                  style: TextStyle(
                                    fontSize: 11.0,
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
                      },
                    ),
                  ),
                  const SizedBox(height: 14.0),

                  // Popular Mechanics Nearby Header
                  Text(
                    'Popular Mechanics Nearby',
                    style: sectionHeadingStyle,
                  ),
                  const SizedBox(height: 10.0),

                  // Popular Mechanics Vertical Scroll List
                  ListView.separated(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: mechanicsList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                    itemBuilder: (context, index) {
                      final item = mechanicsList[index];
                      return MechanicCardWidget(
                        mechanic: item,
                        isHorizontal: false,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MechanicProfileScreen(mechanic: item),
                            ),
                          );
                        },
                        onCallTap: () => PhoneDialerUtil.launchDialer(context, item.phoneNumber),
                        onFavoriteTap: () {
                          ref.read(mechanicsProvider.notifier).toggleFavorite(item.id);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20.0),
                ],
              ),
            ),
          ),
        ],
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
