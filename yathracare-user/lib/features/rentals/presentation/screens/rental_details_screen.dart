import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/rentals/data/models/rental_bike_model.dart';
import 'package:yathra_care/features/rentals/data/models/rental_car_model.dart';
import 'package:yathra_care/features/rentals/data/models/rental_provider_model.dart';
import 'package:yathra_care/features/rentals/presentation/screens/popular_cars_screen.dart';
import 'package:yathra_care/features/rentals/providers/rental_providers.dart';
import 'package:yathra_care/features/services/presentation/widgets/branch_detail_review_preview_widget.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';

import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class RentalDetailsScreen extends ConsumerStatefulWidget {
  final RentalProviderModel provider;
  final String? selectedVehicleCategory;

  const RentalDetailsScreen({
    super.key,
    required this.provider,
    this.selectedVehicleCategory,
  });

  @override
  ConsumerState<RentalDetailsScreen> createState() => _RentalDetailsScreenState();
}

class _RentalDetailsScreenState extends ConsumerState<RentalDetailsScreen> {
  static bool _isBikeType(String t) {
    final lower = t.toLowerCase();
    return lower.contains('bike') ||
        lower.contains('scooter') ||
        lower.contains('cruiser') ||
        lower.contains('commuter') ||
        lower.contains('sports') ||
        lower.contains('moped') ||
        lower.contains('motorcycle') ||
        lower.contains('two wheeler') ||
        lower.contains('gearless');
  }

  static bool _isCarType(String t) {
    final lower = t.toLowerCase();
    return lower.contains('car') ||
        lower.contains('hatchback') ||
        lower.contains('sedan') ||
        lower.contains('suv') ||
        lower.contains('muv') ||
        lower.contains('compact suv') ||
        lower.contains('luxury') ||
        lower.contains('four wheeler') ||
        lower.contains('van');
  }

  static List<RentalCarModel> _parseCars(dynamic raw) {
    if (raw == null) return const [];
    final List<dynamic> list;
    if (raw is List) {
      list = raw;
    } else if (raw is Map) {
      final nested = raw['popular_rental_cars'] ??
          raw['popular_cars'] ??
          raw['cars'] ??
          raw['items'];
      if (nested is List) {
        list = nested;
      } else {
        return const [];
      }
    } else {
      return const [];
    }

    final result = <RentalCarModel>[];
    for (final item in list) {
      if (item is Map) {
        result.add(RentalCarModel.fromJson(Map<String, dynamic>.from(item)));
      } else if (item is String && item.trim().isNotEmpty) {
        final name = item.trim();
        result.add(RentalCarModel(
          id: 'car_${name.hashCode}',
          name: name,
          imagePath: AppImages.car,
          category: 'Car',
          fuelType: '',
          pricePerDay: 0.0,
        ));
      }
    }
    return result;
  }

