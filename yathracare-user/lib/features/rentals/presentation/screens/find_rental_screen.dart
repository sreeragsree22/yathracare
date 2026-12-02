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
import 'package:yathra_care/features/rentals/presentation/screens/rental_details_screen.dart';
import 'package:yathra_care/features/rentals/presentation/widgets/rental_card_widget.dart';
import 'package:yathra_care/features/rentals/providers/rental_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';

class FindRentalScreen extends ConsumerStatefulWidget {
  final String initialVehicleType;
  final bool showFilters;

  const FindRentalScreen({
    super.key,
    this.initialVehicleType = 'All',
    this.showFilters = true,
  });

  @override
  ConsumerState<FindRentalScreen> createState() => _FindRentalScreenState();
}

class _FindRentalScreenState extends ConsumerState<FindRentalScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initial = (widget.initialVehicleType.toLowerCase() == 'rental' ||
              widget.initialVehicleType.toLowerCase() == 'rentals')
          ? 'All'
          : widget.initialVehicleType;
      ref.read(rentalCategoryFilterProvider.notifier).state = initial;
      _searchController.text = ref.read(rentalSearchQueryProvider);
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

    final searchQuery = ref.watch(rentalSearchQueryProvider);
    final selectedFilter = ref.watch(rentalCategoryFilterProvider);
    final rentalAsync = ref.watch(rentalBranchListProvider);

    // Parse API-provided rental branches mapped with category-specific vehicle types
    final apiBranches = rentalAsync.valueOrNull?.items ?? const [];
    final eligibleBranches = apiBranches
        .where((b) => b.isEligibleForRentalFilter(selectedFilter))
        .toList();
    final allProviders = eligibleBranches
        .map((p) => p.toRentalProviderModel(activeFilter: selectedFilter))
        .toList();

    // Query Search Filter
    final filteredProviders = allProviders.where((p) {
      if (searchQuery.isEmpty) return true;
      final q = searchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.locationText.toLowerCase().contains(q) ||
          p.vehicleTypesAvailable.any((t) => t.toLowerCase().contains(q));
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
            title: 'Car & Bike Rental',
            subtitle: 'Rent reliable cars and bikes near you',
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
                            onChanged: (val) => ref.read(rentalSearchQueryProvider.notifier).state = val,
                            style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Search',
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
                  const SizedBox(height: 16.0),

                  if (widget.showFilters) ...[

                    // Filter Chips
                    SizedBox(
                      height: 32.0,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        separatorBuilder: (_, __) => const SizedBox(width: 8.0),
                        itemBuilder: (context, index) {
                          final items = [
                            {'id': 'All', 'label': 'All', 'iconPath': null},
                            {'id': 'Car', 'label': 'Car', 'iconPath': AppIcons.tablerCar},
                            {'id': 'Bike', 'label': 'Bike', 'iconPath': AppIcons.bikeTowing},
                          ];
                          final item = items[index];
                          final isSelected = selectedFilter == item['id'];
                          final id = item['id'] as String;

                          double iconW = 18.0;
                          double iconH = 18.0;
                          if (id == '24/7') {
                            iconW = 17.0; iconH = 17.0;
                          } else if (id == 'Truck') {
                            iconW = 16.0; iconH = 16.0;
                          } else if (id == 'Car') {
                            iconW = 18.0; iconH = 18.0;
                          } else if (id == 'Auto') {
                            iconW = 20.0; iconH = 20.0;
                          } else if (id == 'Bike') {
                            iconW = 22.0; iconH = 22.0;
                          }

                          return InkWell(
                            onTap: () {
                              ref.read(rentalCategoryFilterProvider.notifier).state = item['id'] as String;
                            },
                            borderRadius: BorderRadius.circular(10.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                              decoration: BoxDecoration(
                                color: isSelected ? cs.primaryContainer : cs.surfaceContainerHighest,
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
                                      color: isSelected ? cs.primary : cs.onSurface,
                                    ),
                                  if (item['iconPath'] != null)
                                    const SizedBox(width: 6.0),
                                  Text(
                                    item['label'] as String,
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
                    const SizedBox(height: 16.0),
                  ],

                  // List of Cards / States
                  if (rentalAsync.isLoading)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: CircularProgressIndicator(color: cs.primary),
                      ),
                    )
                  else if (rentalAsync.hasError && !rentalAsync.hasValue)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Column(
                          children: [
                            Icon(Icons.error_outline_rounded,
                                size: 36.0, color: cs.error),
                            const SizedBox(height: 8.0),
                            Text(
                              'Failed to load rentals',
                              style: TextStyle(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  ref.refresh(rentalBranchListProvider),
                              icon: const Icon(Icons.refresh, size: 16.0),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    // Results count
                    Text(
                      '${filteredProviders.length} rentals available',
                      style: TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12.0),

                    if (filteredProviders.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40.0),
                          child: Text(
                            'No rentals match your search.',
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
                        itemCount: filteredProviders.length,
                        itemBuilder: (context, index) {
                          final provider = filteredProviders[index];
                          return RentalCardWidget(
                            provider: provider,
                            onTapCall: () => PhoneDialerUtil.launchDialer(context, provider.phoneNumber),
                            onTapFavorite: () {
                              ref.read(wishlistProvider.notifier).toggleFavorite(
                                  WishlistItemModel.fromRental(provider));
                              ref
                                  .read(rentalProvidersProvider.notifier)
                                  .toggleFavorite(provider.id);
                            },
                            onTapView: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RentalDetailsScreen(
                                    provider: provider,
                                    selectedVehicleCategory: selectedFilter,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                  ],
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
