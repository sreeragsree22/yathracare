import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/pollution_check/presentation/screens/pollution_check_details_screen.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/pollution_check/presentation/widgets/pollution_check_card_widget.dart';
import 'package:yathra_care/features/pollution_check/providers/pollution_check_providers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';

class FindPollutionCheckScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindPollutionCheckScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindPollutionCheckScreen> createState() => _FindPollutionCheckScreenState();
}

class _FindPollutionCheckScreenState extends ConsumerState<FindPollutionCheckScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(pollutionCheckSearchQueryProvider.notifier).state = '';
      ref.read(pollutionCheckCategoryFilterProvider.notifier).state = 'All';
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    ref.read(pollutionCheckSearchQueryProvider.notifier).state = val;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);
    final searchQuery = ref.watch(pollutionCheckSearchQueryProvider);
    final selectedFilter = ref.watch(pollutionCheckCategoryFilterProvider);
    final services = ref.watch(pollutionCheckServicesProvider);

    // Apply filtering
    final filteredServices = services.where((srv) {
      final matchesSearch = srv.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          srv.locationText.toLowerCase().contains(searchQuery.toLowerCase()) ||
          srv.servicesOffered.any((s) => s.toLowerCase().contains(searchQuery.toLowerCase()));

      if (selectedFilter == 'All') return matchesSearch;
      return matchesSearch;
    }).toList();

    // Category chips list with caravan.svg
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
            title: 'Pollution Check',
            subtitle: 'Get your pollution check done quickly',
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
                    height: 44.0,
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
                            style: TextStyle(fontSize: 13.5, color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Search for Pollution Check centre.....',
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
                        InkWell(
                          onTap: () => _onSearchChanged(_searchController.text),
                          child: Container(
                            width: 40.0,
                            height: 40.0,
                            decoration: const BoxDecoration(
                              color: Color(0xFF0552EB),
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(9.0),
                                bottomRight: Radius.circular(9.0),
                              ),
                            ),
                            child: const Icon(Icons.search_rounded, color: Colors.white, size: 20.0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),



          // Count Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${filteredServices.length} pollution check centre available',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),

          // Cards list / States
          Expanded(
            child: (ref.watch(categoryBranchListProvider('pollution_check')).isLoading && services.isEmpty)
                ? Center(
                    child: CircularProgressIndicator(color: cs.primary),
                  )
                : filteredServices.isEmpty
                    ? Center(
                        child: Text(
                          'No pollution check centres match your criteria.',
                          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.0),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: filteredServices.length,
                        itemBuilder: (context, index) {
                          final srv = filteredServices[index];
                          return PollutionCheckCardWidget(
                            service: srv,
                            onTapCall: () => PhoneDialerUtil.launchDialer(context, srv.phoneNumber),
                            onTapFavorite: () {
                              ref.read(pollutionCheckServicesProvider.notifier).toggleFavorite(srv.id);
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
                                  builder: (_) => PollutionCheckDetailsScreen(serviceId: srv.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: ref.watch(currentTabProvider),
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          Navigator.pop(context);
        },
        onTapSos: () {},
      ),
    );
  }
}
