import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/core/widgets/search_bar_widget.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/ev_charging/presentation/screens/ev_charging_station_details_screen.dart';
import 'package:yathra_care/features/ev_charging/presentation/widgets/ev_charging_station_card_widget.dart';
import 'package:yathra_care/features/ev_charging/providers/ev_charging_providers.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';

class FindEvChargingScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindEvChargingScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindEvChargingScreen> createState() =>
      _FindEvChargingScreenState();
}

class _FindEvChargingScreenState
    extends ConsumerState<FindEvChargingScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);
    final stationsList = ref.watch(evChargingStationsProvider);
    final currentTab = ref.watch(currentTabProvider);

    final filteredStations = stationsList.where((s) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return s.name.toLowerCase().contains(q) ||
          s.locationText.toLowerCase().contains(q) ||
          s.fullAddress.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          // Location Header Bar
          LocationHeaderBar(
            locationText: selectedAddress,
            onTapLocation: () => SelectAddressBottomSheet.show(context),
          ),

          // Header with Back Button
          PageHeaderWithSubtitle(
            title: 'EV Charging Station',
            subtitle: 'Find the best Charging station near you',
            centerTitle: true,
            onBackPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                ref.read(currentTabProvider.notifier).state = 0;
              }
            },
          ),

          Expanded(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar Widget (Always visible)
                  SearchBarWidget(
                    hintText: 'Search for Station, area or location',
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                  ),
                  const SizedBox(height: 14.0),

                  // Map Preview Image Banner
                  Container(
                    width: double.infinity,
                    height: 140.0,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.0),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/service_location.png'),
                        fit: BoxFit.cover,
                      ),
                      border: Border.all(color: cs.outline, width: 0.8),
                    ),
                    child: Stack(
                      children: [
                        // Top Right Current Location Target Icon
                        Positioned(
                          top: 10.0,
                          right: 10.0,
                          child: InkWell(
                            onTap: () {},
                            child: Container(
                              padding: const EdgeInsets.all(7.0),
                              decoration: BoxDecoration(
                                color: cs.surface,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: cs.outline, width: 0.6),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4.0,
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.my_location_rounded,
                                color: cs.primary,
                                size: 18.0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10.0),

                  // View Full Map Button Below Map
                  SizedBox(
                    width: double.infinity,
                    height: 44.0,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: Icon(
                        Icons.map_outlined,
                        color: cs.primary,
                        size: 18.0,
                      ),
                      label: Text(
                        'View Full Map',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                            color: cs.primary.withAlpha(150), width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10.0),

                  // Charging Stations List / States
                  if (ref.watch(categoryBranchListProvider('ev_charging')).isLoading && stationsList.isEmpty)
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
                          'No EV charging stations found in your area.',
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
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 14.0),
                      itemBuilder: (context, index) {
                        final item = filteredStations[index];
                        return EvChargingStationCardWidget(
                          station: item,
                          onTapDetails: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    EvChargingStationDetailsScreen(
                                        station: item),
                              ),
                            );
                          },
                          onCallTap: () => PhoneDialerUtil.launchDialer(context, item.phoneNumber),
                          onDirectionsTap: () {},
                          onFavoriteTap: () {
                            ref
                                .read(evChargingStationsProvider.notifier)
                                .toggleFavorite(item.id);
                          },
                        );
                      },
                    ),
                  const SizedBox(height: 16.0),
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
          Navigator.popUntil(context, (route) => route.isFirst);
        },
      ),
    );
  }
}
