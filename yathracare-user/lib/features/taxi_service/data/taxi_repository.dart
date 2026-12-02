import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/taxi_service/data/models/taxi_model.dart';

class TaxiRepository {
  final DioClient dioClient;

  TaxiRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<TaxiModel>> fetchTaxiCabs() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.taxiCabs);
    return getMockTaxiCabs();
  }

  Future<TaxiPartnerModel> fetchTaxiPartner(String partnerId) async {
    // Backend API Integration point:
    // final response = await dioClient.client.get('${ApiEndpoints.taxiPartners}/$partnerId');
    return getMockTaxiPartner(partnerId);
  }

  List<TaxiModel> getMockTaxiCabs() {
    return const [
      TaxiModel(
        id: 'tx1',
        name: 'Quick Cabs',
        rating: 4.8,
        category: 'Sedan',
        seatsCount: 4,
        distanceText: '0.4 km',
        etaText: '2 min',
        imagePath: AppImages.car,
        driverName: 'Quick Cab Partner',
        isAvailable: true,
        locationText: 'MG Road, Trivandrum',
      ),
      TaxiModel(
        id: 'tx2',
        name: 'City Ride',
        rating: 4.4,
        category: 'Hatchback',
        seatsCount: 4,
        distanceText: '0.5 km',
        etaText: '3 min',
        imagePath: AppImages.car,
        driverName: 'City Ride Partner',
        isAvailable: true,
        locationText: 'Pattom Junction, Trivandrum',
      ),
      TaxiModel(
        id: 'tx3',
        name: 'Metro Taxis',
        rating: 4.3,
        category: 'Sedan',
        seatsCount: 4,
        distanceText: '0.7 km',
        etaText: '4 min',
        imagePath: AppImages.car,
        driverName: 'Metro Taxi Partner',
        isAvailable: true,
        locationText: 'Kazhakkoottam, Trivandrum',
      ),
      TaxiModel(
        id: 'tx4',
        name: 'Go Cab',
        rating: 4.5,
        category: 'SUV',
        seatsCount: 7,
        distanceText: '1.0 km',
        etaText: '5 min',
        imagePath: AppImages.car,
        driverName: 'Go Cab Partner',
        isAvailable: true,
        locationText: 'East Fort, Trivandrum',
      ),
    ];
  }

  TaxiPartnerModel getMockTaxiPartner(String partnerId) {
    return const TaxiPartnerModel(
      id: 'p1',
      name: 'Quick Cab',
      rating: 4.8,
      imagePath: AppImages.mechanicAvatar,
      phoneNumber: '+91 98765 43210',
      isVerified: true,
      locationText: 'Central Station Road, Thampanoor, Trivandrum - 695001',
      vehicles: [
        TaxiVehicleModel(
          id: 'tv1',
          name: 'Maruti Dzire',
          rating: 4.8,
          licensePlate: 'KL 01 AB 1234',
          category: 'Sedan',
          color: 'White',
          distanceText: '1 km away',
          isAvailable: true,
          imagePath: AppImages.car,
          locationText: 'Thampanoor, Trivandrum',
        ),
        TaxiVehicleModel(
          id: 'tv2',
          name: 'Hyundai i20',
          rating: 4.7,
          licensePlate: 'KL 01 CD 5678',
          category: 'Hatchback',
          color: 'Silver',
          distanceText: '1.5 km away',
          isAvailable: false,
          imagePath: AppImages.car,
          locationText: 'Pattom, Trivandrum',
        ),
        TaxiVehicleModel(
          id: 'tv3',
          name: 'Kia Seltos',
          rating: 4.9,
          licensePlate: 'KL 01 EF 9012',
          category: 'SUV',
          color: 'Black',
          distanceText: '2 km away',
          isAvailable: true,
          imagePath: AppImages.car,
          locationText: 'Kazhakkoottam, Trivandrum',
        ),
      ],
    );
  }
}
