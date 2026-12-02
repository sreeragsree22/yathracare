import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/rentals/data/models/rental_car_model.dart';

class PopularCarsScreen extends ConsumerStatefulWidget {
  final List<RentalCarModel> cars;

  const PopularCarsScreen({
    super.key,
    this.cars = const [],
  });

  @override
  ConsumerState<PopularCarsScreen> createState() => _PopularCarsScreenState();
}

class _PopularCarsScreenState extends ConsumerState<PopularCarsScreen> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final popularVehicles = widget.cars;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Popular cars',
          style: TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: SvgPicture.asset(
              AppIcons.share,
              width: 20.0,
              height: 20.0,
              colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
            ),
            onPressed: () {
              SharePlus.instance.share(
                ShareParams(
                  text: 'Check out popular rental cars on Yathra Care!',
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? AppColors.sosRed : cs.onSurface,
            ),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
        ],
      ),
      body: SafeArea(
        child: popularVehicles.isEmpty
            ? Center(
                child: Text(
                  'No cars available.',
                  style: TextStyle(
                    fontSize: 14.0,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              )
            : GridView.builder(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 24.0),
          itemCount: popularVehicles.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12.0,
            mainAxisSpacing: 16.0,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
            final car = popularVehicles[index];

            return Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: cs.outline, width: 0.8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15.0)),
                    child: AppAssetImage(
                      path: car.imagePath,
                      width: double.infinity,
                      height: 90.0,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          car.name,
                          style: TextStyle(
                            fontSize: 14.0,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6.0),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Builder(
                                builder: (context) {
                                  String categoryIconPath = AppIcons.tablerCar;
                                  final catLower = car.category.toLowerCase();
                                  if (catLower.contains('hatchback')) {
                                    categoryIconPath = AppIcons.hatchback;
                                  } else if (catLower.contains('sedan')) {
                                    categoryIconPath = AppIcons.sedan;
                                  } else if (catLower.contains('suv')) {
                                    categoryIconPath = AppIcons.suv;
                                  }

                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
                                    decoration: BoxDecoration(
                                      color: cs.surface,
                                      borderRadius: BorderRadius.circular(6.0),
                                      border: Border.all(color: cs.outline, width: 0.8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          categoryIconPath,
                                          width: catLower.contains('suv') ? 9.5 : 12.0,
                                          height: catLower.contains('suv') ? 9.5 : 12.0,
                                          colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                        ),
                                        const SizedBox(width: 4.0),
                                        Text(
                                          car.category,
                                          style: TextStyle(
                                            fontSize: 10.0,
                                            fontWeight: FontWeight.w600,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 4.0),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
                                decoration: BoxDecoration(
                                  color: cs.surface,
                                  borderRadius: BorderRadius.circular(6.0),
                                  border: Border.all(color: cs.outline, width: 0.8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.asset(
                                      AppIcons.fuelFill,
                                      width: 14.0,
                                      height: 14.0,
                                      colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                    ),
                                    const SizedBox(width: 4.0),
                                    Text(
                                      car.fuelType,
                                      style: TextStyle(
                                        fontSize: 10.0,
                                        fontWeight: FontWeight.w600,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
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
