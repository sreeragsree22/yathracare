import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/mechanic/data/models/mechanic_personal_info_model.dart';
import 'package:yathracare_provider/features/mechanic/data/models/mechanic_specialization_model.dart';
import 'package:yathracare_provider/features/mechanic/providers/mechanic_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  group('Mechanic Provider Features Tests', () {
    test('MechanicPersonalInfoModel has contact, whatsapp, and workAreaName',
        () {
      const model = MechanicPersonalInfoModel(
        fullName: 'Arun Test',
        contactNumber: '9876543210',
        whatsappNumber: '9876543210',
        workAreaName: 'Kochi Central',
      );

      expect(model.contactNumber, '9876543210');
      expect(model.whatsappNumber, '9876543210');
      expect(model.workAreaName, 'Kochi Central');
    });

    test('MechanicSpecializationModel has vehicleCategories', () {
      const spec = MechanicSpecializationModel(
        vehicleCategories: {
          'Four Wheeler / Car',
          'Two Wheeler / Bike',
          'Commercial Vehicle',
        },
      );

      expect(spec.vehicleCategories, contains('Four Wheeler / Car'));
      expect(spec.vehicleCategories, contains('Two Wheeler / Bike'));
      expect(spec.vehicleCategories, contains('Commercial Vehicle'));
    });

    test(
        'MechanicNotifier updates contact, whatsapp, workArea, and vehicleCategories',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final personalNotifier =
          container.read(mechanicPersonalInfoProvider.notifier);
      personalNotifier.updateContactNumber('9123456780');
      personalNotifier.updateWhatsappNumber('9123456780');
      personalNotifier.updateWorkAreaName('Edappally');

      final personalState = container.read(mechanicPersonalInfoProvider);
      expect(personalState.contactNumber, '9123456780');
      expect(personalState.whatsappNumber, '9123456780');
      expect(personalState.workAreaName, 'Edappally');

      final specNotifier =
          container.read(mechanicSpecializationProvider.notifier);
      specNotifier.addCustomVehicleCategory('Electric Supercar');
      final specState = container.read(mechanicSpecializationProvider);
      expect(specState.vehicleCategories, contains('Electric Supercar'));
    });
  });
}
