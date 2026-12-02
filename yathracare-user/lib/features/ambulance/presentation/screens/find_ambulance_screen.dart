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
import 'package:yathra_care/features/ambulance/presentation/widgets/ambulance_service_card_widget.dart';
import 'package:yathra_care/features/ambulance/providers/ambulance_providers.dart';

import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

class FindAmbulanceScreen extends ConsumerStatefulWidget {
  final bool showFilters;

  const FindAmbulanceScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  ConsumerState<FindAmbulanceScreen> createState() => _FindAmbulanceScreenState();
}

class _FindAmbulanceScreenState extends ConsumerState<FindAmbulanceScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchController.text = ref.read(ambulanceSearchQueryProvider);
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

    final searchQuery = ref.watch(ambulanceSearchQueryProvider);
    final selectedFilter = ref.watch(ambulanceCategoryFilterProvider);
    final allServices = ref.watch(ambulanceServicesProvider);

    // Filter Logic
    final filteredServices = allServices.where((s) {
      final q = searchQuery.toLowerCase();
      final matchesSearch = searchQuery.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.servicesOffered.any((srv) => srv.toLowerCase().contains(q)) ||
          s.locationText.toLowerCase().contains(q);

      final matchesFilter = selectedFilter == 'All' ||
          (selectedFilter == 'ICU Ambulance' && s.servicesOffered.any((srv) => srv.toLowerCase().contains('icu'))) ||
          (selectedFilter == '24/7' && s.servicesOffered.any((srv) => srv.toLowerCase().contains('24/7'))) ||
          (selectedFilter == 'Advanced Life Support' && s.servicesOffered.any((srv) => srv.toLowerCase().contains('advanced') || srv.toLowerCase().contains('life')));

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
            title: 'Ambulance Service',
            subtitle: 'Connecting you to reliable ambulance services within minutes.',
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
                            onChanged: (val) => ref.read(ambulanceSearchQueryProvider.notifier).state = val,
                            style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Search for ambulance service.....',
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
                        itemCount: 4,
                        separatorBuilder: (_, __) => const SizedBox(width: 8.0),
                        itemBuilder: (context, index) {
                          final items = [
                            {'id': 'All', 'label': 'All', 'iconPath': null},
                            {'id': 'ICU Ambulance', 'label': 'ICU Ambulance', 'iconPath': AppIcons.ambulance},
                            {'id': '24/7', 'label': '24/7 Service', 'iconPath': AppIcons.fullTime},
                            {'id': 'Advanced Life Support', 'label': 'Advanced Life Support', 'iconPath': AppIcons.advanceheart},
                          ];
                          final item = items[index];
                          final isSelected = selectedFilter == item['id'];

                          final id = item['id'] as String;
                          double iconW = 18.0;
                          double iconH = 18.0;
                          if (id == 'ICU Ambulance') {
                            iconW = 26.0;
                            iconH = 26.0;
                          } else if (id == '24/7') {
                            iconW = 18.0;
                            iconH = 18.0;
                          } else if (id == 'Advanced Life Support') {
                            iconW = 19.0;
                            iconH = 19.0;
                          }

                          return InkWell(
                            onTap: () {
                              ref.read(ambulanceCategoryFilterProvider.notifier).state = item['id'] as String;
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

                  // Results count
                  Text(
                    '${filteredServices.length} ambulance service available',
                    style: TextStyle(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  // List of Cards / States
                  if (ref.watch(categoryBranchListProvider('ambulance')).isLoading && allServices.isEmpty)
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
                          'No ambulance services match your search.',
                          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.0),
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
                        return AmbulanceServiceCardWidget(
                          service: service,
                          onTapCall: () => PhoneDialerUtil.launchDialer(context, service.phoneNumber),
                          onTapChat: () {},
                          onTapFavorite: () {
                            ref.read(ambulanceServicesProvider.notifier).toggleFavorite(service.id);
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
