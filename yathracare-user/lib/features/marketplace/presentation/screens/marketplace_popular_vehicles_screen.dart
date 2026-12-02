import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_vehicle_model.dart';
import 'package:yathra_care/features/marketplace/presentation/widgets/marketplace_vehicle_card_widget.dart';
import 'package:yathra_care/features/marketplace/providers/marketplace_providers.dart';

class MarketplacePopularVehiclesScreen extends ConsumerStatefulWidget {
  final List<MarketplaceVehicleModel>? vehicles;

  const MarketplacePopularVehiclesScreen({super.key, this.vehicles});

  @override
  ConsumerState<MarketplacePopularVehiclesScreen> createState() =>
      _MarketplacePopularVehiclesScreenState();
}

class _MarketplacePopularVehiclesScreenState
    extends ConsumerState<MarketplacePopularVehiclesScreen> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final displayVehicles = widget.vehicles ?? const <MarketplaceVehicleModel>[];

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
          'Popular Vehicles',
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
                  text: 'Check out popular marketplace vehicles on Yathra Care!',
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
        child: displayVehicles.isEmpty
            ? Center(
                child: Text(
                  'No popular vehicles available',
                  style: TextStyle(
                    fontSize: 14.0,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: displayVehicles.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.0,
                  mainAxisSpacing: 16.0,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final vehicle = displayVehicles[index];
                  return MarketplaceVehicleCardWidget(vehicle: vehicle);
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
