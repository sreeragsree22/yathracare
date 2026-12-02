import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/presentation/widgets/home_workshops_section.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';

class WorkshopsSectionScreen extends ConsumerWidget {
  final bool showFilters;

  const WorkshopsSectionScreen({
    super.key,
    this.showFilters = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedAddress = ref.watch(selectedAddressProvider);
    final currentTab = ref.watch(currentTabProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(
        children: [
          LocationHeaderBar(
            locationText: selectedAddress,
            onTapLocation: () => SelectAddressBottomSheet.show(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: HomeWorkshopsSection(showFilters: showFilters),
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
