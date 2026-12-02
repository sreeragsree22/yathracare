import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/fuel/data/models/fuel_station_model.dart';

class FuelRepository {
  final DioClient dioClient;

  FuelRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<FuelStationModel>> fetchFuelStations() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.fuelStations);
    return getMockFuelStations();
  }

  List<FuelStationModel> getMockFuelStations() {
    return const [
      FuelStationModel(
        id: 'fs1',
        name: 'Indian Oil Petrol Pump',
        logoPath: AppImages.oil,
        imagePath: AppImages.oil,
        rating: 4.8,
        reviewCount: 512,
        isOpen: true,
        isOpenText: 'Open Now',
        distanceText: '1.2 km Away',
        etaText: '3 mins',
        locationText: 'Athani Lane, Venjaramoodu, Kerala, 695015',
        petrolPrice: 110.0,
        dieselPrice: 89.20,
        cngPrice: 74.20,
        petrolInStock: true,
        dieselInStock: false,
        cngInStock: true,
        amenities: ['Restroom', 'Vehicle Wash', 'Air Filling', 'Oil Change', 'Nitrogen Air'],
        highlights: ['24x7 Service', 'Digital Payments', 'Clean Washroom'],
      ),
      FuelStationModel(
        id: 'fs2',
        name: 'Bharat Petroleum',
        logoPath: AppImages.oil,
        imagePath: AppImages.oil,
        rating: 4.6,
        reviewCount: 340,
        isOpen: true,
        isOpenText: 'Open Now',
        distanceText: '2.4 km Away',
        etaText: '6 mins',
        locationText: 'MC Road, Venjaramoodu, Kerala',
        petrolPrice: 109.0,
        dieselPrice: 89.10,
        cngPrice: 74.00,
        petrolInStock: true,
        dieselInStock: true,
        cngInStock: true,
        amenities: ['Restroom', 'Lubricants', 'Air Filling', 'ATM'],
        highlights: ['24x7 Service', 'Card Accepted', 'Quick Service'],
      ),
      FuelStationModel(
        id: 'fs3',
        name: 'HP Fuel Station',
        logoPath: AppImages.oil,
        imagePath: AppImages.oil,
        rating: 4.7,
        reviewCount: 280,
        isOpen: true,
        isOpenText: 'Open Now',
        distanceText: '3.1 km Away',
        etaText: '8 mins',
        locationText: 'Neyyattinkara, Trivandrum',
        petrolPrice: 110.50,
        dieselPrice: 89.50,
        cngPrice: 75.00,
        petrolInStock: true,
        dieselInStock: true,
        cngInStock: false,
        amenities: ['Restroom', 'Air Filling', 'Vehicle Wash'],
        highlights: ['24x7 Service', 'EV Charging Spot'],
      ),
    ];
  }
}
