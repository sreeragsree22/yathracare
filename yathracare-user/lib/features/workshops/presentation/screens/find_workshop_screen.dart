import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/home/presentation/widgets/workshop_card_widget.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/workshops/presentation/screens/workshop_details_screen.dart';

import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/workshops/providers/workshop_providers.dart';

class FindWorkshopScreen extends ConsumerStatefulWidget {
  final String? initialVehicleType;
  final bool showFilters;

  const FindWorkshopScreen({
    super.key,
    this.initialVehicleType,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindWorkshopScreen> createState() => _FindWorkshopScreenState();
}

class _FindWorkshopScreenState extends ConsumerState<FindWorkshopScreen> {
  late String _searchQuery;
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialVehicleType != null && widget.initialVehicleType!.isNotEmpty) {
        ref.read(selectedVehicleTypeFilterProvider.notifier).state = widget.initialVehicleType;
      }
    });
    _searchQuery = '';
    _searchController = TextEditingController(text: _searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allWorkshops = ref.watch(workshopListProvider);
    final selectedAddress = ref.watch(selectedAddressProvider);
    final selectedCategory = ref.watch(selectedCategoryFilterProvider);
    final selectedSort = ref.watch(selectedSortProvider);
    final currentTab = ref.watch(currentTabProvider);
    final categories = ref.watch(workshopCategoriesProvider);

    final selectedVehicleType = ref.watch(selectedVehicleTypeFilterProvider) ?? widget.initialVehicleType;

    // Dynamic filtering by category, vehicle type & search query
    final filteredWorkshops = allWorkshops.where((w) {
      final matchesCategory = selectedCategory == 'All' ||
          w.servicesOffered.toLowerCase().contains(selectedCategory.toLowerCase());
      final matchesVehicleType = selectedVehicleType == null ||
          selectedVehicleType.isEmpty ||
          selectedVehicleType == 'All' ||
          w.name.toLowerCase().contains(selectedVehicleType.toLowerCase()) ||
          w.servicesOffered.toLowerCase().contains(selectedVehicleType.toLowerCase());
      final q = _searchQuery.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          w.name.toLowerCase().contains(q) ||
          w.servicesOffered.toLowerCase().contains(q) ||
          w.locationText.toLowerCase().contains(q);
      return matchesCategory && matchesVehicleType && matchesSearch;
    }).toList();

    // Use actual branch items without fake multiplication
    final displayWorkshops = List<WorkshopModel>.from(filteredWorkshops);

    double parseDistance(String text) {
      final clean = text.replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(clean) ?? 0.0;
    }

    if (selectedSort == 'Nearest') {
      displayWorkshops.sort((a, b) => parseDistance(a.distanceText).compareTo(parseDistance(b.distanceText)));
    } else if (selectedSort == 'Top Rating') {
      displayWorkshops.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          LocationHeaderBar(
            locationText: selectedAddress,
            onTapLocation: () => SelectAddressBottomSheet.show(context),
          ),
          const SizedBox(height: 12.0),
          PageHeaderWithSubtitle(
            title: selectedVehicleType != null && selectedVehicleType.isNotEmpty
                ? '$selectedVehicleType Workshops'
                : 'Find Workshop',
            centerTitle: true,
          ),
          const SizedBox(height: 12.0),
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
                        const SizedBox(width: 10.0),
                        Icon(
                          Icons.search_rounded,
                          color: cs.onSurfaceVariant,
                          size: 18.0,
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                              });
                            },
                            style: TextStyle(
                              fontSize: 13.0,
                              color: cs.onSurface,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search for  Workshop Name , Area, Service ....',
                              hintStyle: TextStyle(
                                fontSize: 12.5,
                                color: cs.onSurfaceVariant,
                              ),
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
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(9.0),
                              bottomRight: Radius.circular(9.0),
                            ),
                          ),
                          child: Icon(
                            Icons.search_rounded,
                            color: cs.onPrimary,
                            size: 18.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14.0),

                  if (widget.showFilters) ...[
                    // Category Chips Bar
                    SizedBox(
                      height: 32.0,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8.0),
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final isSelected = selectedCategory == cat['id'];
                          final id = cat['id'] as String;

                          double iconW = 18.0;
                          double iconH = 18.0;
                          if (id == '24/7') {
                            iconW = 14.0; iconH = 14.0;
                          } else if (id == 'Truck') {
                            iconW = 14.0; iconH = 14.0;
                          } else if (id == 'Car') {
                            iconW = 15.0; iconH = 15.0;
                          } else if (id == 'Auto') {
                            iconW = 20.0; iconH = 20.0;
                          } else if (id == 'Bike') {
                            iconW = 22.0; iconH = 22.0;
                          }

                          return InkWell(
                            onTap: () {
                              ref.read(selectedCategoryFilterProvider.notifier).state =
                                  cat['id'] as String;
                            },
                            borderRadius: BorderRadius.circular(8.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                              decoration: BoxDecoration(
                                color: isSelected ? cs.primaryContainer : cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8.0),
                                border: Border.all(
                                  color: isSelected ? cs.primary : cs.outline,
                                  width: isSelected ? 1.2 : 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  if (cat['iconPath'] != null)
                                    AppAssetImage(
                                      path: cat['iconPath'] as String,
                                      width: iconW,
                                      height: iconH,
                                      color: isSelected ? cs.primary : cs.onSurface,
                                    )
                                  else if (cat['iconData'] != null)
                                    Icon(
                                      cat['iconData'] as IconData,
                                      size: iconW,
                                      color: isSelected ? cs.primary : cs.onSurface,
                                    ),
                                  if (cat['iconPath'] != null || cat['iconData'] != null)
                                    const SizedBox(width: 5.0),
                                  Text(
                                    cat['label'] as String,
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                      color: isSelected ? cs.primary : cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14.0),
                  ],

                  if (selectedVehicleType != null && selectedVehicleType.isNotEmpty) ...[
                    const SizedBox(height: 12.0),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(color: cs.primary, width: 1.0),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.directions_car_filled_outlined, size: 14.0, color: cs.primary),
                              const SizedBox(width: 6.0),
                              Text(
                                'Vehicle: $selectedVehicleType',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary,
                                ),
                              ),
                              const SizedBox(width: 6.0),
                              InkWell(
                                onTap: () {
                                  ref.read(selectedVehicleTypeFilterProvider.notifier).state = null;
                                },
                                child: Icon(Icons.close_rounded, size: 14.0, color: cs.primary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14.0),
                  // Count & Sort Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${displayWorkshops.length} Workshops Found',
                        style: TextStyle(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'Sort by : ',
                            style: TextStyle(
                              fontSize: 13.0,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedSort,
                              isDense: true,
                              dropdownColor: cs.surface,
                              icon: Icon(Icons.arrow_drop_down, color: cs.onSurfaceVariant),
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurfaceVariant,
                              ),
                              items: const [
                                DropdownMenuItem(value: 'Nearest', child: Text('Nearest')),
                                DropdownMenuItem(value: 'Top Rating', child: Text('Top Rating')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  ref.read(selectedSortProvider.notifier).state = val;
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6.0),
                  // Workshop List / States
                  if (ref.watch(categoryBranchListProvider('workshop')).isLoading && allWorkshops.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: CircularProgressIndicator(color: cs.primary),
                      ),
                    )
                  else if (displayWorkshops.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Text(
                          'No workshops found in your area.',
                          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.0),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: displayWorkshops.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                      itemBuilder: (context, index) {
                        final item = displayWorkshops[index];
                        return WorkshopCardWidget(
                          workshop: item,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WorkshopDetailsScreen(workshop: item),
                              ),
                            );
                          },
                          onCallTap: () => PhoneDialerUtil.launchDialer(context, item.phoneNumber),
                        );
                      },
                    ),
                  const SizedBox(height: 24.0),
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
