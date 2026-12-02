import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/home/data/models/home_banner_model.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:yathra_care/features/profile/presentation/screens/profile_screen.dart';
import 'package:yathra_care/features/rentals/presentation/screens/find_rental_screen.dart';
import 'package:yathra_care/features/services/presentation/screens/services_screen.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/services/presentation/services_navigation_helper.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_icon_widget.dart';
import 'package:yathra_care/features/wishlist/presentation/screens/wishlist_screen.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';
import 'package:yathra_care/features/demo_videos/presentation/screens/demo_videos_landing_screen.dart';
import 'package:yathra_care/features/demo_videos/presentation/screens/vehicle_demo_videos_screen.dart';
import 'package:yathra_care/features/demo_videos/providers/demo_videos_providers.dart';
import 'package:yathra_care/features/demo_videos/presentation/widgets/video_player_dialog.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/features/dashboard/presentation/screens/dashboard_drawer_screen.dart';
import 'package:yathra_care/features/brands/presentation/screens/brand_services_screen.dart';
import 'package:yathra_care/features/brands/presentation/widgets/brand_service_centre_card.dart';
import 'package:yathra_care/features/brands/providers/brands_providers.dart';
import 'package:yathra_care/features/workshops/presentation/screens/workshop_details_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _autoplayTimer;
  int _bannerPageIndex = 0;
  int _totalBannersCount = 3;
  String _searchQuery = '';
  String? _selectedBrandSlug;

  @override
  void initState() {
    super.initState();
    _startAutoplay();
  }

  void _startAutoplay() {
    _autoplayTimer?.cancel();
    _autoplayTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients && _totalBannersCount > 1) {
        final nextPage = (_bannerPageIndex + 1) % _totalBannersCount;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.fastOutSlowIn,
        );
      }
    });
  }

  Future<void> _makePhoneCall(String? phoneNumber) async {
    await PhoneDialerUtil.launchDialer(context, phoneNumber);
  }

  @override
  void dispose() {
    _autoplayTimer?.cancel();
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);

    final catalogCategories = ServiceCategoryOrdering.sortCategories(
      ref.watch(allServicesCatalogProvider),
    );
    final quickServices = catalogCategories.map((cat) {
      return {
        'id': cat.id,
        'slug': cat.slug,
        'title': cat.title,
        'service_type': cat.serviceType,
        'active_branches_count': cat.activeBranchesCount,
        'icon_url': cat.iconUrl,
        'imagePath': cat.imagePath,
        'iconSize': cat.iconSize ?? 44.0,
        'onTap': () {
          debugPrint(
              '👆 [HomeScreen] User tapped quick service: id="${cat.id}", title="${cat.title}", activeBranches=${cat.activeBranchesCount}');
          ServicesNavigationHelper.navigateToCategory(
            context,
            id: cat.id,
            title: cat.title,
            slug: cat.slug,
            serviceType: cat.serviceType,
            isRental: cat.isRental,
            isDemo: cat.isDemo,
            showFilters: true,
          );
        },
      };
    }).toList();

    final filteredQuickServices = quickServices.where((item) {
      if (_searchQuery.isEmpty) return true;
      return (item['title'] as String)
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();

    Widget buildHomeContent() {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10.0),

            // Top Bar (jam_menu icon, search box, RED heart icon)
            Row(
              children: [
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        opaque: false,
                        pageBuilder: (_, __, ___) => const DashboardDrawerScreen(),
                        transitionsBuilder: (_, animation, __, child) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(-1.0, 0.0),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            )),
                            child: child,
                          );
                        },
                      ),
                    );
                  },
                  child: SvgPicture.asset(
                    AppIcons.jamMenu,
                    width: 33.0,
                    height: 34.0,
                    fit: BoxFit.contain,
                    colorFilter: const ColorFilter.mode(Color(0xFF0552EB), BlendMode.srcIn),
                  ),
                ),
                const SizedBox(width: 10.0),
                Expanded(
                  child: Container(
                    height: 40.0,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(color: cs.outline.withAlpha(120), width: 0.8),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 10.0),
                        Icon(Icons.search_rounded,
                            color: cs.onSurfaceVariant, size: 18.0),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                                if (_searchQuery.trim().isEmpty) {
                                  _selectedBrandSlug = null;
                                }
                              });
                            },
                            style:
                                TextStyle(fontSize: 13.0, color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Search by brand or service...',
                              hintStyle: TextStyle(
                                fontSize: 13.0,
                                color: cs.onSurfaceVariant,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                              filled: false,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 10.0),
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          IconButton(
                            icon: Icon(Icons.close_rounded,
                                color: cs.onSurfaceVariant, size: 18.0),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                                _selectedBrandSlug = null;
                              });
                            },
                          ),
                        const SizedBox(width: 4.0),
                        Container(
                          width: 40.0,
                          height: 40.0,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0552EB),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(7.0),
                              bottomRight: Radius.circular(7.0),
                            ),
                          ),
                          child: const Icon(Icons.search_rounded,
                              color: Colors.white, size: 20.0),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10.0),
                Consumer(
                  builder: (context, ref, _) {
                    final hasFavorites = ref.watch(wishlistProvider).isNotEmpty;
                    return IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        hasFavorites ? Icons.favorite : Icons.favorite_border_rounded,
                        color: hasFavorites ? const Color(0xFFE72A36) : const Color(0xFF9E9E9E),
                        size: 26.0,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const WishlistScreen()),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 14.0),

            if (_searchQuery.trim().isNotEmpty) ...[
              _buildBrandSearchContent(cs, filteredQuickServices),
            ] else ...[
              // Dynamic Backend Banners PageView Carousel
              Consumer(
                builder: (context, ref, _) {
                  final bannersAsync = ref.watch(homeBannersProvider);

                  return bannersAsync.when(
                    loading: () => Container(
                      height: 150.0,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 24.0,
                          height: 24.0,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            color: cs.primary,
                          ),
                        ),
                      ),
                    ),
                    error: (error, _) => Container(
                      height: 110.0,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: cs.outline.withAlpha(80)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.wifi_off_rounded, color: cs.error, size: 28.0),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Failed to load banners',
                                  style: TextStyle(
                                    fontSize: 13.0,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2.0),
                                Text(
                                  'Tap to retry loading',
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh_rounded),
                            color: cs.primary,
                            onPressed: () => ref.refresh(homeBannersProvider),
                          ),
                        ],
                      ),
                    ),
                    data: (apiBanners) {
                      if (apiBanners.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      final int count = apiBanners.length;

                      // Update autoplay count
                      if (_totalBannersCount != count) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            setState(() {
                              _totalBannersCount = count;
                              _startAutoplay();
                            });
                          }
                        });
                      }

                      final safeIndex = _bannerPageIndex >= count ? 0 : _bannerPageIndex;

                      return Column(
                        children: [
                          SizedBox(
                            height: 150.0,
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: count,
                              onPageChanged: (index) {
                                setState(() => _bannerPageIndex = index);
                              },
                              itemBuilder: (context, index) {
                                return _buildDynamicBannerCard(apiBanners[index], cs, index);
                              },
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          if (count > 1)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                count,
                                (index) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: safeIndex == index ? 16.0 : 6.0,
                                  height: 6.0,
                                  margin: const EdgeInsets.symmetric(horizontal: 3.0),
                                  decoration: BoxDecoration(
                                    color: safeIndex == index ? cs.primary : cs.outline,
                                    borderRadius: BorderRadius.circular(3.0),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 16.0),

              // BRAND'S SERVICE CENTERS Banner
              Consumer(
                builder: (context, ref, _) {
                  final brandsAsync = ref.watch(allBrandsProvider);
                  final brands = brandsAsync.valueOrNull ?? const [];
                  final firstBrand = brands.isNotEmpty ? brands.first : null;

                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BrandServicesScreen(
                            brandSlug: firstBrand?.slug ?? 'maruti-suzuki',
                            brandName: firstBrand?.name ?? 'Maruti Suzuki',
                            brandLogoUrl: firstBrand?.logoUrl,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16.0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.verified_user_outlined,
                                  color: Colors.white, size: 14.0),
                              const SizedBox(width: 4.0),
                              const Text(
                                "BRAND'S SERVICE CENTERS",
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(width: 6.0),
                              Container(
                                padding: const EdgeInsets.all(2.0),
                                decoration: const BoxDecoration(
                                  color: Colors.white24,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.arrow_forward_rounded,
                                    color: Colors.white, size: 10.0),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3.0),
                          const Text(
                            '• 100% Authorized Cost   • Genuine Parts   • Expert Care',
                            style: TextStyle(
                              fontSize: 9.0,
                              color: Color(0xFF93C5FD),
                            ),
                          ),
                          const SizedBox(height: 10.0),
                          brandsAsync.when(
                            data: (brandsList) {
                              if (brandsList.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Row(
                                  children: brandsList.map((brand) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                      child: _buildDynamicBrandCircle(brand),
                                    );
                                  }).toList(),
                                ),
                              );
                            },
                            loading: () => const Padding(
                              padding: EdgeInsets.symmetric(vertical: 6.0),
                              child: SizedBox(
                                height: 24.0,
                                width: 24.0,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0),
                              ),
                            ),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20.0),

            // Quick Services Section (4 Columns Grid with 76x70 Ellipse Containers)
            Text(
              'Quick Services',
              style: TextStyle(
                fontSize: 17.0,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 14.0),

            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final int crossAxisCount = width > 900
                    ? 8
                    : (width >= 600 ? 6 : 4);
                final double childAspectRatio = width >= 600 ? 0.85 : 0.65;
                final double crossAxisSpacing = width >= 600 ? 16.0 : 10.0;

                return GridView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredQuickServices.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: crossAxisSpacing,
                    mainAxisSpacing: 14.0,
                    childAspectRatio: childAspectRatio,
                  ),
                  itemBuilder: (context, index) {
                    final item = filteredQuickServices[index];
                    return InkWell(
                      onTap: item['onTap'] as VoidCallback,
                      borderRadius: BorderRadius.circular(38.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 76.0,
                                height: 70.0,
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerHighest,
                                  borderRadius: const BorderRadius.all(
                                      Radius.elliptical(38.0, 35.0)),
                                  border: Border.all(
                                      color: cs.outline.withAlpha(50), width: 0.8),
                                ),
                                child: Center(
                                  child: CategoryIconWidget(
                                    iconUrl: (item['icon_url'] as String?) ??
                                        (item['iconUrl'] as String?),
                                    fallbackAssetPath:
                                        item['imagePath'] as String?,
                                    size: (item['iconSize'] as double?) ?? 44.0,
                                  ),
                                ),
                              ),
                              if (((item['active_branches_count'] as int?) ??
                                      0) >
                                  0)
                                Positioned(
                                  top: -2.0,
                                  right: -2.0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 5.0, vertical: 1.0),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0552EB),
                                      borderRadius:
                                          BorderRadius.circular(10.0),
                                    ),
                                    child: Text(
                                      '${item['active_branches_count']}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 5.0),
                          Text(
                            item['title'] as String,
                            style: TextStyle(
                              fontSize: 10.0,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20.0),

            // Rentals Section (Car, Bike Cards from Screenshot 1)
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00A82D).withAlpha(30),
                    borderRadius: BorderRadius.circular(6.0),
                  ),
                  child: const Icon(Icons.directions_car_rounded,
                      color: Color(0xFF00A82D), size: 14.0),
                ),
                const SizedBox(width: 8.0),
                Text(
                  'Rentals',
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),

            Row(
              children: [
                Expanded(
                  child: _buildRentalCard(
                    context,
                    title: 'Car',
                    subtitle: 'Find the best car for your journey',
                    imagePath: AppImages.car,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const FindRentalScreen(initialVehicleType: 'Car'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: _buildRentalCard(
                    context,
                    title: 'Bike',
                    subtitle: 'Rent bikes at best price',
                    imagePath: AppImages.bike,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FindRentalScreen(
                              initialVehicleType: 'Bike'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // Demo Videos Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5856D6).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6.0),
                      ),
                      child: const Icon(Icons.play_circle_fill_rounded,
                          color: Color(0xFF5856D6), size: 14.0),
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      'Demo Videos',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DemoVideosLandingScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                    child: Text(
                      'View All',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),

            Consumer(
              builder: (context, ref, _) {
                final demoVideosAsync = ref.watch(demoVideosAsyncProvider);

                return demoVideosAsync.when(
                  loading: () => Container(
                    height: 140.0,
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: 24.0,
                      height: 24.0,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        color: cs.primary,
                      ),
                    ),
                  ),
                  error: (error, _) => Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline_rounded,
                            color: cs.error, size: 20.0),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Text(
                            'Failed to load demo videos',
                            style: TextStyle(
                                fontSize: 12.0, color: cs.onSurface),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              ref.refresh(demoVideosAsyncProvider),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                  data: (videos) {
                    if (videos.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        alignment: Alignment.center,
                        child: Text(
                          'No demo videos available at the moment.',
                          style: TextStyle(
                              fontSize: 12.0, color: cs.onSurfaceVariant),
                        ),
                      );
                    }

                    return SizedBox(
                      height: 180.0,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: videos.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 12.0),
                        itemBuilder: (context, index) {
                          final video = videos[index];
                          return _buildHomeDemoVideoCard(
                              context, video, cs);
                        },
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20.0),

            // Stats Counter Bar
            Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 12.0, horizontal: 6.0),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: cs.outline, width: 0.8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people_alt_rounded,
                                  size: 14.0, color: cs.primary),
                              const SizedBox(width: 3.0),
                              Text('10k+',
                                  style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w800,
                                      color: cs.onSurface)),
                            ],
                          ),
                          const SizedBox(height: 2.0),
                          Text('Happy Users',
                              style: TextStyle(
                                  fontSize: 9.0, color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.directions_car_rounded,
                                  size: 14.0, color: Color(0xFF00A82D)),
                              const SizedBox(width: 3.0),
                              Text('5k+',
                                  style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w800,
                                      color: cs.onSurface)),
                            ],
                          ),
                          const SizedBox(height: 2.0),
                          Text('Service Done',
                              style: TextStyle(
                                  fontSize: 9.0, color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.headset_mic_rounded,
                                  size: 14.0, color: Color(0xFF5856D6)),
                              const SizedBox(width: 3.0),
                              Text('24/7',
                                  style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w800,
                                      color: cs.onSurface)),
                            ],
                          ),
                          const SizedBox(height: 2.0),
                          Text('Support',
                              style: TextStyle(
                                  fontSize: 9.0, color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 14.0, color: Colors.amber),
                              const SizedBox(width: 3.0),
                              Text('1000+',
                                  style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w800,
                                      color: cs.onSurface)),
                            ],
                          ),
                          const SizedBox(height: 2.0),
                          Text('5 Star Review',
                              style: TextStyle(
                                  fontSize: 9.0, color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ],
            const SizedBox(height: 24.0),
          ],
        ),
      );
    }

    Widget buildTabBody() {
      switch (currentTab) {
        case 1:
          return const ServicesScreen();
        case 2:
          return const NotificationsScreen();
        case 3:
          return const ProfileScreen();
        case 0:
        default:
          return buildHomeContent();
      }
    }

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: buildTabBody(),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
        },
        onTapSos: () {},
      ),
    );
  }

  Widget _buildDynamicBrandCircle(BrandInfoModel brand) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BrandServicesScreen(
              brandSlug: brand.slug,
              brandName: brand.name,
              brandLogoUrl: brand.logoUrl,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        width: 44.0,
        height: 44.0,
        decoration: BoxDecoration(
          color: const Color(0xFFF2F4F7),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.white24, width: 0.8),
        ),
        padding: const EdgeInsets.all(5.0),
        child: brand.logoUrl != null && brand.logoUrl!.isNotEmpty
            ? AppAssetImage(
                path: brand.logoUrl!,
                fit: BoxFit.contain,
              )
            : Center(
                child: Text(
                  brand.name.isNotEmpty ? brand.name[0].toUpperCase() : 'B',
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildBrandSearchContent(
    ColorScheme cs,
    List<Map<String, dynamic>> filteredQuickServices,
  ) {
    final query = _searchQuery.trim();
    final matchingBrands = ref.watch(searchBrandsProvider(query));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (matchingBrands.isNotEmpty) ...[
          // Matching Brands Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Matching Brands (${matchingBrands.length})',
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              Text(
                'Tap to view centres',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: cs.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),

          // Horizontal Matching Brands List
          SizedBox(
            height: 90.0,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: matchingBrands.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10.0),
              itemBuilder: (context, index) {
                final brand = matchingBrands[index];
                final activeSlug = (_selectedBrandSlug != null &&
                        matchingBrands.any((b) => b.slug == _selectedBrandSlug))
                    ? _selectedBrandSlug!
                    : matchingBrands.first.slug;
                final isSelected = brand.slug == activeSlug;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedBrandSlug = brand.slug;
                    });
                  },
                  borderRadius: BorderRadius.circular(14.0),
                  child: Container(
                    width: 95.0,
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF1E3A8A).withAlpha(20)
                          : cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF0552EB) : cs.outline.withAlpha(50),
                        width: isSelected ? 1.8 : 0.8,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 40.0,
                          height: 40.0,
                          padding: const EdgeInsets.all(4.0),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF2F4F7),
                            shape: BoxShape.circle,
                          ),
                          child: brand.logoUrl != null && brand.logoUrl!.isNotEmpty
                              ? Image.network(
                                  brand.logoUrl!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Center(
                                    child: Text(
                                      brand.name.isNotEmpty ? brand.name[0] : 'B',
                                      style: const TextStyle(
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E3A8A),
                                      ),
                                    ),
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    brand.name.isNotEmpty ? brand.name[0] : 'B',
                                    style: const TextStyle(
                                      fontSize: 14.0,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1E3A8A),
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 6.0),
                        Text(
                          brand.name,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                            color: isSelected ? const Color(0xFF0552EB) : cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20.0),

          // Selected Brand Service Centres & Services
          () {
            final activeSlug = (_selectedBrandSlug != null &&
                    matchingBrands.any((b) => b.slug == _selectedBrandSlug))
                ? _selectedBrandSlug!
                : matchingBrands.first.slug;
            final activeBrand = matchingBrands.firstWhere(
              (b) => b.slug == activeSlug,
              orElse: () => matchingBrands.first,
            );

            return Consumer(
              builder: (context, ref, _) {
                final state = ref.watch(brandServiceCentresNotifierProvider(activeSlug));
                final notifier = ref.read(brandServiceCentresNotifierProvider(activeSlug).notifier);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.verified_rounded, size: 16.0, color: Color(0xFF0552EB)),
                              const SizedBox(width: 6.0),
                              Flexible(
                                child: Text(
                                  '${activeBrand.name} Service Centres',
                                  style: TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BrandServicesScreen(
                                  brandSlug: activeBrand.slug,
                                  brandName: activeBrand.name,
                                  brandLogoUrl: activeBrand.logoUrl,
                                ),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View All (${state.pagination.total > 0 ? state.pagination.total : state.serviceCentres.length})',
                                style: const TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0552EB),
                                ),
                              ),
                              const SizedBox(width: 2.0),
                              const Icon(Icons.arrow_forward_ios_rounded,
                                  size: 11.0, color: Color(0xFF0552EB)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),

                    if (state.isLoading)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30.0),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: cs.primary),
                              const SizedBox(height: 12.0),
                              Text(
                                'Loading ${activeBrand.name} service centres...',
                                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (state.error != null && state.serviceCentres.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.error_outline_rounded, color: AppColors.sosRed, size: 36.0),
                            const SizedBox(height: 8.0),
                            Text(
                              state.error!,
                              style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10.0),
                            ElevatedButton.icon(
                              onPressed: () => notifier.refresh(),
                              icon: const Icon(Icons.refresh_rounded, size: 15.0),
                              label: const Text('Try Again'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cs.primary,
                                foregroundColor: cs.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (state.serviceCentres.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24.0),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.search_off_rounded, color: cs.onSurfaceVariant, size: 36.0),
                            const SizedBox(height: 8.0),
                            Text(
                              'No service centres found for ${activeBrand.name}.',
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.serviceCentres.length > 5 ? 5 : state.serviceCentres.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                        itemBuilder: (context, index) {
                          final item = state.serviceCentres[index];
                          return BrandServiceCentreCard(
                            item: item,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WorkshopDetailsScreen(
                                    workshop: item.toWorkshopModel(),
                                  ),
                                ),
                              );
                            },
                            onCallTap: () => _makePhoneCall(item.contactNumber),
                          );
                        },
                      ),
                  ],
                );
              },
            );
          }(),
          const SizedBox(height: 24.0),
        ],

        // Also display matching Quick Services (if any)
        if (filteredQuickServices.isNotEmpty) ...[
          Text(
            'Quick Services (${filteredQuickServices.length})',
            style: TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 12.0),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final int crossAxisCount = width > 900 ? 8 : (width >= 600 ? 6 : 4);
              final double childAspectRatio = width >= 600 ? 0.85 : 0.65;
              final double crossAxisSpacing = width >= 600 ? 16.0 : 10.0;

              return GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredQuickServices.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: crossAxisSpacing,
                  mainAxisSpacing: 14.0,
                  childAspectRatio: childAspectRatio,
                ),
                itemBuilder: (context, index) {
                  final item = filteredQuickServices[index];
                  return InkWell(
                    onTap: item['onTap'] as VoidCallback,
                    borderRadius: BorderRadius.circular(38.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 76.0,
                          height: 70.0,
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius:
                                const BorderRadius.all(Radius.elliptical(38.0, 35.0)),
                            border: Border.all(
                                color: cs.outline.withAlpha(50), width: 0.8),
                          ),
                          child: Center(
                            child: CategoryIconWidget(
                              iconUrl: (item['icon_url'] as String?) ??
                                  (item['iconUrl'] as String?),
                              fallbackAssetPath: item['imagePath'] as String?,
                              size: (item['iconSize'] as double?) ?? 44.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5.0),
                        Text(
                          item['title'] as String,
                          style: TextStyle(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 24.0),
        ],

        if (matchingBrands.isEmpty && filteredQuickServices.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20.0),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.search_off_rounded, size: 48.0, color: cs.onSurfaceVariant),
                const SizedBox(height: 12.0),
                Text(
                  'No brands or services found matching "$query"',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _handleBannerClick(HomeBannerModel banner) async {
    final actionType = banner.actionType.toLowerCase().trim();
    debugPrint(
        '👆 [HomeScreen] Banner tapped: id=${banner.id}, actionType="$actionType", targetCategory="${banner.targetCategory}", targetUrl="${banner.targetUrl}"');

    switch (actionType) {
      case 'category':
        final category = (banner.targetCategory ?? '').trim();
        if (category.isNotEmpty) {
          ServicesNavigationHelper.navigateToCategory(
            context,
            id: category,
            title: category,
            slug: category,
            showFilters: true,
          );
        }
        break;

      case 'url':
        final rawUrl = (banner.targetUrl ?? '').trim();
        if (rawUrl.isNotEmpty) {
          final uri = Uri.tryParse(rawUrl);
          if (uri != null) {
            try {
              final launched = await launchUrl(
                uri,
                mode: LaunchMode.externalApplication,
              );
              if (!launched) {
                await launchUrl(uri);
              }
            } catch (e) {
              debugPrint('❌ [HomeScreen] Error opening banner URL $rawUrl: $e');
            }
          }
        }
        break;

      case 'none':
      default:
        // Display-only banner: no navigation action
        debugPrint(
            'ℹ️ [HomeScreen] Display-only banner (action_type: none). No action.');
        break;
    }
  }

  Widget _buildDynamicBannerCard(
      HomeBannerModel banner, ColorScheme cs, int index) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withAlpha(20),
            blurRadius: 8.0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _handleBannerClick(banner),
            borderRadius: BorderRadius.circular(16.0),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background Image with proper fitting and loading/error placeholders
                if (banner.imageUrl.isNotEmpty) ...[
                  Image.network(
                    banner.imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: cs.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: 24.0,
                          height: 24.0,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            color: cs.primary,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: cs.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported_rounded,
                                color: cs.onSurfaceVariant, size: 32.0),
                            const SizedBox(height: 4.0),
                            Text(
                              banner.title.isNotEmpty ? banner.title : 'Banner',
                              style: TextStyle(
                                  fontSize: 12.0, color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // Subtle gradient scrim overlay if there is text to display
                  if (banner.title.isNotEmpty || banner.subtitle.isNotEmpty)
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withAlpha(10),
                            Colors.black.withAlpha(180),
                          ],
                        ),
                      ),
                    ),
                ] else ...[
                  Container(
                    color: cs.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: Icon(Icons.image_rounded,
                        color: cs.onSurfaceVariant, size: 36.0),
                  ),
                ],

                // Content: Title & Subtitle
                if (banner.title.isNotEmpty || banner.subtitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (banner.title.isNotEmpty)
                          Text(
                            banner.title,
                            style: const TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.2,
                              shadows: [
                                Shadow(
                                  color: Colors.black87,
                                  blurRadius: 4.0,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        if (banner.subtitle.isNotEmpty) ...[
                          const SizedBox(height: 4.0),
                          Text(
                            banner.subtitle,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFE2E8F0),
                              height: 1.2,
                              shadows: [
                                Shadow(
                                  color: Colors.black87,
                                  blurRadius: 3.0,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeDemoVideoCard(
      BuildContext context, DemoVideoModel video, ColorScheme cs) {
    return Container(
      width: 220.0,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: cs.outline.withAlpha(60), width: 0.8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.0),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => AppVideoLauncher.playVideo(context, video),
            borderRadius: BorderRadius.circular(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Video Thumbnail with Duration Badge & Play Button
                SizedBox(
                  height: 105.0,
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (video.thumbnailUrl.isNotEmpty)
                        Image.network(
                          video.thumbnailUrl,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.black26,
                            child: const Center(
                              child: Icon(Icons.videocam_rounded,
                                  color: Colors.white60, size: 32.0),
                            ),
                          ),
                        )
                      else
                        Container(
                          color: Colors.black26,
                          child: const Center(
                            child: Icon(Icons.videocam_rounded,
                                color: Colors.white60, size: 32.0),
                          ),
                        ),
                      Container(
                        color: Colors.black26,
                      ),
                      Container(
                        width: 32.0,
                        height: 32.0,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Color(0xFF0552EB),
                          size: 20.0,
                        ),
                      ),
                      if (video.durationText.isNotEmpty)
                        Positioned(
                          right: 8.0,
                          bottom: 6.0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6.0, vertical: 2.0),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(4.0),
                            ),
                            child: Text(
                              video.durationText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Video Title and Description
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video.title,
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (video.description.isNotEmpty) ...[
                          const SizedBox(height: 2.0),
                          Text(
                            video.description,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRentalCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        padding: const EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: cs.outline, width: 0.8),
        ),
        child: Row(
          children: [
            AppAssetImage(
              path: imagePath,
              width: 50.0,
              height: 40.0,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 9.0,
                      color: cs.onSurfaceVariant,
                      height: 1.1,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
