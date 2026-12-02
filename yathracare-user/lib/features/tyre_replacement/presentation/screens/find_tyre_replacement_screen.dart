import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/tyre_replacement/presentation/screens/tyre_replacement_details_screen.dart';
import 'package:yathra_care/features/tyre_replacement/presentation/widgets/tyre_service_card_widget.dart';
import 'package:yathra_care/features/tyre_replacement/providers/tyre_providers.dart';

import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

class FindTyreReplacementScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindTyreReplacementScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindTyreReplacementScreen> createState() =>
      _FindTyreReplacementScreenState();
}

class _FindTyreReplacementScreenState
    extends ConsumerState<FindTyreReplacementScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchController.text = ref.read(tyreSearchQueryProvider);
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
    final selectedAddress = ref.watch(selectedAddressProvider);
    final currentTab = ref.watch(currentTabProvider);

    final searchQuery = ref.watch(tyreSearchQueryProvider);
    final selectedFilter = ref.watch(tyreCategoryFilterProvider);
    final allServices = ref.watch(tyreServicesProvider);

    // Filter Logic
    final filteredServices = allServices.where((s) {
      final q = searchQuery.toLowerCase();
      final matchesSearch = searchQuery.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.servicesOffered.any((srv) => srv.toLowerCase().contains(q)) ||
          s.locationText.toLowerCase().contains(q);

      final matchesFilter = selectedFilter == 'All' ||
          (selectedFilter ==
              'Car') || // Under mock data we match all for simplicity, or we can filter
          (selectedFilter == 'Bike') ||
          (selectedFilter == 'Truck') ||
          (selectedFilter == 'Auto');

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
            title: 'Tyre Replacement & Repair',
            subtitle: 'Fast, reliable tyre services near you.',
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
                            onChanged: (val) => ref
                                .read(tyreSearchQueryProvider.notifier)
                                .state = val,
                            style:
                                TextStyle(fontSize: 14.0, color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Search for places, , shop name ....',
                              hintStyle: TextStyle(
                                  fontSize: 13.0, color: cs.onSurfaceVariant),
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
                              ref.read(tyreSearchQueryProvider.notifier).state =
                                  '';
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
                            {
                              'id': 'All',
                              'label': 'All',
                              'iconPath': null,
                              'iconData': null
                            },
                            {
                              'id': 'Car',
                              'label': 'Car',
                              'iconPath': AppIcons.tablerCar,
                              'iconData': null
                            },
                            {
                              'id': 'Bike',
                              'label': 'Bike',
                              'iconPath': AppIcons.bikeTowing,
                              'iconData': null
                            },
                            {
                              'id': 'Truck',
                              'label': 'Truck',
                              'iconPath': AppIcons.truck,
                              'iconData': null
                            },
                            {
                              'id': 'Auto',
                              'label': 'Auto',
                              'iconPath': null,
                              'iconData': Icons.electric_rickshaw_outlined
                            },
                          ];
                          final item = items[index];
                          final isSelected = selectedFilter == item['id'];
                          final id = item['id'] as String;

                          double iconW = 18.0;
                          double iconH = 18.0;
                          if (id == '24/7') {
                            iconW = 17.0;
                            iconH = 17.0;
                          } else if (id == 'Truck') {
                            iconW = 16.0;
                            iconH = 16.0;
                          } else if (id == 'Car') {
                            iconW = 18.0;
                            iconH = 18.0;
                          } else if (id == 'Auto') {
                            iconW = 20.0; iconH = 20.0;
                          } else if (id == 'Bike') {
                            iconW = 22.0; iconH = 22.0;
                          }

                          return InkWell(
                            onTap: () {
                              ref
                                  .read(tyreCategoryFilterProvider.notifier)
                                  .state = item['id'] as String;
                            },
                            borderRadius: BorderRadius.circular(10.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14.0, vertical: 8.0),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? cs.primaryContainer
                                    : cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10.0),
                                border: Border.all(
                                  color: isSelected ? cs.primary : cs.outline,
                                  width: isSelected ? 1.5 : 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  if (item['iconPath'] != null)
                                    AppAssetImage(
                                      path: item['iconPath'] as String,
                                      width: iconW,
                                      height: iconH,
                                      color:
                                          isSelected ? cs.primary : cs.onSurface,
                                    )
                                  else if (item['iconData'] != null)
                                    Icon(
                                      item['iconData'] as IconData,
                                      size: iconW,
                                      color:
                                          isSelected ? cs.primary : cs.onSurface,
                                    ),
                                  if (item['iconPath'] != null ||
                                      item['iconData'] != null)
                                    const SizedBox(width: 6.0),
                                  Text(
                                    item['label'] as String,
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color:
                                          isSelected ? cs.primary : cs.onSurface,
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

                  // Results Count
                  Text(
                    '${filteredServices.length} repair centre available',
                    style: TextStyle(
                      fontSize: 13.0,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16.0),

                  // List of cards / States
                  if (ref.watch(categoryBranchListProvider('tyre_repair')).isLoading && allServices.isEmpty)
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
                          'No repair centres match your search.',
                          style: TextStyle(
                              color: cs.onSurfaceVariant, fontSize: 13.0),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredServices.length,
                      itemBuilder: (context, index) {
                        final service = filteredServices[index];
                        return TyreServiceCardWidget(
                          service: service,
                          onTapCall: () => PhoneDialerUtil.launchDialer(context, service.phoneNumber),
                          onTapView: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    TyreReplacementDetailsScreen(
                                        service: service),
                              ),
                            );
                          },
                          onTapFavorite: () {
                            ref
                                .read(tyreServicesProvider.notifier)
                                .toggleFavorite(service.id);
                          },
                        );
                      },
                    ),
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
