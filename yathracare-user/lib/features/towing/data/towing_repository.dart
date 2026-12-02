import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/towing/data/models/towing_service_model.dart';

class TowingRepository {
  final DioClient dioClient;

  TowingRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<TowingServiceModel>> fetchTowingServices() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.towingServices);
    return getMockTowingServices();
  }

  List<TowingServiceModel> getMockTowingServices() {
    return const [
      TowingServiceModel(
        id: 'tow_1',
        name: 'FastTow Services',
        logoPath: '',
        imagePath: AppImages.towing,
        rating: 4.9,
        reviewCount: 240,
        distanceText: '1.8 km Away',
        locationText: 'Athani Lane, Venjaramoodu, Kerala, 695015',
        phoneNumber: '+91 9847583920',
        servicesOffered: ['Car Towing', 'Bike Recovery', 'Accident Recovery'],
        startingPrice: 799,
        vehiclePrices: {
          'Hatchback': 799,
          'Sedan': 999,
          'SUV': 1299,
          'Luxury': 1699,
          'Heavy Vehicle': 1899,
        },
        isAvailable: true,
        isFavorite: false,
        is24x7: true,
        isTruck: true,
        isCar: true,
        licenseAndInsured: 'License & Insured',
        expertStaff: '10+ people',
        serviceArea: '15km',
      ),
      TowingServiceModel(
        id: 'tow_2',
        name: 'QuickTow Recovery',
        logoPath: '',
        imagePath: AppImages.towing,
        rating: 4.7,
        reviewCount: 112,
        distanceText: '2.5 km Away',
        locationText: 'MG Road, Kowdiar, Trivandrum, Kerala, 695003',
        phoneNumber: '+91 9847583921',
        servicesOffered: ['Car Towing', 'Bike Recovery'],
        startingPrice: 699,
        vehiclePrices: {
          'Hatchback': 699,
          'Sedan': 899,
          'SUV': 1199,
          'Luxury': 1499,
          'Heavy Vehicle': 1699,
        },
        isAvailable: true,
        isFavorite: false,
        is24x7: true,
        isTruck: false,
        isCar: true,
        licenseAndInsured: 'Licensed Company',
        expertStaff: '5+ people',
        serviceArea: '10km',
      ),
      TowingServiceModel(
        id: 'tow_3',
        name: 'Highway Towing Co.',
        logoPath: '',
        imagePath: AppImages.towing,
        rating: 4.5,
        reviewCount: 88,
        distanceText: '3.8 km Away',
        locationText: 'Technopark Phase 3, Kazhakoottam, Trivandrum, 695581',
        phoneNumber: '+91 9847583922',
        servicesOffered: ['Car Towing', 'Accident Recovery'],
        startingPrice: 899,
        vehiclePrices: {
          'Hatchback': 899,
          'Sedan': 1099,
          'SUV': 1399,
          'Luxury': 1799,
          'Heavy Vehicle': 2199,
        },
        isAvailable: false,
        isFavorite: false,
        is24x7: false,
        isTruck: true,
        isCar: false,
        licenseAndInsured: 'Government Approved',
        expertStaff: '8+ people',
        serviceArea: '25km',
      ),
    ];
  }
}
