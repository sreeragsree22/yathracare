import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/services/presentation/services_navigation_helper.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_icon_widget.dart';

import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/home/presentation/widgets/workshop_card_widget.dart';
import 'package:yathra_care/features/workshops/presentation/screens/workshop_details_screen.dart';
import 'package:yathra_care/features/rentals/presentation/screens/rental_details_screen.dart';
import 'package:yathra_care/features/rentals/presentation/widgets/rental_card_widget.dart';
import 'package:yathra_care/features/rentals/providers/rental_providers.dart';
import 'package:yathra_care/features/fuel/presentation/screens/fuel_station_details_screen.dart';
import 'package:yathra_care/features/fuel/presentation/widgets/fuel_station_card_widget.dart';
import 'package:yathra_care/features/fuel/providers/fuel_providers.dart';
import 'package:yathra_care/features/mechanics/presentation/screens/mechanic_profile_screen.dart';
import 'package:yathra_care/features/mechanics/presentation/widgets/mechanic_card_widget.dart';
import 'package:yathra_care/features/mechanics/providers/mechanic_providers.dart';
import 'package:yathra_care/features/ev_charging/presentation/screens/ev_charging_station_details_screen.dart';
import 'package:yathra_care/features/ev_charging/presentation/widgets/ev_charging_station_card_widget.dart';
import 'package:yathra_care/features/ev_charging/providers/ev_charging_providers.dart';

class ServicesScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const ServicesScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);

    final catalogServicesAsync = ref.watch(serviceCategoriesProvider);
    final List<ServiceCategoryModel> rawCatalogServices =
        catalogServicesAsync.valueOrNull ??
            ref.watch(allServicesCatalogProvider);
    final List<ServiceCategoryModel> catalogServices =
        ServiceCategoryOrdering.sortCategories(rawCatalogServices);
    final catalogRentals = ref.watch(rentalServicesProvider);
    final catalogDemos = ref.watch(demoServicesProvider);
    final recentlyViewedRecords = ref.watch(recentlyViewedProvider);

    final allServiceItems = catalogServices.map((e) => e.toMap()).toList();
    final rentalItems = catalogRentals.map((e) => e.toMap()).toList();
    final demoItems = catalogDemos.map((e) => e.toMap()).toList();

    bool matchesSearch(String title) {
      if (_searchQuery.isEmpty) return true;
      return title.toLowerCase().contains(_searchQuery.toLowerCase());
    }

    final filteredAllServices = allServiceItems
        .where((e) => matchesSearch(e['title'] as String))
        .toList();
    final filteredRentals =
        rentalItems.where((e) => matchesSearch(e['title'] as String)).toList();
    final filteredDemos =
        demoItems.where((e) => matchesSearch(e['title'] as String)).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          LocationHeaderBar(
            locationText: selectedAddress,
            onTapLocation: () => SelectAddressBottomSheet.show(context),
          ),
          const SizedBox(height: 12.0),
          PageHeaderWithSubtitle(
            title: 'All Services',
            subtitle: 'Find the right service for your vehicle , anytime, anywhere.',
            centerTitle: true,
            onBackPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                ref.read(currentTabProvider.notifier).state = 0;
              }
            },
          ),
          const SizedBox(height: 16.0),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                debugPrint(
                    '🔄 [ServicesScreen] Pull-to-refresh triggered for service categories');
                ref.invalidate(serviceCategoriesProvider);
                await ref.read(serviceCategoriesProvider.future);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  // Working Search Bar
                  Container(
                    height: 48.0,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: cs.outline, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12.0),
                        Icon(Icons.search_rounded,
                            color: cs.onSurfaceVariant, size: 20.0),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: TextField(
                            onChanged: (val) =>
                                setState(() => _searchQuery = val),
                            style:
                                TextStyle(fontSize: 14.0, color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Search',
                              hintStyle: TextStyle(
                                  fontSize: 13.0, color: cs.onSurfaceVariant),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                              filled: false,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 12.0),
                            ),
                          ),
                        ),
                        Container(
                          width: 48.0,
                          height: 48.0,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0552EB),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(9.0),
                              bottomRight: Radius.circular(9.0),
                            ),
                          ),
                          child: const Icon(Icons.search_rounded,
                              color: Colors.white, size: 22.0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24.0),

                  // 1. All Services Grid (4-column grid of 76x70 ellipse containers)
                  if (filteredAllServices.isNotEmpty) ...[
                    _buildEllipseServiceGrid(context, filteredAllServices),
                    const SizedBox(height: 24.0),
                  ],

                  // 2. Rentals Section
                  if (filteredRentals.isNotEmpty) ...[
                    _buildCategoryHeader(context, 'Rentals',
                        Icons.directions_car_rounded, const Color(0xFF00A82D)),
                    const SizedBox(height: 12.0),
                    _buildEllipseServiceGrid(context, filteredRentals),
                    const SizedBox(height: 24.0),
                  ],

                  // 3. Demo Videos Section
                  if (filteredDemos.isNotEmpty) ...[
                    _buildCategoryHeader(
                        context,
                        'Demo Videos',
                        Icons.play_arrow_rounded,
                        const Color(0xFF5856D6)),
                    const SizedBox(height: 12.0),
                    _buildEllipseServiceGrid(context, filteredDemos),
                    const SizedBox(height: 24.0),
                  ],

                  // 4. Recently Viewed Section (Dynamic API Data, Most Recent First)
                  if (recentlyViewedRecords.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recently Viewed',
                          style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface),
                        ),
                        TextButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Clear History'),
                                content: const Text('Are you sure you want to clear your recently viewed services?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('CANCEL'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      ref.read(recentlyViewedProvider.notifier).clearHistory();
                                    },
                                    child: const Text('CLEAR ALL', style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Text(
                            'Clear All',
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: cs.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    Column(
                      children: recentlyViewedRecords.map((record) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: _buildRecentlyViewedListingCard(context, ref, record),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12.0),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildPlaceholderIcon(String category) {
    IconData iconData = Icons.business_rounded;
    final cat = category.toLowerCase();
    if (cat.contains('workshop')) {
      iconData = Icons.build_circle_rounded;
    } else if (cat.contains('rental')) {
      iconData = Icons.directions_car_rounded;
    } else if (cat.contains('fuel')) {
      iconData = Icons.local_gas_station_rounded;
    } else if (cat.contains('mechanic')) {
      iconData = Icons.handyman_rounded;
    } else if (cat.contains('ev')) {
      iconData = Icons.ev_station_rounded;
    }
    return Container(
      color: Colors.grey.withValues(alpha: 0.15),
      alignment: Alignment.center,
      child: Icon(iconData, size: 32.0, color: Colors.grey[600]),
    );
  }

  Widget _buildRecentlyViewedListingCard(
    BuildContext context,
    WidgetRef ref,
    RecentlyViewedRecord record,
  ) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    // Check if matched in cached provider listings
    if (record.itemType == 'workshop') {
      final workshops = ref.watch(workshopsProvider);
      final match = workshops.where((w) => w.id == record.itemId).firstOrNull;
      if (match != null) {
        return WorkshopCardWidget(
          workshop: match,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WorkshopDetailsScreen(workshop: match),
              ),
            );
          },
          onCallTap: record.effectivePhone.isNotEmpty
              ? () => PhoneDialerUtil.launchDialer(context, record.effectivePhone)
              : () {},
        );
      }
    } else if (record.itemType == 'rental') {
      final rentalProviders = ref.watch(rentalProvidersProvider);
      final match = rentalProviders.where((p) => p.id == record.itemId).firstOrNull;
      if (match != null) {
        return RentalCardWidget(
          provider: match,
          onTapView: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RentalDetailsScreen(provider: match),
              ),
            );
          },
          onTapCall: () => PhoneDialerUtil.launchDialer(context, match.phoneNumber),
          onTapFavorite: () {
            ref.read(rentalProvidersProvider.notifier).toggleFavorite(match.id);
          },
        );
      }
    } else if (record.itemType == 'fuel') {
      final fuelStations = ref.watch(fuelStationsProvider);
      final match = fuelStations.where((s) => s.id == record.itemId).firstOrNull;
      if (match != null) {
        return FuelStationCardWidget(
          station: match,
          onTapDetails: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FuelStationDetailsScreen(station: match),
              ),
            );
          },
          onCallTap: record.effectivePhone.isNotEmpty
              ? () => PhoneDialerUtil.launchDialer(context, record.effectivePhone)
              : () {},
          onDirectionsTap: () {},
          onFavoriteTap: () {
            ref.read(fuelStationsProvider.notifier).toggleFavorite(match.id);
          },
        );
      }
    } else if (record.itemType == 'mechanic') {
      final mechanics = ref.watch(mechanicsProvider);
      final match = mechanics.where((m) => m.id == record.itemId).firstOrNull;
      if (match != null) {
        return MechanicCardWidget(
          mechanic: match,
          isHorizontal: false,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MechanicProfileScreen(mechanic: match),
              ),
            );
          },
          onCallTap: record.effectivePhone.isNotEmpty
              ? () => PhoneDialerUtil.launchDialer(context, record.effectivePhone)
              : () {},
          onFavoriteTap: () {
            ref.read(mechanicsProvider.notifier).toggleFavorite(match.id);
          },
        );
      }
    } else if (record.itemType == 'ev_charging') {
      final evStations = ref.watch(evChargingStationsProvider);
      final match = evStations.where((s) => s.id == record.itemId).firstOrNull;
      if (match != null) {
        return EvChargingStationCardWidget(
          station: match,
          onTapDetails: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EvChargingStationDetailsScreen(station: match),
              ),
            );
          },
          onCallTap: record.effectivePhone.isNotEmpty
              ? () => PhoneDialerUtil.launchDialer(context, record.effectivePhone)
              : () {},
          onDirectionsTap: () {},
          onFavoriteTap: () {
            ref.read(evChargingStationsProvider.notifier).toggleFavorite(match.id);
          },
        );
      }
    }

    // Direct dynamic Recently Viewed Service Card from API record
    return InkWell(
      onTap: () {
        ServicesNavigationHelper.navigateToCategory(
          context,
          id: record.effectiveCategory,
          title: record.effectiveTitle,
          slug: record.effectiveCategory,
        );
      },
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: cs.outline.withValues(alpha: 0.15),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 8.0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Thumbnail image with fallback
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: SizedBox(
                width: 72.0,
                height: 72.0,
                child: record.effectiveImage.isNotEmpty
                    ? Image.network(
                        record.effectiveImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _buildPlaceholderIcon(record.effectiveCategory),
                      )
                    : _buildPlaceholderIcon(record.effectiveCategory),
              ),
            ),
            const SizedBox(width: 12.0),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        child: Text(
                          record.effectiveCategory.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 14.0, color: Color(0xFFFFB300)),
                          const SizedBox(width: 2.0),
                          Text(
                            record.rating,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          if (record.reviews.isNotEmpty) ...[
                            const SizedBox(width: 2.0),
                            Text(
                              '(${record.reviews})',
                              style: TextStyle(
                                fontSize: 10.0,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    record.effectiveTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  if (record.effectiveLocation.isNotEmpty) ...[
                    const SizedBox(height: 3.0),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 12.0, color: cs.onSurfaceVariant),
                        const SizedBox(width: 3.0),
                        Expanded(
                          child: Text(
                            record.effectiveLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.0,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (record.effectivePhone.isNotEmpty) ...[
              const SizedBox(width: 8.0),
              InkWell(
                onTap: () => PhoneDialerUtil.launchDialer(context, record.effectivePhone),
                borderRadius: BorderRadius.circular(20.0),
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: const BoxDecoration(
                    color: Color(0xFF00A82D),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.call, size: 16.0, color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryHeader(
      BuildContext context, String title, IconData iconData, Color iconColor) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4.0),
          decoration: BoxDecoration(
            color: iconColor.withAlpha(30),
            borderRadius: BorderRadius.circular(6.0),
          ),
          child: Icon(iconData, size: 14.0, color: iconColor),
        ),
        const SizedBox(width: 8.0),
        Text(
          title,
          style: TextStyle(
              fontSize: 14.0, fontWeight: FontWeight.w700, color: cs.onSurface),
        ),
      ],
    );
  }

  Widget _buildEllipseServiceGrid(
      BuildContext context, List<Map<String, dynamic>> items) {
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final int crossAxisCount = width > 900
            ? 8
            : (width >= 600 ? 6 : 4);
        final double childAspectRatio = width >= 600 ? 0.85 : 0.65;
        final double crossAxisSpacing = width >= 600 ? 16.0 : 12.0;

        return GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: 16.0,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final item = items[index];

            return InkWell(
              onTap: () {
                debugPrint(
                    '👆 [ServicesScreen] User tapped category: id="${item['id']}", title="${item['title']}", type="${item['service_type'] ?? item['serviceType']}"');
                ServicesNavigationHelper.navigateToCategory(
                  context,
                  id: item['id'] as String? ?? '',
                  title: item['title'] as String? ?? '',
                  slug: item['slug'] as String? ?? '',
                  serviceType: (item['service_type'] as String?) ??
                      (item['serviceType'] as String?) ??
                      'branch',
                  isRental: item['isRental'] == true,
                  isDemo: item['isDemo'] == true,
                  showFilters: widget.showFilters,
                );
              },
              borderRadius: BorderRadius.circular(38.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76.0,
                    height: 70.0,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: const BorderRadius.all(
                          Radius.elliptical(38.0, 35.0)),
                      border: Border.all(
                          color: cs.outline.withAlpha(50), width: 0.8),
                    ),
                    child: Center(
                      child: CategoryIconWidget(
                        iconUrl: (item['icon_url'] as String?) ??
                            (item['iconUrl'] as String?),
                        fallbackAssetPath: item['imagePath'] as String?,
                        size: (item['iconSize'] as double?) ?? 48.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Text(
                    item['title'] as String,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

