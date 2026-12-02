import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/drivers/presentation/screens/driver_details_screen.dart';
import 'package:yathra_care/features/drivers/presentation/widgets/driver_card_widget.dart';
import 'package:yathra_care/features/drivers/providers/drivers_providers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';

class FindDriversScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindDriversScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindDriversScreen> createState() => _FindDriversScreenState();
}

class _FindDriversScreenState extends ConsumerState<FindDriversScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(driversSearchQueryProvider.notifier).state = '';
      ref.read(driversCategoryFilterProvider.notifier).state = 'All';
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    ref.read(driversSearchQueryProvider.notifier).state = val;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);
    final searchQuery = ref.watch(driversSearchQueryProvider);
    final selectedFilter = ref.watch(driversCategoryFilterProvider);
    final services = ref.watch(driversServicesProvider);

    // Apply filtering
    final filteredServices = services.where((srv) {
      final matchesSearch = srv.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          srv.locationText.toLowerCase().contains(searchQuery.toLowerCase()) ||
          srv.servicesOffered.any((s) => s.toLowerCase().contains(searchQuery.toLowerCase()));

      if (selectedFilter == 'All') return matchesSearch;
      if (selectedFilter == 'Local Driver') {
        return matchesSearch && srv.servicesOffered.any((s) => s.toLowerCase().contains('local'));
      }
      if (selectedFilter == 'Outstation') {
        return matchesSearch && srv.servicesOffered.any((s) => s.toLowerCase().contains('outstation'));
      }
      if (selectedFilter == 'Full Time') {
        return matchesSearch && srv.statusText.toLowerCase() == 'available';
      }
      return matchesSearch;
    }).toList();

    // Category chips list
    final List<Map<String, dynamic>> filterItems = [
      {'id': 'All', 'label': 'All', 'iconPath': null, 'iconData': Icons.grid_view_rounded},
      {'id': 'Local Driver', 'label': 'Local Driver', 'iconPath': AppIcons.localDriver, 'iconData': null},
      {'id': 'Outstation', 'label': 'Outstation', 'iconPath': AppIcons.outstation, 'iconData': null},
      {'id': 'Full Time', 'label': 'Full Time', 'iconPath': AppIcons.fulltime, 'iconData': null},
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
            title: 'Find Driver',
            subtitle: 'Reliable drivers, ready to get you moving.',
            centerTitle: true,
            onBackPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                ref.read(currentTabProvider.notifier).state = 0;
              }
            },
          ),

          // Search Bar & Search icon (Always visible)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40.0,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: cs.outline, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 10.0),
                        Icon(Icons.search_rounded, color: cs.onSurfaceVariant, size: 18.0),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            style: TextStyle(fontSize: 13.0, color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Search for driver name or location.....',
                              hintStyle: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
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
              ],
            ),
          ),

          if (widget.showFilters) ...[

            // Filters row
            Container(
              height: 32.0,
              margin: const EdgeInsets.symmetric(vertical: 4.0),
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
                        ref.read(driversCategoryFilterProvider.notifier).state = item['id'] as String;
                      },
                      borderRadius: BorderRadius.circular(16.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: isSelected ? cs.primaryContainer : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16.0),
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
                              const SizedBox(width: 5.0),
                            ] else if (item['iconData'] != null) ...[
                              Icon(
                                item['iconData'] as IconData,
                                size: iconSize,
                                color: isSelected ? cs.primary : cs.onSurface,
                              ),
                              const SizedBox(width: 5.0),
                            ],
                            Text(
                              item['label'] as String,
                              style: TextStyle(
                                fontSize: 11.5,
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

          // Count Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${filteredServices.length} Drivers Available',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),

          // Cards list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: filteredServices.length,
              itemBuilder: (context, index) {
                final srv = filteredServices[index];
                return DriverCardWidget(
                  service: srv,
                  onTapCall: () async {
                    final url = Uri.parse('tel:${srv.phoneNumber}');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    }
                  },
                  onTapFavorite: () {
                    ref.read(driversServicesProvider.notifier).toggleFavorite(srv.id);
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
                        builder: (_) => DriverDetailsScreen(serviceId: srv.id),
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
