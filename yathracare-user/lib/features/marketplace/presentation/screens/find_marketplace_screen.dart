import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/marketplace/presentation/screens/marketplace_details_screen.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/marketplace/presentation/widgets/marketplace_card_widget.dart';
import 'package:yathra_care/features/marketplace/providers/marketplace_providers.dart';

class FindMarketplaceScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindMarketplaceScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindMarketplaceScreen> createState() => _FindMarketplaceScreenState();
}

class _FindMarketplaceScreenState extends ConsumerState<FindMarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchController.text = ref.read(marketplaceSearchQueryProvider);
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

    final searchQuery = ref.watch(marketplaceSearchQueryProvider);
    final selectedFilter = ref.watch(marketplaceCategoryFilterProvider);
    final allItems = ref.watch(marketplaceItemsProvider);

    // Filter Logic
    final filteredItems = allItems.where((p) {
      final q = searchQuery.toLowerCase();
      final matchesSearch = searchQuery.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.locationText.toLowerCase().contains(q);

      final matchesFilter = selectedFilter == 'All' ||
          (selectedFilter == 'Car' &&
              p.vehicleTypesAvailable.any((type) =>
                  type.toLowerCase().contains('hatchback') ||
                  type.toLowerCase().contains('sedan') ||
                  type.toLowerCase().contains('suv') ||
                  type.toLowerCase().contains('car'))) ||
          (selectedFilter == 'Bike' &&
              p.vehicleTypesAvailable.any((type) =>
                  type.toLowerCase().contains('bike') ||
                  type.toLowerCase().contains('scooter') ||
                  type.toLowerCase().contains('cruiser') ||
                  type.toLowerCase().contains('commuter'))) ||
          (selectedFilter == 'Caravan' &&
              p.vehicleTypesAvailable.any((type) => type.toLowerCase().contains('caravan')));

      return matchesSearch && matchesFilter;
    }).toList();

    final filterCategories = [
      {'id': 'All', 'label': 'All', 'iconPath': null},
      {'id': 'Car', 'label': 'Car', 'iconPath': AppIcons.tablerCar},
      {'id': 'Bike', 'label': 'Bike', 'iconPath': AppIcons.bikeTowing},
      {'id': 'Caravan', 'label': 'Caravan', 'iconPath': AppIcons.caravan},
    ];

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LocationHeaderBar(
              locationText: selectedAddress,
              onTapLocation: () => SelectAddressBottomSheet.show(context),
            ),
            PageHeaderWithSubtitle(
              title: 'Market Place',
              subtitle: 'Buy or Sell Vehicles, All in One Place',
              centerTitle: true,
              onBackPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  ref.read(currentTabProvider.notifier).state = 0;
                }
              },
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
                          const SizedBox(width: 12.0),
                          Icon(Icons.search_rounded, color: cs.onSurfaceVariant, size: 18.0),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) =>
                                  ref.read(marketplaceSearchQueryProvider.notifier).state = val,
                              style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                              decoration: InputDecoration(
                                hintText: 'Search for shop name or location.....',
                                hintStyle:
                                    TextStyle(fontSize: 13.0, color: cs.onSurfaceVariant),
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

                    // Filter Chips (All, Car, Bike, Caravan...)
                    SizedBox(
                      height: 40.0,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: filterCategories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8.0),
                        itemBuilder: (context, index) {
                          final item = filterCategories[index];
                          final id = item['id'] as String;
                          final label = item['label'] as String;
                          final iconPath = item['iconPath'];
                          final isSelected = selectedFilter == id;

                          return InkWell(
                            onTap: () {
                              ref.read(marketplaceCategoryFilterProvider.notifier).state = id;
                            },
                            borderRadius: BorderRadius.circular(20.0),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF0552EB) : cs.surface,
                                borderRadius: BorderRadius.circular(20.0),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF0552EB)
                                      : const Color(0xFFD0D0D0),
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (iconPath != null) ...[
                                    SvgPicture.asset(
                                      iconPath,
                                      width: 16.0,
                                      height: 16.0,
                                      colorFilter: ColorFilter.mode(
                                        isSelected ? Colors.white : cs.onSurface,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    const SizedBox(width: 6.0),
                                  ],
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 12.0,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                      color: isSelected ? Colors.white : cs.onSurface,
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

                    // X places Available header
                    Text(
                      '${filteredItems.length} places Available',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12.0),

                    // Marketplace Cards List / States
                    if (ref.watch(categoryBranchListProvider('market_place')).isLoading && allItems.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Center(
                          child: CircularProgressIndicator(color: cs.primary),
                        ),
                      )
                    else if (filteredItems.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Center(
                          child: Text(
                            'No marketplace items found',
                            style: TextStyle(
                              fontSize: 14.0,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14.0),
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          return MarketplaceCardWidget(
                            item: item,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MarketplaceDetailsScreen(item: item),
                                ),
                              );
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
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        },
        onTapSos: () {},
      ),
    );
  }
}
