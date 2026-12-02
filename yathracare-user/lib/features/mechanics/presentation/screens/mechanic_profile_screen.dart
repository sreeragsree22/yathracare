import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/brand_tile_widget.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/mechanics/data/models/mechanic_model.dart';
import 'package:yathra_care/features/mechanics/providers/mechanic_providers.dart';
import 'package:yathra_care/features/workshops/presentation/screens/customer_reviews_screen.dart';

import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class MechanicProfileScreen extends ConsumerStatefulWidget {
  final MechanicModel mechanic;

  const MechanicProfileScreen({super.key, required this.mechanic});

  @override
  ConsumerState<MechanicProfileScreen> createState() => _MechanicProfileScreenState();
}

class _MechanicProfileScreenState extends ConsumerState<MechanicProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recentlyViewedProvider.notifier).recordView(
        itemId: widget.mechanic.id,
        itemType: 'mechanic',
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    final currentTab = ref.watch(currentTabProvider);
    final m = widget.mechanic;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(
              AppIcons.share,
              width: 20.0,
              height: 20.0,
              colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
            ),
            onPressed: () {
              SharePlus.instance.share(ShareParams(text: 'Check out Mechanic ${m.name} on Yathra Care! Specialization: ${m.specialization}'));
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromMechanic(m);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(mechanicsProvider.notifier).toggleFavorite(m.id);
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Card (Mechanic Photo + Summary + 3 Stat Columns)
                    Container(
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14.0),
                                    child: Image.asset(
                                      m.photoPath,
                                      width: 115.0,
                                      height: 140.0,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withAlpha(160),
                                        borderRadius: const BorderRadius.only(
                                          bottomLeft: Radius.circular(14.0),
                                          bottomRight: Radius.circular(14.0),
                                        ),
                                      ),
                                      child: Text(
                                        '${m.experienceYears}+ Years Exp.',
                                        style: const TextStyle(
                                          fontSize: 10.0,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.white,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12.0),
                              Expanded(
                                child: Container(
                                  height: 140.0,
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  m.name,
                                                  style: TextStyle(
                                                    fontSize: 15.0,
                                                    fontWeight: FontWeight.w700,
                                                    color: cs.onSurface,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 8.0, vertical: 2.0),
                                                decoration: BoxDecoration(
                                                  color: m.isAvailable
                                                      ? (isDark ? const Color(0xFF1E3A23) : const Color(0xFFD7F5DD))
                                                      : (isDark ? const Color(0xFF3D1E1E) : const Color(0xFFFFDCDA)),
                                                  borderRadius: BorderRadius.circular(6.0),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Container(
                                                      width: 6.0,
                                                      height: 6.0,
                                                      decoration: BoxDecoration(
                                                        color: m.isAvailable
                                                            ? const Color(0xFF00A82D)
                                                            : const Color(0xFFE72A36),
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 4.0),
                                                    Text(
                                                      m.isAvailable ? 'Available' : 'Busy',
                                                      style: TextStyle(
                                                        fontSize: 10.0,
                                                        fontWeight: FontWeight.w600,
                                                        color: m.isAvailable
                                                            ? const Color(0xFF00A82D)
                                                            : const Color(0xFFE72A36),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4.0),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: Row(
                                              children: [
                                                const Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                                                const SizedBox(width: 2.0),
                                                Text.rich(
                                                  TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text: '${m.rating} ',
                                                        style: TextStyle(
                                                          fontSize: 11.5,
                                                          fontWeight: FontWeight.w700,
                                                          color: cs.onSurface,
                                                        ),
                                                      ),
                                                      TextSpan(
                                                        text: '(${m.reviewCount})',
                                                        style: TextStyle(
                                                          fontSize: 11.5,
                                                          fontWeight: FontWeight.w400,
                                                          color: cs.onSurfaceVariant,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 6.0),
                                                Text('|', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11.0)),
                                                const SizedBox(width: 6.0),
                                                Icon(Icons.work_outline_rounded, size: 13.0, color: cs.onSurfaceVariant),
                                                const SizedBox(width: 3.0),
                                                Text(
                                                  '${m.jobsCompleted}+ Jobs Completed',
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 4.0),
                                          Text.rich(
                                            TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: 'Specialized in : ',
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: cs.onSurface,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: m.specialization,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: cs.onSurface,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      // Location + WhatsApp & Call Buttons Row
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.location_on_rounded,
                                                  color: cs.onSurface,
                                                  size: 13.0,
                                                ),
                                                const SizedBox(width: 2.0),
                                                Expanded(
                                                  child: Text(
                                                    m.workArea,
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight: FontWeight.w400,
                                                      color: cs.onSurface,
                                                    ),
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              // WhatsApp Button
                                              InkWell(
                                                onTap: () async {
                                                  await const LocationService().launchWhatsapp();
                                                },
                                                borderRadius: BorderRadius.circular(20.0),
                                                child: Container(
                                                  width: 34.0,
                                                  height: 34.0,
                                                  decoration: BoxDecoration(
                                                    color: isDark ? const Color(0xFF1E3A23) : const Color(0xFFE8F5E9),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  padding: const EdgeInsets.all(7.0),
                                                  child: const AppAssetImage(
                                                    path: AppIcons.whatsapp,
                                                    width: 20.0,
                                                    height: 20.0,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8.0),
                                              // Call Button
                                              InkWell(
                                                onTap: () async {
                                                  PhoneDialerUtil.launchDialer(context, m.phoneNumber);
                                                },
                                                borderRadius: BorderRadius.circular(20.0),
                                                child: Container(
                                                  width: 34.0,
                                                  height: 34.0,
                                                  decoration: BoxDecoration(
                                                    color: cs.primaryContainer,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    Icons.phone,
                                                    color: cs.primary,
                                                    size: 17.0,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12.0),
                          const Divider(height: 1.0, thickness: 0.6),
                          const SizedBox(height: 12.0),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    SvgPicture.asset(
                                      AppIcons.bxsMap,
                                      width: 16.0,
                                      height: 16.0,
                                      colorFilter: const ColorFilter.mode(Color(0xFF0552EB), BlendMode.srcIn),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      '${m.distanceText} away',
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2.0),
                                    Text(
                                      'Distance',
                                      style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              Container(width: 1.0, height: 32.0, color: cs.outline),
                              Expanded(
                                child: Column(
                                  children: [
                                    const Icon(Icons.verified_user_outlined, color: Color(0xFF0552EB), size: 18.0),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      'Verified',
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2.0),
                                    Text(
                                      'ID Verified',
                                      style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // Specialized In Section
                    Text(
                      'Specialized In',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildSpecializedTile(context, 'AC Repair', AppIcons.acIcon),
                          const SizedBox(width: 10.0),
                          _buildSpecializedTile(context, 'Engine Repair', AppIcons.engine),
                          const SizedBox(width: 10.0),
                          _buildSpecializedTile(context, 'Tyre Service', AppIcons.tyre),
                          const SizedBox(width: 10.0),
                          _buildSpecializedTile(context, 'Battery Service', AppIcons.battery),
                        ],
                      ),
                    ),
                    if (m.vehicleCategories.isNotEmpty) ...[
                      const SizedBox(height: 12.0),
                      Text(
                        'Vehicle Categories',
                        style: TextStyle(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: m.vehicleCategories.map((cat) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10.0, vertical: 6.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(color: cs.outline, width: 0.7),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  cat.toLowerCase().contains('two') ||
                                          cat.toLowerCase().contains('bike')
                                      ? Icons.two_wheeler
                                      : (cat.toLowerCase().contains('three') ||
                                              cat.toLowerCase().contains('auto')
                                          ? Icons.electric_rickshaw
                                          : (cat.toLowerCase().contains('heavy') ||
                                                  cat.toLowerCase().contains('bus')
                                              ? Icons.directions_bus_outlined
                                              : (cat.toLowerCase().contains('commercial')
                                                  ? Icons.local_shipping_outlined
                                                  : Icons.directions_car_outlined))),
                                  size: 15.0,
                                  color: cs.primary,
                                ),
                                const SizedBox(width: 6.0),
                                Text(
                                  cat,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 20.0),

                    // Brands Section (Identical to Workshop Details)
                    Text(
                      'Brands',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    SizedBox(
                      height: 64.0,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildBrandTile(context, 'Suzuki', AppIcons.suzuki),
                          const SizedBox(width: 10.0),
                          _buildBrandTile(context, 'Tata', AppIcons.tata),
                          const SizedBox(width: 10.0),
                          _buildBrandTile(context, 'Honda', AppIcons.honda),
                          const SizedBox(width: 10.0),
                          _buildBrandTile(context, 'Toyota', AppIcons.toyota),
                          const SizedBox(width: 10.0),
                          _buildBrandTile(context, 'BMW', AppIcons.bmw),
                          const SizedBox(width: 10.0),
                          _buildBrandTile(context, 'Kia', AppIcons.kia),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // About Section
                    Text(
                      'About ${m.name}',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      m.aboutText,
                      style: TextStyle(
                        fontSize: 13.0,
                        height: 1.4,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14.0),

                    // Mechanic Details Table Box
                    Container(
                      padding: const EdgeInsets.all(14.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Column(
                        children: [
                          _buildTableDetailRow(context, Icons.calendar_today_outlined, 'Experience', '${m.experienceYears}+ Years'),
                          Divider(height: 20.0, color: cs.outline),
                          _buildTableDetailRow(context, Icons.work_outline, 'Jobs Completed', '${m.jobsCompleted}+'),
                          Divider(height: 20.0, color: cs.outline),
                          _buildTableDetailRow(context, Icons.location_on_outlined, 'Work Area', m.workArea),
                          Divider(height: 20.0, color: cs.outline),
                          _buildTableDetailRow(context, Icons.date_range_outlined, 'Working Days', m.workingDays),
                          Divider(height: 20.0, color: cs.outline),
                          _buildTableDetailRow(context, Icons.access_time_outlined, 'Working Hours', m.workingHours),
                          Divider(height: 20.0, color: cs.outline),
                          _buildTableDetailRow(context, Icons.translate_rounded, 'Languages', m.languages),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // Customer Reviews Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Customer Reviews',
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${m.rating} ',
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.bold,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '(${m.reviewCount} Reviews)',
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            final dummyWorkshop = WorkshopModel(
                              id: m.id,
                              name: m.name,
                              rating: m.rating,
                              reviewCount: m.reviewCount,
                              servicesOffered: m.specialization,
                              locationText: m.workArea,
                              etaText: m.etaText,
                              distanceText: m.distanceText,
                              isOpen: m.isAvailable,
                              imagePath: m.photoPath,
                              isVerified: true,
                              phoneNumber: '+91 9769843721',
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CustomerReviewsScreen(workshop: dummyWorkshop),
                              ),
                            );
                          },
                          child: Text(
                            'View More',
                            style: TextStyle(
                              fontSize: 13.0,
                              fontWeight: FontWeight.w400,
                              color: cs.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),

                    // Ratings Breakdown & Preview Review Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ratings Breakdown
                        Expanded(
                          flex: 5,
                          child: Container(
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: cs.outline, width: 0.8),
                            ),
                            child: Column(
                              children: [
                                _buildRatingRow(context, '5', 0.96, '96%'),
                                _buildRatingRow(context, '4', 0.03, '3%'),
                                _buildRatingRow(context, '3', 0.01, '1%'),
                                _buildRatingRow(context, '2', 0.0, '0%'),
                                _buildRatingRow(context, '1', 0.0, '0%'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        // Review Card Preview
                        Expanded(
                          flex: 6,
                          child: Container(
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: cs.outline, width: 0.8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 16.0,
                                      backgroundImage: AssetImage('assets/images/mechanic_avatar.png'),
                                    ),
                                    const SizedBox(width: 8.0),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Alex Thomas',
                                            style: TextStyle(
                                                fontSize: 13.0,
                                                fontWeight: FontWeight.w700,
                                                color: cs.onSurface)),
                                        Text('10 days ago',
                                            style: TextStyle(
                                                fontSize: 10.0,
                                                color: cs.onSurfaceVariant)),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6.0),
                                const Row(
                                  children: [
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                                    Icon(Icons.star_rounded, color: AppColors.starGold, size: 14.0),
                                  ],
                                ),
                                const SizedBox(height: 6.0),
                                Text(
                                  'Very Professional and quick service . Fixed the issue perfectly.',
                                  style: TextStyle(fontSize: 11.0, height: 1.3, color: cs.onSurface),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
          Navigator.pop(context);
        },
        onTapSos: () {},
      ),
    );
  }

  Widget _buildBrandTile(BuildContext context, String name, String iconPath) {
    return BrandTileWidget(name: name, logoPath: iconPath);
  }

  Widget _buildSpecializedTile(BuildContext context, String title, dynamic icon) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: cs.outline, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShaderMask(
            shaderCallback: (Rect bounds) {
              return const LinearGradient(
                colors: [Color(0xFF0552EB), Color(0xFF292C3D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds);
            },
            child: icon is String
                ? AppAssetImage(
                    path: icon,
                    width: 22.0,
                    height: 22.0,
                    color: Colors.white,
                  )
                : Icon(icon as IconData, color: Colors.white, size: 22.0),
          ),
          const SizedBox(width: 8.0),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableDetailRow(BuildContext context, IconData iconData, String label, String value) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(iconData, size: 18.0, color: cs.onSurfaceVariant),
            const SizedBox(width: 8.0),
            Text(label, style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant)),
          ],
        ),
        Text(value, style: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w700, color: cs.onSurface)),
      ],
    );
  }

  Widget _buildRatingRow(BuildContext context, String star, double percent, String label) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text(star, style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(width: 2.0),
          const Icon(Icons.star_rounded, color: AppColors.starGold, size: 12.0),
          const SizedBox(width: 6.0),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: cs.outline,
                valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                minHeight: 6.0,
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          Text(label, style: TextStyle(fontSize: 10.0, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}
