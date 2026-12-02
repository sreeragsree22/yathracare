import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/fuel/presentation/screens/fuel_station_details_screen.dart';
import 'package:yathra_care/features/fuel/presentation/widgets/fuel_station_card_widget.dart';
import 'package:yathra_care/features/fuel/providers/fuel_providers.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

class FindFuelStationScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindFuelStationScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindFuelStationScreen> createState() => _FindFuelStationScreenState();
}

class _FindFuelStationScreenState extends ConsumerState<FindFuelStationScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);
    final fuelStations = ref.watch(fuelStationsProvider);
    final selectedFuelType = ref.watch(selectedFuelTypeFilterProvider);
    final currentTab = ref.watch(currentTabProvider);

    final fuelTypes = [
      {'id': 'Petrol', 'label': 'Petrol', 'icon': Icons.local_gas_station_rounded},
      {'id': 'Diesel', 'label': 'Diesel', 'icon': Icons.local_gas_station_outlined},
      {'id': 'EV', 'label': 'EV', 'icon': Icons.bolt_rounded},
      {'id': 'CNG', 'label': 'CNG', 'icon': Icons.eco_rounded},
    ];

    final filteredStations = fuelStations.where((s) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.locationText.toLowerCase().contains(q);
      return matchesSearch;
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
            title: 'Fuel Station',
            subtitle: 'Find the best fuel station near you',
            centerTitle: true,
          ),
          const SizedBox(height: 14.0),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar Input (Always visible)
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
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                              });
                            },
                            style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Search for Station, area or location',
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
                  const SizedBox(height: 14.0),

                  if (widget.showFilters) ...[
                    // Fuel Type Filter Chips Bar
                    SizedBox(
                      height: 40.0,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: fuelTypes.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8.0),
                        itemBuilder: (context, index) {
                          final ft = fuelTypes[index];
                          final isSelected = selectedFuelType == ft['id'];
                          return InkWell(
                            onTap: () {
                              ref.read(selectedFuelTypeFilterProvider.notifier).state =
                                  ft['id'] as String;
                            },
                            borderRadius: BorderRadius.circular(20.0),
                            child: Builder(
                              builder: (context) {
                                Color iconColor = cs.onSurface;
                                if (ft['id'] == 'Diesel' || ft['id'] == 'CNG') {
                                  iconColor = const Color(0xFF06800B);
                                } else if (ft['id'] == 'EV') {
                                  iconColor = const Color(0xFF0552EB);
                                } else if (isSelected) {
                                  iconColor = cs.primary;
                                }

                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                  decoration: BoxDecoration(
                                    color: isSelected ? const Color(0xFFE5F0FF) : cs.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(20.0),
                                    border: Border.all(
                                      color: isSelected ? cs.primary : cs.outline,
                                      width: isSelected ? 1.5 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        ft['icon'] as IconData,
                                        size: 23.0,
                                        color: iconColor,
                                      ),
                                      const SizedBox(width: 6.0),
                                      Text(
                                        ft['label'] as String,
                                        style: TextStyle(
                                          fontSize: 13.0,
                                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                          color: isSelected ? cs.primary : cs.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16.0),
                  ],

                  // Mini Map Container Section
                  Container(
                    height: 110.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD6E4F0),
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: cs.outline, width: 0.8),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.map_rounded, size: 36.0, color: cs.primary.withAlpha(150)),
                          const SizedBox(height: 4.0),
                          Text(
                            'Interactive Map Preview',
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10.0),

                  // View Full Map Button (Placed BELOW the Map section as requested)
                  SizedBox(
                    width: double.infinity,
                    height: 40.0,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        backgroundColor: cs.surfaceContainerHighest,
                        side: BorderSide(color: cs.primary, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      icon: Icon(Icons.map_outlined, size: 18.0, color: cs.primary),
                      label: Text(
                        'View Full Map',
                        style: TextStyle(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  // Fuel Stations List / States
                  if (ref.watch(categoryBranchListProvider('fuel')).isLoading && fuelStations.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: CircularProgressIndicator(color: cs.primary),
                      ),
                    )
                  else if (filteredStations.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Text(
                          'No fuel stations found in your area.',
                          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.0),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredStations.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14.0),
                      itemBuilder: (context, index) {
                        final item = filteredStations[index];
                        return FuelStationCardWidget(
                          station: item,
                          onTapDetails: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FuelStationDetailsScreen(station: item),
                              ),
                            );
                          },
                          onCallTap: () => PhoneDialerUtil.launchDialer(context, item.phoneNumber),
                          onDirectionsTap: () {},
                          onFavoriteTap: () {
                            ref.read(fuelStationsProvider.notifier).toggleFavorite(item.id);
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
