import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/vehicle_details/presentation/screens/vehicle_detailing_details_screen.dart';
import 'package:yathra_care/features/vehicle_details/presentation/widgets/vehicle_details_card_widget.dart';
import 'package:yathra_care/features/vehicle_details/providers/vehicle_details_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class FindVehicleDetailsScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindVehicleDetailsScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindVehicleDetailsScreen> createState() => _FindVehicleDetailsScreenState();
}

class _FindVehicleDetailsScreenState extends ConsumerState<FindVehicleDetailsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(vehicleDetailsSearchQueryProvider.notifier).state = '';
      ref.read(vehicleDetailsCategoryFilterProvider.notifier).state = 'All';
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    ref.read(vehicleDetailsSearchQueryProvider.notifier).state = val;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);
    final searchQuery = ref.watch(vehicleDetailsSearchQueryProvider);
    final selectedFilter = ref.watch(vehicleDetailsCategoryFilterProvider);
    final services = ref.watch(vehicleDetailsServicesProvider);

    // Apply filtering
    final filteredServices = services.where((srv) {
      final matchesSearch = srv.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          srv.locationText.toLowerCase().contains(searchQuery.toLowerCase()) ||
          srv.servicesOffered.any((s) => s.toLowerCase().contains(searchQuery.toLowerCase()));

      if (selectedFilter == 'All') return matchesSearch;
      return matchesSearch; // In mock data, all centers support All/Car/Bike/Caravan/Truck
    }).toList();

    // Category chips list
    final List<Map<String, dynamic>> filterItems = [
      {'id': 'All', 'label': 'All', 'iconPath': null, 'iconData': Icons.grid_view_rounded},
      {'id': 'Car', 'label': 'Car', 'iconPath': AppIcons.tablerCar, 'iconData': null},
      {'id': 'Bike', 'label': 'Bike', 'iconPath': AppIcons.bikeTowing, 'iconData': null},
      {'id': 'Caravan', 'label': 'Caravan', 'iconPath': AppIcons.caravan, 'iconData': null},
      {'id': 'Truck', 'label': 'Truck', 'iconPath': AppIcons.truck, 'iconData': null},
    ];

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          LocationHeaderBar(
            locationText: selectedAddress,
            onTapLocation: () => SelectAddressBottomSheet.show(context),
          ),
          PageHeaderWithSubtitle(
            title: 'Vehicle Detailing',
            subtitle: 'Professional car & bike detailing and interior/exterior care.',
            centerTitle: true,
            onBackPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                ref.read(currentTabProvider.notifier).state = 0;
              }
            },
          ),

          // Search Bar & Search Icon Button (Always visible)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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
                  Icon(Icons.search_rounded, color: cs.onSurfaceVariant, size: 18.0),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Search for vehicle Detailing centre.....',
                        hintStyle: TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        filled: false,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                      ),
                    ),
                  ),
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
          ),

          if (widget.showFilters) ...[

            // Filter Badges Horizontal Row
            Container(
              height: 48.0,
              margin: const EdgeInsets.symmetric(vertical: 6.0),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                scrollDirection: Axis.horizontal,
                itemCount: filterItems.length,
                itemBuilder: (context, index) {
                  final item = filterItems[index];
                  final isSelected = selectedFilter == item['id'];
                  final iconPath = item['iconPath'] as String?;
                  const double iconSize = 16.0;

                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: InkWell(
                      onTap: () {
                        ref.read(vehicleDetailsCategoryFilterProvider.notifier).state = item['id'] as String;
                      },
                      borderRadius: BorderRadius.circular(20.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        decoration: BoxDecoration(
                          color: isSelected ? cs.primaryContainer : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(
                            color: isSelected ? cs.primary : cs.outline,
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (iconPath != null) ...[
                              AppAssetImage(
                                path: iconPath,
                                width: iconSize,
                                height: iconSize,
                                color: isSelected ? cs.primary : cs.onSurface,
                              ),
                              const SizedBox(width: 6.0),
                            ] else if (item['iconData'] != null) ...[
                              Icon(
                                item['iconData'] as IconData,
                                size: iconSize,
                                color: isSelected ? cs.primary : cs.onSurface,
                              ),
                              const SizedBox(width: 6.0),
                            ],
                            Text(
                              item['label'] as String,
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? cs.primary : cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          // Results Count Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${filteredServices.length} vehicle detailing centre available',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),

          // Cards List / States
          Expanded(
            child: (ref.watch(categoryBranchListProvider('vehicle_detailing')).isLoading && services.isEmpty)
                ? Center(
                    child: CircularProgressIndicator(color: cs.primary),
                  )
                : filteredServices.isEmpty
                    ? Center(
                        child: Text(
                          'No vehicle detailing centres match your criteria.',
                          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.0),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: filteredServices.length,
                        itemBuilder: (context, index) {
                          final srv = filteredServices[index];
                          return VehicleDetailsCardWidget(
                            service: srv,
                            onTapCall: () => PhoneDialerUtil.launchDialer(context, srv.phoneNumber),
                            onTapFavorite: () {
                              ref.read(vehicleDetailsServicesProvider.notifier).toggleFavorite(srv.id);
                            },
                            onTapDirection: () async {
                              final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(srv.locationText)}');
                              if (await canLaunchUrl(url)) {
                                await launchUrl(url);
                              }
                            },
                            onTapView: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VehicleDetailingDetailsScreen(serviceId: srv.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(),
    );
  }
}
