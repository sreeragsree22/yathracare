import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';

void main() {
  group('Vehicle Scrap Provider Features Tests', () {
    test('Vehicle Scrap service catalog matches User App services', () async {
      final repo = OnboardingRepositoryImpl();
      final catalog = await repo.getServiceCatalogForCategories({
        ServiceIdentifiers.vehicleScrap,
      });

      expect(catalog, isNotEmpty);
      final titles = catalog.map((s) => s.title).toList();
      expect(titles, contains('Scrap Car Collection'));
      expect(titles, contains('RC Cancellation'));
      expect(titles, contains('Best Price Guarantee'));
      expect(titles, contains('Free Towing Service'));
    });

    test('ServiceIdentifiers correctly identifies vehicle scrap', () {
      expect(ServiceIdentifiers.isVehicleScrap('vehicle_scrap'), isTrue);
      expect(ServiceIdentifiers.isVehicleScrap('vehicle-scrap'), isTrue);
      expect(ServiceIdentifiers.isVehicleScrap('scrap'), isTrue);
      expect(ServiceIdentifiers.isVehicleScrap('workshop'), isFalse);
    });
  });
}