  static List<RentalBikeModel> _parseBikes(dynamic raw) {
    if (raw == null) return const [];
    final List<dynamic> list;
    if (raw is List) {
      list = raw;
    } else if (raw is Map) {
      final nested = raw['popular_rental_bikes'] ??
          raw['popular_bikes'] ??
          raw['bikes'] ??
          raw['items'];
      if (nested is List) {
        list = nested;
      } else {
        return const [];
      }
    } else {
      return const [];
    }

    final result = <RentalBikeModel>[];
    for (final item in list) {
      if (item is Map) {
        result.add(RentalBikeModel.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    // ignore: avoid_print
    print(
        '🚗 [RENTAL DETAILS] Opening RentalDetailsScreen | branchId="${widget.provider.id}" | name="${widget.provider.name}" | filter="${widget.selectedVehicleCategory}"');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recentlyViewedProvider.notifier).recordView(
        itemId: widget.provider.id,
        itemType: 'rental',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allProviders = ref.watch(rentalProvidersProvider);
    final currentTab = ref.watch(currentTabProvider);

    // Get current updated provider state
    final currentProvider = allProviders.firstWhere(
      (p) => p.id == widget.provider.id,
      orElse: () => widget.provider,
    );

    final detailsArgs = (categorySlug: 'rental', branchId: currentProvider.id);
    ref.listen<AsyncValue<BranchDetailsResponse>>(
      categoryBranchDetailsProvider(detailsArgs),
      (previous, next) {
        next.when(
          loading: () {
            // ignore: avoid_print
            print(
                '🔄 [RENTAL DETAILS API] Loading details for category=rental, branchId=${currentProvider.id}');
          },
          data: (res) {
            final d = res.data;
            final cat = d?.categorySpecificData ?? const {};
            // ignore: avoid_print
            print(
                '✅ [RENTAL DETAILS API RESPONSE] branchId=${currentProvider.id} | success=${res.success} | name="${d?.name ?? ''}" | languages="${d?.languagesKnown ?? ''}" | catKeys=${cat.keys.toList()}');
          },
          error: (err, stack) {
            // ignore: avoid_print
            print(
                '❌ [RENTAL DETAILS API ERROR] branchId=${currentProvider.id} | error=$err');
          },
        );
      },
    );

    final detailsAsync = ref.watch(
      categoryBranchDetailsProvider(detailsArgs),
    );
    final data = detailsAsync.valueOrNull?.data;
    final catData = data?.categorySpecificData ?? const {};
    final displayName = data?.name ?? currentProvider.name;
    final displayRating = data != null ? data.ratingSummary.averageRating : currentProvider.rating;
    final displayReviewCount = data != null ? data.ratingSummary.reviewCount : currentProvider.reviewCount;
    final String languagesText = (data != null && data.languagesKnown.isNotEmpty)
        ? data.languagesKnown
        : (currentProvider.languagesKnown.isNotEmpty
            ? currentProvider.languagesKnown.join(', ')
            : '');

    final String? filterCategory = widget.selectedVehicleCategory?.trim();
    final bool isExplicitBike = filterCategory?.toLowerCase() == 'bike' || filterCategory?.toLowerCase() == 'bikes';
    final bool isExplicitCar = filterCategory?.toLowerCase() == 'car' || filterCategory?.toLowerCase() == 'cars';
    final bool isAllFilter = filterCategory == null || filterCategory == 'All' || (!isExplicitBike && !isExplicitCar);

    final bool isBikeProvider;
    if (isExplicitBike) {
      isBikeProvider = true;
    } else if (isExplicitCar) {
      isBikeProvider = false;
    } else {
      final pCat = currentProvider.rentalCategory?.toLowerCase();
      if (pCat == 'bike') {
        isBikeProvider = true;
      } else if (pCat == 'car') {
        isBikeProvider = false;
      } else {
        final hasBike = currentProvider.vehicleTypesAvailable.any(_isBikeType);
        final hasCar = currentProvider.vehicleTypesAvailable.any(_isCarType);
        isBikeProvider = hasBike && !hasCar;
      }
    }

    // Available Vehicle Types:
    List<String> extractTypes(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
      }
      if (raw is String && raw.trim().isNotEmpty) {
        return raw.split(RegExp(r'[,•|]')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      }
      return const [];
    }

    final carRentalMap = catData['car_rental'] is Map ? catData['car_rental'] as Map : null;
    final bikeRentalMap = catData['bike_rental'] is Map ? catData['bike_rental'] as Map : null;

    final apiBikeTypes = extractTypes(
      catData['available_bike_types'] ??
          catData['bike_types'] ??
          bikeRentalMap?['available_bike_types'] ??
          bikeRentalMap?['bike_types'],
    );
    final apiCarTypes = extractTypes(
      catData['available_car_types'] ??
          catData['car_types'] ??
          carRentalMap?['available_car_types'] ??
          carRentalMap?['car_types'],
    );
    final apiGenericTypes = extractTypes(
      catData['available_vehicle_types'] ??
          catData['vehicle_types_available'] ??
          catData['vehicle_types'],
    );

    final List<String> availableVehicleTypes;
    if (isAllFilter) {
      final List<String> combined = [...apiBikeTypes, ...apiCarTypes];
      if (combined.isEmpty && apiGenericTypes.isNotEmpty) {
        combined.addAll(apiGenericTypes);
      }
      availableVehicleTypes = combined.isNotEmpty
          ? combined
          : currentProvider.vehicleTypesAvailable;
    } else if (isBikeProvider) {
      if (apiBikeTypes.isNotEmpty) {
        availableVehicleTypes = apiBikeTypes;
      } else {
        availableVehicleTypes =
            currentProvider.vehicleTypesAvailable.where(_isBikeType).toList();
      }
    } else {
      if (apiCarTypes.isNotEmpty) {
        availableVehicleTypes = apiCarTypes;
      } else {
        availableVehicleTypes =
            currentProvider.vehicleTypesAvailable.where(_isCarType).toList();
      }
    }

    // Popular Vehicles / Fleet:
    // In "All" filter, show all vehicle listings (both cars and bikes)
    final rawBikes = catData['popular_bikes'] ??
        catData['popular_rental_bikes'] ??
        catData['bikes'] ??
        catData['available_bikes'] ??
        catData['bike_rental'];
    final List<RentalBikeModel> parsedBikes = _parseBikes(rawBikes);

    final rawCars = catData['popular_cars'] ??
        catData['popular_rental_cars'] ??
        catData['cars'] ??
        catData['available_cars'] ??
        catData['car_rental'];
    final List<RentalCarModel> parsedCars = _parseCars(rawCars);

    final List<RentalBikeModel> displayBikes;
    final List<RentalCarModel> displayCars;

    if (isAllFilter) {
      displayBikes = parsedBikes;
      displayCars = parsedCars;
    } else if (isExplicitBike || isBikeProvider) {
      displayBikes = parsedBikes;
      displayCars = const [];
    } else {
      displayCars = parsedCars;
      displayBikes = const [];
    }

    final dummyWorkshop = WorkshopModel(
      id: currentProvider.id,
      name: currentProvider.name,
      rating: currentProvider.rating,
      reviewCount: currentProvider.reviewCount,
      servicesOffered: currentProvider.vehicleTypesAvailable.join(', '),
      locationText: currentProvider.locationText,
      etaText: currentProvider.etaText,
      distanceText: currentProvider.distanceText,
      isOpen: currentProvider.isOpen,
      imagePath: currentProvider.imagePath,
      isVerified: true,
      phoneNumber: currentProvider.phoneNumber,
    );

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
              SharePlus.instance.share(
                ShareParams(
                  text: 'Check out ${currentProvider.name} on Yathra Care! Location: ${currentProvider.locationText}',
                ),
              );
            },
          ),
          Builder(
            builder: (context) {
              final wishlistItem = WishlistItemModel.fromRental(currentProvider);
              final isFav = ref.watch(wishlistProvider).any((i) => i.uniqueId == wishlistItem.uniqueId);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.sosRed : cs.onSurface,
                ),
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggleFavorite(wishlistItem);
                  ref.read(rentalProvidersProvider.notifier).toggleFavorite(currentProvider.id);
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image gallery banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: DetailImageGalleryBanner(
                  images: (data?.photos != null && data!.photos.isNotEmpty)
                      ? data.photos
                      : (currentProvider.imagePath.isNotEmpty &&
                              !currentProvider.imagePath.startsWith('assets/'))
                          ? [currentProvider.imagePath]
                          : (data?.thumbnailUrl != null &&
                                  data!.thumbnailUrl!.isNotEmpty)
                              ? [data!.thumbnailUrl!]
                              : [isBikeProvider ? AppImages.bike : AppImages.car],
                  title: displayName,
                  branchId: currentProvider.id,
                  categorySlug: 'rental',
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Title, Available, Rating, Location, Delivery Available & Red Time (Left) + Call & Distance (Right)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Block
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title + Available Badge
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      currentProvider.name,
                                      style: TextStyle(
                                        fontSize: 16.0,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6.0),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2F9E5),
                                      borderRadius: BorderRadius.circular(6.0),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.circle, size: 6.0, color: Color(0xFF06800B)),
                                        SizedBox(width: 3.0),
                                        Text(
                                          'Available',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF06800B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),

                              // Rating Row
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: AppColors.starGold, size: 15.0),
                                  const SizedBox(width: 2.0),
                                  Text(
                                    '${currentProvider.rating}',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '(${currentProvider.reviewCount} reviews)',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w400,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),

                              // Location Row with bxs_map
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    AppIcons.bxsMap,
                                    width: 13.0,
                                    height: 13.0,
                                    colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                  ),
                                  const SizedBox(width: 4.0),
                                  Expanded(
                                    child: Text(
                                      '${currentProvider.locationText} (${currentProvider.distanceText} away)',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: cs.onSurface,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6.0),

                              // Delivery Available & Red Time Row
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    if (currentProvider.deliveryAvailable) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE5F0FF),
                                          borderRadius: BorderRadius.circular(6.0),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.directions_car_outlined, size: 12.0, color: Color(0xFF0552EB)),
                                            SizedBox(width: 4.0),
                                            Text(
                                              'Delivery Available',
                                              style: TextStyle(
                                                fontSize: 10.0,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF0552EB),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8.0),
                                    ],
                                    Builder(
                                      builder: (context) {
                                        final timings = data?.timings;
                                        final String headerTimingText;
                                        if (timings != null && timings.is24x7) {
                                          headerTimingText = 'Open 24 Hours';
                                        } else if (timings != null && timings.closesAtText.isNotEmpty) {
                                          headerTimingText = timings.closesAtText;
                                        } else if (timings != null && timings.workingHours.isNotEmpty) {
                                          headerTimingText = timings.workingHours;
                                        } else if (currentProvider.closesAtText.isNotEmpty) {
                                          headerTimingText = currentProvider.closesAtText;
                                        } else if (currentProvider.workingHours.isNotEmpty) {
                                          headerTimingText = currentProvider.workingHours;
                                        } else {
                                          headerTimingText = '';
                                        }

                                        if (headerTimingText.isEmpty) {
                                          return const SizedBox.shrink();
                                        }

                                        return Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.access_time_outlined,
                                              size: 13.0,
                                              color: Color(0xFFE72A36),
                                            ),
                                            const SizedBox(width: 3.0),
                                            Text(
                                              headerTimingText,
                                              style: const TextStyle(
                                                fontSize: 11.0,
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xFFE72A36),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12.0),

                        // Right block: Call Button + Distance away with far_away icon
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                final phone = data?.contact.phone.isNotEmpty == true
                                    ? data!.contact.phone
                                    : currentProvider.phoneNumber;
                                CategoryDetailSectionsWidget.launchPhoneDialer(phone);
                              },
                              borderRadius: BorderRadius.circular(24.0),
                              child: Container(
                                width: 44.0,
                                height: 44.0,
                                decoration: BoxDecoration(
                                  color: cs.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.phone,
                                  color: cs.primary,
                                  size: 20.0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  AppIcons.farAway,
                                  width: 12.0,
                                  height: 12.0,
                                  colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                ),
                                const SizedBox(width: 3.0),
                                Text(
                                  currentProvider.distanceText,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24.0),

                    // About section
                    if (data?.about.isNotEmpty == true) ...[
                      Text(
                        'About $displayName',
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        data!.about,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: cs.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                    ],

                    // Working Schedule & Languages Details
                    Container(
                      padding: const EdgeInsets.all(14.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: cs.outline, width: 0.8),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined,
                                  size: 16.0, color: AppColors.primary),
                              const SizedBox(width: 10.0),
                              Text(
                                'Working Days',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                (data?.timings.workingDays.isNotEmpty == true && data!.timings.workingDays != 'Mon-Sun')
                                    ? data.timings.workingDays
                                    : (currentProvider.workingDays.isNotEmpty
                                        ? currentProvider.workingDays
                                        : (data?.timings.workingDays ?? 'Mon - Sun')),
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 18.0),
                          Row(
                            children: [
                              const Icon(Icons.access_time_outlined,
                                  size: 16.0, color: AppColors.primary),
                              const SizedBox(width: 10.0),
                              Text(
                                'Working Hours',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                (data?.timings.workingHours.isNotEmpty == true && data!.timings.workingHours != '09:00 AM - 06:00 PM')
                                    ? data.timings.workingHours
                                    : (currentProvider.workingHours.isNotEmpty
                                        ? currentProvider.workingHours
                                        : (data?.timings.workingHours ?? '09:00 AM - 08:00 PM')),
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                          if (languagesText.isNotEmpty) ...[
                            const Divider(height: 18.0),
                            Row(
                              children: [
                                const Icon(Icons.translate_outlined,
                                    size: 16.0, color: AppColors.primary),
                                const SizedBox(width: 10.0),
                                Text(
                                  'Languages Known',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                Flexible(
                                  child: Text(
                                    languagesText,
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // Available Vehicle Type Section (NO PRICE DETAILS)
                    if (availableVehicleTypes.isNotEmpty) ...[
                      Text(
                        'Available Vehicle Type',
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
                          children: availableVehicleTypes.map((type) {
                            final isBike = _isBikeType(type);

                            return Container(
                              margin: const EdgeInsets.only(right: 8.0),
                              padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 14.0),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(12.0),
                                border: Border.all(color: cs.outline, width: 0.8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Builder(
                                    builder: (context) {
                                      String? categoryIconPath;
                                      final keyLower = type.toLowerCase();
                                      if (keyLower.contains('hatchback')) {
                                        categoryIconPath = AppIcons.hatchback;
                                      } else if (keyLower.contains('sedan')) {
                                        categoryIconPath = AppIcons.sedan;
                                      } else if (keyLower.contains('suv')) {
                                        categoryIconPath = AppIcons.suv;
                                      }

                                      if (categoryIconPath != null) {
                                        final isSuv = keyLower.contains('suv');
                                        return SvgPicture.asset(
                                          categoryIconPath,
                                          width: isSuv ? 13.0 : 16.0,
                                          height: isSuv ? 13.0 : 16.0,
                                          colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                        );
                                      }

                                      return Icon(
                                        isBike ? Icons.motorcycle_outlined : Icons.directions_car_filled_outlined,
                                        size: 18.0,
                                        color: cs.onSurface,
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 8.0),
                                  Text(
                                    type,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 24.0),
                    ],

                    // Available Cars Section (when cars are available)
                    if (displayCars.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Popular Cars',
                            style: TextStyle(
                              fontSize: 15.0,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PopularCarsScreen(
                                    cars: displayCars,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'View More',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF0552EB),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8.0),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: displayCars.take(2).map((car) {
                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4.0),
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
                                  child: Container(
                                    color: cs.surface,
                                    child: AppAssetImage(
                                      path: car.imagePath,
                                      width: double.infinity,
                                      height: 100.0,
                                      fit: BoxFit.contain,
                                    ),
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
                                            if (car.fuelType.isNotEmpty) ...[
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
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24.0),
                  ],

                  // Available Bikes Section (when bikes are available)
                  if (displayBikes.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Available Bikes',
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: displayBikes.take(2).map((bike) {
                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4.0),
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
                                  child: Container(
                                    color: cs.surface,
                                    child: AppAssetImage(
                                      path: bike.imagePath,
                                      width: double.infinity,
                                      height: 100.0,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        bike.name,
                                        style: TextStyle(
                                          fontSize: 14.0,
                                          fontWeight: FontWeight.w700,
                                          color: cs.onSurface,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2.0),
                                      Text(
                                        '₹${bike.pricePerDay.toInt()} / day',
                                        style: const TextStyle(
                                          fontSize: 12.0,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF0552EB),
                                        ),
                                      ),
                                      const SizedBox(height: 6.0),
                                      SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: [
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
                                                  Icon(Icons.motorcycle_outlined, size: 12.0, color: cs.onSurfaceVariant),
                                                  const SizedBox(width: 4.0),
                                                  Text(
                                                    bike.category,
                                                    style: TextStyle(
                                                      fontSize: 10.0,
                                                      fontWeight: FontWeight.w600,
                                                      color: cs.onSurfaceVariant,
                                                    ),
                                                  ),
                                                ],
                                              ),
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
                                                    bike.fuelType,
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
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24.0),
                  ],

                    // Why Choose Section
                    Text(
                      'Why choose ${currentProvider.name}?',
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
                          _buildWhyChooseCard(context, AppIcons.verified, 'Well maintained Vehicle'),
                          const SizedBox(width: 8.0),
                          _buildWhyChooseCard(context, AppIcons.rupee, 'Best Price Guarantee'),
                          const SizedBox(width: 8.0),
                          _buildWhyChooseCard(context, AppIcons.customerSupport, '24/7 Support'),
                          const SizedBox(width: 8.0),
                          _buildWhyChooseCard(context, AppIcons.truck, 'Fuel Option'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    CategoryDetailSectionsWidget.buildWebsiteRow(context, data?.website),

                    if (data?.categorySpecificData != null && data!.categorySpecificData.isNotEmpty) ...[
                      CategoryDetailSectionsWidget.buildCategorySpecificSection(
                        context,
                        data.categorySpecificData,
                        excludedKeys: const {
                          'popular_cars',
                          'popular_bikes',
                          'available_car_types',
                          'available_bike_types',
                          'car_types',
                          'bike_types',
                        },
                      ),
                    ],

                    if (data?.paymentMethods != null && data!.paymentMethods.isNotEmpty) ...[
                      CategoryDetailSectionsWidget.buildPaymentMethodsRow(
                        context,
                        data.paymentMethods,
                      ),
                      const SizedBox(height: 16.0),
                    ],

                    // Customer Reviews
                    BranchDetailReviewPreviewWidget(
                      branchId: currentProvider.id,
                      branchName: displayName,
                      categorySlug: 'rental',
                      averageRating: displayRating,
                      totalReviews: displayReviewCount,
                      distribution: data?.ratingSummary.distribution ?? const RatingDistributionModel(),
                      reviewsPreview: data?.reviewsPreview ?? const BranchReviewsPreviewModel(),
                      workshop: dummyWorkshop,
                    ),
                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Fixed Bottom Actions: Directions & Whatsapp (using whatsapp.svg)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: cs.surface,
              border: Border(top: BorderSide(color: cs.outline, width: 0.5)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46.0,
                    child: OutlinedButton(
                      onPressed: () async {
                        final query = Uri.encodeComponent('${widget.provider.name}, ${widget.provider.locationText}');
                        final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF0552EB), width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        foregroundColor: const Color(0xFF0552EB),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppAssetImage(
                            path: AppIcons.direction,
                            width: 18.0,
                            height: 18.0,
                            color: Color(0xFF0552EB),
                          ),
                          SizedBox(width: 8.0),
                          Text(
                            'Directions',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0552EB),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: SizedBox(
                    height: 46.0,
                    child: ElevatedButton(
                      onPressed: () async {
                        await const LocationService().launchWhatsapp();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppAssetImage(
                            path: AppIcons.whatsapp,
                            width: 18.0,
                            height: 18.0,
                          ),

                          SizedBox(width: 8.0),
                          Text(
                            'Whatsapp',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppBottomNavBar(
            currentIndex: currentTab,
            onTapTab: (index) {
              ref.read(currentTabProvider.notifier).state = index;
              Navigator.pop(context);
            },
            onTapSos: () {},
          ),
        ],
      ),
    ),
  );
  }

  Widget _buildWhyChooseCard(BuildContext context, String iconPath, String label) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 92.0,
      height: 68.0,
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFFCFCFCF), width: 1.0),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFF0552EB), Color(0xFF0036A8)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(bounds),
              child: SvgPicture.asset(
                iconPath,
                width: 24.0,
                height: 24.0,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              label,
              style: TextStyle(
                fontSize: 8.0,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

}

