import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/widgets/location_header_bar.dart';
import 'package:yathra_care/core/widgets/vehicle_item_widget.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/select_address_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/mechanics/presentation/screens/find_mechanic_screen.dart';
import 'package:yathra_care/features/workshops/presentation/screens/find_workshop_screen.dart';

import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';

class VehicleSelectionScreen extends ConsumerWidget {
  final String targetFeature; // 'workshop' or 'mechanic'

  const VehicleSelectionScreen({super.key, this.targetFeature = 'workshop'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(vehiclesProvider);
    final selectedAddress = ref.watch(selectedAddressProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          LocationHeaderBar(
            locationText: selectedAddress,
            onTapLocation: () => SelectAddressBottomSheet.show(context),
          ),
          const SizedBox(height: 12.0),
          const PageHeaderWithSubtitle(
            title: 'Vehicle Type',
            subtitle: 'Select which type of vehicle you want to repair',
            centerTitle: true,
          ),
          const SizedBox(height: 16.0),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  const SizedBox(height: 24.0),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: vehicles.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10.0,
                      mainAxisSpacing: 18.0,
                      childAspectRatio: 0.70,
                    ),
                    itemBuilder: (context, index) {
                      final item = vehicles[index];
                      return VehicleItemWidget(
                        title: item.title,
                        iconPath: item.iconPath,
                        onTap: () {
                          if (targetFeature == 'workshop') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FindWorkshopScreen(
                                  initialVehicleType: item.title,
                                ),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FindMechanicScreen(
                                  initialVehicleType: item.title,
                                ),
                              ),
                            );
                          }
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
    );
  }
}
