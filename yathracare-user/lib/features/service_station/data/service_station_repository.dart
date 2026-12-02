import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/service_station/data/models/service_station_model.dart';

class ServiceStationRepository {
  final DioClient dioClient;

  ServiceStationRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<ServiceStationModel>> fetchServiceStations() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.serviceStations);
    return getMockServiceStations();
  }

  List<ServiceStationModel> getMockServiceStations() {
    return const [
      ServiceStationModel(
        id: 'ss1',
        name: 'ABC Auto Service Center',
        logoPath: AppImages.serviceCentre,
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 12,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43210',
        openingHours: '08:00 AM - 08:00 PM',
        priceStartsFrom: 120.0,
        servicesOffered: ['General Service', 'Vehicle Wash', 'AC Repair', 'Engine Repair', 'Tyre Service'],
        priceMatrix: {
          'General Service': 499.0,
          'Oil Change': 399.0,
          'Wheel Alignment': 699.0,
          'AC Service': 799.0,
          'Engine Diagnostics': 999.0,
          'Brake Repair': 549.0,
          'Car Wash & Wax': 299.0,
        },
        amenities: ['Restroom', 'Air Filling', 'Waiting Lounge', 'Drinking Water'],
        highlights: ['24x7 Service', 'Digital Payments', 'Clean Washroom'],
        aboutText: 'ABC Auto Service Station offers complete car care solutions with advanced equipment and certified technicians',
        photoCount: 10,
        etaText: '5 mins',
        closesAtText: 'Closes at 08:00 PM',
        isVerified: true,
        supportedBrands: ['Suzuki', 'Tata', 'Honda', 'Toyota', 'BMW', 'Kia'],
      ),
      ServiceStationModel(
        id: 'ss2',
        name: 'ABC Auto Service Center',
        logoPath: AppImages.serviceCentre,
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 12,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43211',
        openingHours: '08:00 AM - 08:00 PM',
        priceStartsFrom: 150.0,
        servicesOffered: ['General Service', 'Vehicle Wash', 'Tyre Service'],
        priceMatrix: {
          'General Service': 499.0,
          'Oil Change': 399.0,
          'Wheel Alignment': 699.0,
          'AC Service': 799.0,
        },
        amenities: ['Restroom', 'Drinking Water'],
        highlights: ['Quick Service', 'Card Accepted'],
        aboutText: 'ABC Auto Service Station offers complete car care solutions with advanced equipment and certified technicians',
        photoCount: 10,
        etaText: '5 mins',
        closesAtText: 'Closes at 08:00 PM',
        isVerified: true,
        supportedBrands: ['Suzuki', 'Tata', 'Honda', 'Toyota', 'BMW', 'Kia'],
      ),
      ServiceStationModel(
        id: 'ss3',
        name: 'ABC Auto Service Center',
        logoPath: AppImages.serviceCentre,
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 12,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43212',
        openingHours: '08:00 AM - 08:00 PM',
        priceStartsFrom: 180.0,
        servicesOffered: ['General Service', 'Vehicle Wash', 'Engine Repair'],
        priceMatrix: {
          'General Service': 499.0,
          'Oil Change': 399.0,
          'Wheel Alignment': 699.0,
          'AC Service': 799.0,
        },
        amenities: ['Restroom', 'Waiting Lounge', 'AC Lounge'],
        highlights: ['Expert Mechanics', 'Warranty on Parts'],
        aboutText: 'ABC Auto Service Station offers complete car care solutions with advanced equipment and certified technicians',
        photoCount: 10,
        etaText: '5 mins',
        closesAtText: 'Closes at 08:00 PM',
        isVerified: true,
        supportedBrands: ['Suzuki', 'Tata', 'Honda', 'Toyota', 'BMW', 'Kia'],
      ),
    ];
  }

}
