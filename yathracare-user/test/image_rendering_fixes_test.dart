import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/detail_image_gallery_banner.dart';
import 'package:yathra_care/core/widgets/full_screen_image_gallery_viewer.dart';
import 'package:yathra_care/features/accessories/data/models/accessory_shop_model.dart';
import 'package:yathra_care/features/accessories/presentation/widgets/accessory_shop_card_widget.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_centre_model.dart';
import 'package:yathra_care/features/brands/presentation/widgets/brand_service_centre_card.dart';
import 'package:yathra_care/features/drivers/data/models/driver_model.dart';
import 'package:yathra_care/features/drivers/presentation/screens/driver_details_screen.dart';
import 'package:yathra_care/features/drivers/providers/drivers_providers.dart';
import 'package:yathra_care/features/rentals/data/models/rental_provider_model.dart';
import 'package:yathra_care/features/rentals/presentation/widgets/rental_card_widget.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/taxi_service/data/models/taxi_model.dart';
import 'package:yathra_care/features/taxi_service/presentation/screens/taxi_details_screen.dart';

void main() {
  group('DetailImageGalleryBanner', () {
    testWidgets('renders placeholder instead of stretched AppIcons.home when images are empty', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: DetailImageGalleryBanner(images: []),
            ),
          ),
        ),
      );

      expect(find.text('No photos available'), findsOneWidget);
      expect(find.byIcon(Icons.photo_library_outlined), findsOneWidget);
      expect(find.byType(AspectRatio), findsOneWidget);
    });

    testWidgets('renders swipeable PageView with AspectRatio(16/10) and opens FullScreenImageGalleryViewer', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: DetailImageGalleryBanner(
                images: ['assets/images/car.png', 'assets/images/bike.png'],
                title: 'Test Gallery',
              ),
            ),
          ),
        ),
      );

      expect(find.text('1/2'), findsOneWidget);
      expect(find.byType(AspectRatio), findsOneWidget);

      await tester.tap(find.byIcon(Icons.fullscreen_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(FullScreenImageGalleryViewer), findsOneWidget);
    });
  });

  group('Listing Card Square Image Dimensions & Shared Widget Usage', () {
    testWidgets('AccessoryShopCardWidget uses 110x110 BoxFit.contain', (tester) async {
      const shop = AccessoryShopModel(
        id: 'acc_1',
        name: 'Auto Craft',
        locationText: 'TVM',
        distanceText: '1 km',
        closesAtText: '09:00 AM - 08:00 PM',
        rating: '4.5',
        reviewCount: '10',
        imagePath: 'assets/images/car.png',
        isOpen: true,
        isFavorite: false,
        servicesOffered: ['LED Lights'],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: AccessoryShopCardWidget(shop: shop, onTap: () {}, onTapCall: () {}),
            ),
          ),
        ),
      );

      final img = tester.widget<AppAssetImage>(find.byType(AppAssetImage).first);
      expect(img.width, 110.0);
      expect(img.height, 110.0);
      expect(img.fit, BoxFit.contain);
    });

    testWidgets('RentalCardWidget uses 110x110 BoxFit.contain', (tester) async {
      const provider = RentalProviderModel(
        id: 'rent_1',
        name: 'DriveX',
        imagePath: 'assets/images/car.png',
        rating: 4.8,
        reviewCount: 12,
        distanceText: '2 km',
        locationText: 'TVM',
        phoneNumber: '+91 99999 00000',
        openingHours: '09:00 AM - 08:00 PM',
        etaText: '5 mins',
        isOpen: true,
        vehicleTypesAvailable: ['SUV'],
        priceMatrix: {},
        deliveryAvailable: true,
        photoCount: 1,
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: RentalCardWidget(
                provider: provider,
                onTapCall: () {},
                onTapView: () {},
                onTapFavorite: () {},
              ),
            ),
          ),
        ),
      );

      final img = tester.widget<AppAssetImage>(find.byType(AppAssetImage).first);
      expect(img.width, 110.0);
      expect(img.height, 110.0);
      expect(img.fit, BoxFit.contain);
    });

    testWidgets('BrandServiceCentreCard uses shared AppAssetImage', (tester) async {
      const centre = BrandServiceCentreModel(
        id: 'b_1',
        name: 'Honda Service',
        location: 'TVM',
        distanceText: '1.2 km',
        rating: 4.7,
        reviewCount: 30,
        isOpen: true,
        photoUrl: 'assets/images/car.png',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BrandServiceCentreCard(item: centre, onTap: () {}),
          ),
        ),
      );

      expect(find.byType(AppAssetImage), findsOneWidget);
    });
  });

  group('TaxiDetailsScreen & DriverDetailsScreen Galleries', () {
    testWidgets('TaxiDetailsScreen renders DetailImageGalleryBanner when data.photos is non-empty', (tester) async {
      const taxi = TaxiModel(
        id: 'taxi_img_1',
        name: 'Quick Cab',
        rating: 4.6,
        category: 'Sedan',
        seatsCount: 4,
        distanceText: '1 km',
        etaText: '5 mins',
        imagePath: 'assets/images/car.png',
        driverName: 'Ravi',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'taxi_service', branchId: 'taxi_img_1'),
            ).overrideWith(
              (ref) async => BranchDetailsResponse(
                success: true,
                message: 'OK',
                data: BranchDetailsData.fromJson({
                  'id': 'taxi_img_1',
                  'branch_id': 'taxi_img_1',
                  'name': 'Quick Cab',
                  'photos': ['assets/images/car.png', 'assets/images/bike.png'],
                }),
              ),
            ),
          ],
          child: const MaterialApp(
            home: TaxiDetailsScreen(taxi: taxi),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DetailImageGalleryBanner), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
    });

    testWidgets('DriverDetailsScreen uses data.photos and opens FullScreenImageGalleryViewer without dummyWorkshop', (tester) async {
      const driver = DriverModel(
        id: 'drv_1',
        name: 'Suresh',
        logoPath: 'assets/images/car.png',
        imagePath: 'assets/images/car.png',
        rating: 4.8,
        reviewCount: 20,
        distanceText: '1 km',
        locationText: 'TVM',
        phoneNumber: '+91 99999 00000',
        openingHours: '09:00 AM - 08:00 PM',
        servicesOffered: ['Local Driver'],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            driversServicesProvider.overrideWith((ref) => [driver]),
            categoryBranchDetailsProvider(
              (categorySlug: 'drivers', branchId: 'drv_1'),
            ).overrideWith(
              (ref) async => BranchDetailsResponse(
                success: true,
                message: 'OK',
                data: BranchDetailsData.fromJson({
                  'id': 'drv_1',
                  'branch_id': 'drv_1',
                  'name': 'Suresh',
                  'photos': ['assets/images/car.png', 'assets/images/bike.png'],
                }),
              ),
            ),
          ],
          child: const MaterialApp(
            home: DriverDetailsScreen(serviceId: 'drv_1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1/2'), findsOneWidget);
      await tester.tap(find.text('1/2'));
      await tester.pumpAndSettle();

      expect(find.byType(FullScreenImageGalleryViewer), findsOneWidget);
    });
  });
}
