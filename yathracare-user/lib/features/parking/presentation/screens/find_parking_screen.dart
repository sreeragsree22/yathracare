import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/parking/presentation/screens/parking_details_screen.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

import 'package:yathra_care/features/parking/presentation/widgets/parking_spot_card_widget.dart';
import 'package:yathra_care/features/parking/providers/parking_providers.dart';

class FindParkingScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindParkingScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindParkingScreen> createState() => _FindParkingScreenState();
}

class _FindParkingScreenState extends ConsumerState<FindParkingScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);
    final spots = ref.watch(parkingSpotsProvider);
    final currentTab = ref.watch(currentTabProvider);

    final filteredSpots = spots.where((spot) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return spot.name.toLowerCase().contains(q) ||
          spot.locationText.toLowerCase().contains(q) ||
          spot.amenities.any((a) => a.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            LocationHeaderBar(
              locationText: selectedAddress,
              onTapLocation: () => SelectAddressBottomSheet.show(context),
            ),
            const SizedBox(height: 8.0),
            PageHeaderWithSubtitle(
              title: 'Vehicle Parking',
              subtitle: 'Find the best parking near you',
              centerTitle: true,
              onBackPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 12.0),

            // Working Search Bar (Always visible)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
                        onChanged: (val) => setState(() => _searchQuery = val),
                        style: TextStyle(fontSize: 13.0, color: cs.onSurface),
                        decoration: InputDecoration(
                          hintText: 'Search for places ....',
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
            const SizedBox(height: 14.0),

            // Item count header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${filteredSpots.length} slots available',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10.0),

            // List of Parking Spot Cards / States
            Expanded(
              child: (ref.watch(categoryBranchListProvider('parking')).isLoading && spots.isEmpty)
                  ? Center(
                      child: CircularProgressIndicator(color: cs.primary),
                    )
                  : filteredSpots.isEmpty
                      ? Center(
                          child: Text(
                            'No parking spots found',
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemCount: filteredSpots.length,
                          itemBuilder: (context, index) {
                            final spot = filteredSpots[index];
                            return ParkingSpotCardWidget(
                              spot: spot,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ParkingDetailsScreen(spot: spot),
                                  ),
                                );
                              },
                              onTapFavorite: () {
                                ref.read(parkingSpotsProvider.notifier).toggleFavorite(spot.id);
                              },
                              onTapCall: () => PhoneDialerUtil.launchDialer(context, spot.phoneNumber),
                              onTapDirections: () {},
                            );
                          },
                        ),
            ),
          ],
        ),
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
