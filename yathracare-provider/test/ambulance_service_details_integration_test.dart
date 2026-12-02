import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/ambulance_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/service_details/data/models/service_details_model.dart';
import 'package:yathracare_provider/features/service_details/data/service_details_repository.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/ambulance_service_details_section.dart';

void main() {
  group('Ambulance Business Details Model & Serialization Tests', () {
    test('1. Parses complete updated backend payload with all fields', () {
      final json = {
        'id': 101,
        'provider_id': 50,
        'branch_id': 'branch_amb_001',
        'business_name': 'Metro Emergency Ambulance Care',
        'owner_name': 'Dr. Sarah Connor',
        'email': 'metro.ambulance@example.com',
        'contact_number': '+91 9876543210',
        'whatsapp_number': '+91 9876543211',
        'contact_numbers': ['+91 9876543210', '+91 9876543212', '+91 9876543210'],
        'whatsapp_numbers': ['+91 9876543211', '+91 9876543211'],
        'working_days': 'Mon-Sun',
        'working_hours': '24 Hours',
        'is_24x7_available': false,
        'service_area': 'Greater Kochi Region',
        'service_radius': '15km',
        'ambulance_types': ['Emergency Ambulance', 'ICU on Wheels', 'Neonatal Ambulance'],
        'services_offered': ['Oxygen Support', 'Basic Life Support (BLS)', 'Advanced Life Support (ALS)'],
        'address': 'Door 45/A, Medical College Road, Kalamassery',
        'landmark': 'Opposite Metro Pillar 350',
      };

      final model = AmbulanceBusinessDetailsModel.fromJson(json);

      expect(model.id, equals(101));
      expect(model.providerId, equals(50));
      expect(model.branchId, equals('branch_amb_001'));
      expect(model.businessName, equals('Metro Emergency Ambulance Care'));
      expect(model.ownerName, equals('Dr. Sarah Connor'));
      expect(model.email, equals('metro.ambulance@example.com'));
      expect(model.contactNumber, equals('+91 9876543210'));
      expect(model.whatsappNumber, equals('+91 9876543211'));
      // Deduplicated contact and whatsapp numbers
      expect(model.contactNumbers, equals(['+91 9876543210', '+91 9876543212']));
      expect(model.whatsappNumbers, equals(['+91 9876543211']));
      expect(model.workingDays, equals('Mon-Sun'));
      expect(model.workingHours, equals('24 Hours'));
      expect(model.is24x7Available, isFalse);
      expect(model.serviceArea, equals('Greater Kochi Region'));
      expect(model.serviceRadius, equals('15km'));
      expect(model.ambulanceTypes, equals(['Emergency Ambulance', 'ICU on Wheels', 'Neonatal Ambulance']));
      expect(model.servicesOffered, equals(['Oxygen Support', 'Basic Life Support (BLS)', 'Advanced Life Support (ALS)']));
      expect(model.address, equals('Door 45/A, Medical College Road, Kalamassery'));
      expect(model.landmark, equals('Opposite Metro Pillar 350'));
    });

    test('2. Preserves is_24x7_available: false explicitly and does not treat it as null', () {
      final jsonFalse = {
        'business_name': 'City Ambulance',
        'is_24x7_available': false,
      };
      final modelFalse = AmbulanceBusinessDetailsModel.fromJson(jsonFalse);
      expect(modelFalse.is24x7Available, isFalse);

      final jsonTrue = {
        'business_name': 'City Ambulance',
        'is_24x7_available': true,
      };
      final modelTrue = AmbulanceBusinessDetailsModel.fromJson(jsonTrue);
      expect(modelTrue.is24x7Available, isTrue);

      final jsonNull = {
        'business_name': 'City Ambulance',
      };
      final modelNull = AmbulanceBusinessDetailsModel.fromJson(jsonNull);
      expect(modelNull.is24x7Available, isNull);
    });

    test('3. Converts AmbulanceBusinessDetailsModel to ServiceBusinessDetailsModel accurately', () {
      const model = AmbulanceBusinessDetailsModel(
        id: 202,
        branchId: 'branch_amb_002',
        businessName: 'Apex Ambulance Services',
        ownerName: 'Dr. John Doe',
        email: 'apex@example.com',
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543211'],
        workingDays: 'Mon-Sat',
        workingHours: '08:00 AM - 08:00 PM',
        is24x7Available: false,
        serviceRadius: '10km',
        serviceArea: 'Kakkanad',
        ambulanceTypes: ['Emergency Ambulance', 'Patient Transport'],
        servicesOffered: ['First Aid', 'Oxygen Support'],
        address: 'Civil Station Road, Kakkanad',
        landmark: 'Near Seaport Airport Road',
      );

      final sModel = model.toServiceBusinessDetailsModel();
      expect(sModel.branchId, equals('branch_amb_002'));
      expect(sModel.businessName, equals('Apex Ambulance Services'));
      expect(sModel.ownerName, equals('Dr. John Doe'));
      expect(sModel.email, equals('apex@example.com'));
      expect(sModel.ambulanceTypes, equals(['Emergency Ambulance', 'Patient Transport']));
      expect(sModel.servicesOffered, equals(['First Aid', 'Oxygen Support']));
      expect(sModel.is24x7Available, isFalse);
      expect(sModel.serviceRadius, equals('10km'));
      expect(sModel.serviceArea, equals('Kakkanad'));
      expect(sModel.rawServiceData?['is_24x7_available'], isFalse);
    });

    test('4. OnboardingBusinessDetailModel parses ambulance-specific fields from service_data', () {
      final json = {
        'id': 1,
        'branch_id': 'branch_amb_003',
        'category_id': 'ambulance',
        'business_name': 'Lifeline Ambulance',
        'owner_name': 'Jane Smith',
        'service_data': {
          'ambulance_types': ['Mortuary Ambulance', 'Emergency Ambulance'],
          'services_offered': ['Freezer Box', 'Emergency Transfer'],
          'is_24x7_available': false,
          'service_radius': '25km',
        },
      };

      final onboardingDetail = OnboardingBusinessDetailModel.fromJson(json);
      final sModel = onboardingDetail.toServiceBusinessDetailsModel();

      expect(sModel.branchId, equals('branch_amb_003'));
      expect(sModel.businessName, equals('Lifeline Ambulance'));
      expect(sModel.ambulanceTypes, equals(['Mortuary Ambulance', 'Emergency Ambulance']));
      expect(sModel.servicesOffered, equals(['Freezer Box', 'Emergency Transfer']));
      expect(sModel.is24x7Available, isFalse);
      expect(sModel.serviceRadius, equals('25km'));
    });
  });

  group('Service Details Repository & Category Isolation Tests', () {
    test('5. ApiServiceDetailsRepository supports services offered for ambulance', () {
      final repo = ApiServiceDetailsRepository();
      expect(repo.supportsServicesOffered(ServiceIdentifiers.ambulance), isTrue);
      expect(repo.supportsServicesOffered(ServiceIdentifiers.vehicleCare), isTrue);
      expect(repo.supportsServicesOffered(ServiceIdentifiers.workshop), isTrue);
    });

    test('6. ApiServiceDetailsRepository populates categorySpecificFields for ambulance', () {
      final repo = ApiServiceDetailsRepository();

      const onboardingDetails = ServiceBusinessDetailsModel(
        branchId: 'branch_amb_004',
        businessName: 'FastCare Ambulance',
        ownerName: 'Robert Langdon',
        email: 'robert@fastcare.org',
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543211'],
        workingDays: 'All Days',
        workingHours: '24 Hours',
        is24x7Available: false,
        serviceRadius: '12km',
        serviceArea: 'Central Kochi',
        address: 'MG Road 101',
        landmark: 'Near Hospital',
        ambulanceTypes: ['Advanced Life Support'],
        servicesOffered: ['Ventilator', 'Defibrillator'],
      );

      final details = repo.getServiceDetails(
        categoryId: ServiceIdentifiers.ambulance,
        effectiveBranchId: 'branch_amb_004',
        onboardingDetails: onboardingDetails,
      );

      final fields = details.categorySpecificFields;
      expect(fields['business_name'], equals('FastCare Ambulance'));
      expect(fields['owner_name'], equals('Robert Langdon'));
      expect(fields['email'], equals('robert@fastcare.org'));
      expect(fields['ambulance_types'], equals(['Advanced Life Support']));
      expect(fields['services_offered'], equals(['Ventilator', 'Defibrillator']));
      expect(fields['is_24x7_available'], isFalse);
      expect(fields['service_radius'], equals('12km'));
      expect(fields['service_area'], equals('Central Kochi'));
      expect(fields['address'], equals('MG Road 101'));
      expect(fields['landmark'], equals('Near Hospital'));
      expect(fields['working_days'], equals('All Days'));
      expect(fields['working_hours'], equals('24 Hours'));
      expect(fields['contact_numbers'], equals(['9876543210']));
      expect(fields['whatsapp_numbers'], equals(['9876543211']));

      // Services offered list on details model itself
      expect(details.servicesOffered.map((s) => s.title).toList(),
          equals(['Ventilator', 'Defibrillator']));
    });

    test('7. Branch isolation: different branches return distinct details', () {
      final repo = ApiServiceDetailsRepository();

      const branch1Details = ServiceBusinessDetailsModel(
        branchId: 'branch_1',
        businessName: 'Kochi Ambulance Branch',
        serviceRadius: '10km',
        is24x7Available: true,
      );

      const branch2Details = ServiceBusinessDetailsModel(
        branchId: 'branch_2',
        businessName: 'Aluva Ambulance Branch',
        serviceRadius: '30km',
        is24x7Available: false,
      );

      final res1 = repo.getServiceDetails(
        categoryId: ServiceIdentifiers.ambulance,
        effectiveBranchId: 'branch_1',
        onboardingDetails: branch1Details,
      );

      final res2 = repo.getServiceDetails(
        categoryId: ServiceIdentifiers.ambulance,
        effectiveBranchId: 'branch_2',
        onboardingDetails: branch2Details,
      );

      expect(res1.serviceName, equals('Kochi Ambulance Branch'));
      expect(res1.categorySpecificFields['service_radius'], equals('10km'));
      expect(res1.categorySpecificFields['is_24x7_available'], isTrue);

      expect(res2.serviceName, equals('Aluva Ambulance Branch'));
      expect(res2.categorySpecificFields['service_radius'], equals('30km'));
      expect(res2.categorySpecificFields['is_24x7_available'], isFalse);
    });
  });

  group('AmbulanceServiceDetailsSection Widget Tests', () {
    testWidgets('8. Renders all 5 sections with complete data and 24/7 Available: false',
        (tester) async {
      final details = ServiceDetailsModel(
        categoryId: ServiceIdentifiers.ambulance,
        serviceName: 'Metro Ambulance Service',
        rating: 4.8,
        ratingCount: 15,
        locationText: 'Medical Road, Kochi',
        categorySpecificFields: {
          'business_name': 'Metro Ambulance Service',
          'owner_name': 'Dr. Sarah Connor',
          'email': 'sarah@metroambulance.com',
          'ambulance_types': ['Emergency Ambulance', 'Neonatal Ambulance'],
          'services_offered': ['Oxygen Support', 'Cardiac Monitor'],
          'service_radius': '20km',
          'address': 'Door 45/A, Medical Road, Kochi',
          'landmark': 'Near City Hospital',
          'is_24x7_available': false,
          'working_days': 'Mon-Sun',
          'working_hours': '06:00 AM - 10:00 PM',
          'contact_numbers': ['+91 9876543210', '+91 9876543212'],
          'whatsapp_numbers': ['+91 9876543211'],
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AmbulanceServiceDetailsSection(details: details),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Section 1: Business Information
      expect(find.text('Business Information'), findsOneWidget);
      expect(find.text('Metro Ambulance Service'), findsOneWidget);
      expect(find.text('Dr. Sarah Connor'), findsOneWidget);
      expect(find.text('sarah@metroambulance.com'), findsOneWidget);

      // Section 2: Ambulance Services
      expect(find.text('Ambulance Services'), findsOneWidget);
      expect(find.text('Emergency Ambulance'), findsOneWidget);
      expect(find.text('Neonatal Ambulance'), findsOneWidget);
      expect(find.text('Oxygen Support'), findsOneWidget);
      expect(find.text('Cardiac Monitor'), findsOneWidget);

      // Section 3: Service Coverage
      expect(find.text('Service Coverage'), findsOneWidget);
      expect(find.text('20km'), findsOneWidget);
      expect(find.text('Door 45/A, Medical Road, Kochi'), findsOneWidget);
      expect(find.text('Near City Hospital'), findsOneWidget);

      // Section 4: Availability - Explicitly verify 'Not available' for false
      expect(find.text('Availability'), findsOneWidget);
      expect(find.text('24/7 Availability:'), findsOneWidget);
      expect(find.text('Not available'), findsOneWidget);
      expect(find.text('Mon-Sun'), findsOneWidget);
      expect(find.text('06:00 AM - 10:00 PM'), findsOneWidget);

      // Section 5: Contact Information
      expect(find.text('Contact Information'), findsOneWidget);
      expect(find.text('+91 9876543210'), findsOneWidget);
      expect(find.text('+91 9876543212'), findsOneWidget);
      expect(find.text('+91 9876543211'), findsOneWidget);
    });

    testWidgets('9. Renders 24/7 Availability: Available when true', (tester) async {
      final details = ServiceDetailsModel(
        categoryId: ServiceIdentifiers.ambulance,
        serviceName: '24x7 Ambulance Care',
        categorySpecificFields: {
          'business_name': '24x7 Ambulance Care',
          'is_24x7_available': true,
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AmbulanceServiceDetailsSection(details: details),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Availability'), findsOneWidget);
      expect(find.text('24/7 Availability:'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Not available'), findsNothing);
    });

    testWidgets('10. Empty optional fields do not render empty cards or broken layouts',
        (tester) async {
      final details = ServiceDetailsModel(
        categoryId: ServiceIdentifiers.ambulance,
        serviceName: '',
        categorySpecificFields: {
          // Minimal fields only: No owner, no email, no types, no radius, etc.
          'business_name': 'Bare Minimum Ambulance',
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AmbulanceServiceDetailsSection(details: details),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Only Business Information should be rendered
      expect(find.text('Business Information'), findsOneWidget);
      expect(find.text('Bare Minimum Ambulance'), findsOneWidget);

      // Other sections should NOT create empty UI cards
      expect(find.text('Ambulance Services'), findsNothing);
      expect(find.text('Service Coverage'), findsNothing);
      expect(find.text('Availability'), findsNothing);
      expect(find.text('Contact Information'), findsNothing);
    });
  });
}
