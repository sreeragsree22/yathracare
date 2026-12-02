import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/accessories/presentation/screens/accessory_details_screen.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

import 'package:yathra_care/features/accessories/presentation/widgets/accessory_shop_card_widget.dart';
import 'package:yathra_care/features/accessories/providers/accessories_providers.dart';

class FindAccessoriesScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindAccessoriesScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindAccessoriesScreen> createState() => _FindAccessoriesScreenState();
}

class _FindAccessoriesScreenState extends ConsumerState<FindAccessoriesScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedAddress = ref.watch(selectedAddressProvider);
    final shops = ref.watch(accessoryShopsProvider);
    final currentTab = ref.watch(currentTabProvider);

    final filteredShops = shops.where((shop) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return shop.name.toLowerCase().contains(q) ||
          shop.locationText.toLowerCase().contains(q) ||
          shop.servicesOffered.any((s) => s.toLowerCase().contains(q));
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
              title: 'Vehicle Accessories',
              subtitle: 'Vehicle Accessories shops near you.',
              centerTitle: true,
              onBackPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 12.0),

            // Working Search Bar (Always visible)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                height: 48.0,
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
                        onChanged: (val) => setState(() => _searchQuery = val),
                        style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                        decoration: InputDecoration(
                          hintText: 'Search for places , , shop name ....',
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
            ),

            if (widget.showFilters) ...[
              const SizedBox(height: 14.0),
            ],

            // Item count header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${filteredShops.length} shops available',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10.0),

            // List of Accessory Shop Cards / States
            Expanded(
              child: (ref.watch(categoryBranchListProvider('accessories')).isLoading && shops.isEmpty)
                  ? Center(
                      child: CircularProgressIndicator(color: cs.primary),
                    )
                  : filteredShops.isEmpty
                      ? Center(
                          child: Text(
                            'No accessory shops found',
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemCount: filteredShops.length,
                          itemBuilder: (context, index) {
                            final shop = filteredShops[index];
                            return AccessoryShopCardWidget(
                              shop: shop,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AccessoryDetailsScreen(shop: shop),
                                  ),
                                );
                              },
                              onTapFavorite: () {
                                ref.read(accessoryShopsProvider.notifier).toggleFavorite(shop.id);
                              },
                              onTapCall: () => PhoneDialerUtil.launchDialer(context, shop.phoneNumber),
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
