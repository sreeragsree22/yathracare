import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/search_bar_widget.dart';
import 'package:yathra_care/core/widgets/vehicle_item_widget.dart';
import 'package:yathra_care/features/home/presentation/widgets/workshop_card_widget.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/vehicles/presentation/screens/vehicle_selection_screen.dart';
import 'package:yathra_care/features/workshops/presentation/screens/find_workshop_screen.dart';
import 'package:yathra_care/features/workshops/presentation/screens/workshop_details_screen.dart';
import 'package:yathra_care/features/workshops/providers/workshop_providers.dart';

class HomeWorkshopsSection extends ConsumerWidget {
  final bool showFilters;

  const HomeWorkshopsSection({
    super.key,
    this.showFilters = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final vehicles = ref.watch(vehiclesProvider);
    final workshops = ref.watch(workshopsProvider);

    const servicesOffered = [
      {'name': 'AC Repair', 'icon': AppIcons.acIcon},
      {'name': 'Engine Repair', 'icon': AppIcons.engine},
      {'name': 'Tyre Service', 'icon': AppIcons.tyre},
      {'name': 'Battery Service', 'icon': AppIcons.battery},
      {'name': 'Electrical', 'icon': AppIcons.electrical},
    ];

    final sectionHeadingStyle = TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8.0),

        // App Bar Header (Workshops)
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back, color: cs.onSurface),
              onPressed: () => Navigator.pop(context),
            ),
            Expanded(
              child: Text(
                'Workshops',
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 48.0),
          ],
        ),

        const SizedBox(height: 10.0),

        // Search Bar Trigger
        SearchBarWidget(
          readOnly: true,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FindWorkshopScreen(showFilters: showFilters),
              ),
            );
          },
        ),

        const SizedBox(height: 14.0),

        // Vehicle Type Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Vehicle Type',
              style: sectionHeadingStyle,
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const VehicleSelectionScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(20.0),
              child: Container(
                width: 30.0,
                height: 30.0,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.outline, width: 0.8),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16.0,
                  color: cs.onSurface,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10.0),

        // Vehicle Type Grid
        GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: vehicles.take(8).length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10.0,
            mainAxisSpacing: 10.0,
            childAspectRatio: 0.76,
          ),
          itemBuilder: (context, index) {
            final item = vehicles[index];
            return VehicleItemWidget(
              title: item.title,
              iconPath: item.iconPath,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FindWorkshopScreen(
                      initialVehicleType: item.title,
                      showFilters: showFilters,
                    ),
                  ),
                );
              },
            );
          },
        ),

        const SizedBox(height: 14.0),

        // Services Offered Header
        Text(
          'Services Offered',
          style: sectionHeadingStyle,
        ),

        const SizedBox(height: 10.0),

        // Services Offered Horizontal List
        SizedBox(
          height: 64.0,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: servicesOffered.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10.0),
            itemBuilder: (context, index) {
              final service = servicesOffered[index];
              return InkWell(
                onTap: () {
                  ref.read(selectedCategoryFilterProvider.notifier).state =
                      service['name']!;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FindWorkshopScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12.0),
                child: Container(
                  width: 86.0,
                  padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(
                      color: cs.outline,
                      width: 0.8,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ShaderMask(
                        shaderCallback: (Rect bounds) {
                          return const LinearGradient(
                            colors: [Color(0xFF0552EB), Color(0xFF292C3D)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ).createShader(bounds);
                        },
                        child: AppAssetImage(
                          path: service['icon']!,
                          width: 26.0,
                          height: 26.0,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        service['name']!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 14.0),

        // Popular Workshops Nearby Header
        Text(
          'Popular Workshops Nearby',
          style: sectionHeadingStyle,
        ),

        const SizedBox(height: 10.0),

        // Popular Workshops List
        ListView.separated(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: workshops.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12.0),
          itemBuilder: (context, index) {
            final item = workshops[index];
            return WorkshopCardWidget(
              workshop: item,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkshopDetailsScreen(workshop: item),
                  ),
                );
              },
              onCallTap: () => PhoneDialerUtil.launchDialer(context, item.phoneNumber),
            );
          },
        ),

        const SizedBox(height: 20.0),
      ],
    );
  }
}
