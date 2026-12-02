import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/mechanics/presentation/screens/mechanic_profile_screen.dart';
import 'package:yathra_care/features/mechanics/presentation/widgets/mechanic_card_widget.dart';
import 'package:yathra_care/features/mechanics/providers/mechanic_providers.dart';

import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';

class FindMechanicScreen extends ConsumerStatefulWidget {
  final String? initialVehicleType;
  final bool showFilters;

  const FindMechanicScreen({
    super.key,
    this.initialVehicleType,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindMechanicScreen> createState() => _FindMechanicScreenState();
}

class _FindMechanicScreenState extends ConsumerState<FindMechanicScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialVehicleType != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedVehicleTypeFilterProvider.notifier).state = widget.initialVehicleType;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allMechanics = ref.watch(mechanicsProvider);
    final selectedAddress = ref.watch(selectedAddressProvider);
    final selectedCategory = ref.watch(selectedMechanicCategoryFilterProvider);
    final selectedSort = ref.watch(selectedMechanicSortProvider);
    final selectedVehicleFilter = ref.watch(selectedVehicleTypeFilterProvider);
    final currentTab = ref.watch(currentTabProvider);

    final categories = ref.watch(mechanicCategoriesProvider);

    // Dynamic filtering by category, vehicle type filter & search query
    final filteredMechanics = allMechanics.where((m) {
      final matchesCategory = selectedCategory == 'All' ||
          m.specialization.toLowerCase().contains(selectedCategory.toLowerCase()) ||
          m.skillsList.any((s) => s.toLowerCase().contains(selectedCategory.toLowerCase()));

      final matchesVehicle = selectedVehicleFilter == null ||
          selectedVehicleFilter.isEmpty ||
          selectedVehicleFilter == 'All' ||
          true;

      final q = _searchQuery.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          m.name.toLowerCase().contains(q) ||
          m.specialization.toLowerCase().contains(q) ||
          m.skillsList.any((s) => s.toLowerCase().contains(q));

      return matchesCategory && matchesVehicle && matchesSearch;
    }).toList();

    // Multiply mechanics for demonstration list
    final displayMechanics = [
      ...filteredMechanics,
      ...filteredMechanics.map((m) => m.copyWith(id: '${m.id}_2', isAvailable: !m.isAvailable)),
      ...filteredMechanics.map((m) => m.copyWith(id: '${m.id}_3')),
    ];

    double parseDistance(String text) {
      final clean = text.replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(clean) ?? 0.0;
    }

    if (selectedSort == 'Nearest') {
      displayMechanics.sort((a, b) => parseDistance(a.distanceText).compareTo(parseDistance(b.distanceText)));
    } else if (selectedSort == 'Top Rating') {
      displayMechanics.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (selectedSort == 'Experience') {
      displayMechanics.sort((a, b) => b.experienceYears.compareTo(a.experienceYears));
    }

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
            title: 'Find Mechanic',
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
                              hintText: 'Search for  Mechanic Name , Skills, Service ....',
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
                              ref.read(selectedMechanicCategoryFilterProvider.notifier).state =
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

                  // Count & Sort Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${displayMechanics.length} Mechanics Found',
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
                                DropdownMenuItem(value: 'Experience', child: Text('Experience')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  ref.read(selectedMechanicSortProvider.notifier).state = val;
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6.0),

                  // Mechanic List
                  ListView.separated(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayMechanics.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14.0),
                    itemBuilder: (context, index) {
                      final item = displayMechanics[index];
                      return MechanicCardWidget(
                        mechanic: item,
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
