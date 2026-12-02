import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/rentals/data/models/rental_bike_model.dart';
import 'package:yathra_care/features/rentals/data/models/rental_car_model.dart';
import 'package:yathra_care/features/rentals/data/models/rental_provider_model.dart';

class RentalsRepository {
  final DioClient dioClient;

  RentalsRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<RentalProviderModel>> fetchRentalProviders() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.rentalsProviders);
    return getMockRentalProviders();
  }

  Future<List<RentalCarModel>> fetchPopularCars() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.rentalsCars);
    return getMockPopularCars();
  }

  Future<List<RentalBikeModel>> fetchPopularBikes() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.rentalsBikes);
    return getMockPopularBikes();
  }

  List<RentalProviderModel> getMockRentalProviders() {
    return const [
      RentalProviderModel(
        id: 'rp1',
        name: 'DriveX Rentals',
        imagePath: AppImages.car,
        rating: 4.8,
        reviewCount: 126,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43250',
        openingHours: '08:00 AM - 08:00 PM',
        closesAtText: '08:00 AM - 08:00 PM',
        etaText: '5 mins',
        isOpen: true,
        vehicleTypesAvailable: ['Hatchback', 'Sedan', 'SUV'],
        priceMatrix: {'Hatchback': 799.0, 'Sedan': 899.0, 'SUV': 999.0},
        deliveryAvailable: true,
        photoCount: 10,
      ),
      RentalProviderModel(
        id: 'rp2',
        name: 'Speed Wheels Rentals',
        imagePath: AppImages.car,
        rating: 4.8,
        reviewCount: 126,
        distanceText: '2.1 km',
        locationText: 'Kazhakkoottam, TVM',
        phoneNumber: '+91 98765 43251',
        openingHours: '08:00 AM - 08:00 PM',
        closesAtText: '08:00 AM - 08:00 PM',
        etaText: '5 mins',
        isOpen: false,
        vehicleTypesAvailable: ['Hatchback', 'Sedan', 'SUV'],
        priceMatrix: {'Hatchback': 799.0, 'Sedan': 899.0, 'SUV': 999.0},
        deliveryAvailable: true,
        photoCount: 10,
      ),
      RentalProviderModel(
        id: 'rp3',
        name: 'MotoRent Car Hub',
        imagePath: AppImages.car,
        rating: 4.8,
        reviewCount: 126,
        distanceText: '2.1 km',
        locationText: 'Technopark, TVM',
        phoneNumber: '+91 98765 43252',
        openingHours: '08:00 AM - 08:00 PM',
        closesAtText: '08:00 AM - 08:00 PM',
        etaText: '5 mins',
        isOpen: true,
        vehicleTypesAvailable: ['Hatchback', 'Sedan', 'SUV'],
        priceMatrix: {'Hatchback': 799.0, 'Sedan': 899.0, 'SUV': 999.0},
        deliveryAvailable: true,
        photoCount: 10,
      ),
      RentalProviderModel(
        id: 'rp4',
        name: 'Royal Rides Bike Rentals',
        imagePath: AppImages.bike,
        rating: 4.9,
        reviewCount: 184,
        distanceText: '1.2 km',
        locationText: 'Kazhakkoottam, TVM',
        phoneNumber: '+91 98765 43253',
        openingHours: '07:30 AM - 09:00 PM',
        closesAtText: '07:30 AM - 09:00 PM',
        etaText: '3 mins',
        isOpen: true,
        vehicleTypesAvailable: ['Scooter', 'Cruiser', 'Sports Bike'],
        priceMatrix: {'Scooter': 399.0, 'Cruiser': 699.0, 'Sports Bike': 899.0},
        deliveryAvailable: true,
        photoCount: 8,
      ),
      RentalProviderModel(
        id: 'rp5',
        name: 'WheelsOnRent Bike Hub',
        imagePath: AppImages.bike,
        rating: 4.7,
        reviewCount: 96,
        distanceText: '2.8 km',
        locationText: 'Kowdiar, TVM',
        phoneNumber: '+91 98765 43254',
        openingHours: '08:00 AM - 08:00 PM',
        closesAtText: '08:00 AM - 08:00 PM',
        etaText: '6 mins',
        isOpen: true,
        vehicleTypesAvailable: ['Scooter', 'Commuter Bike'],
        priceMatrix: {'Scooter': 349.0, 'Commuter Bike': 499.0},
        deliveryAvailable: true,
        photoCount: 12,
      ),
      RentalProviderModel(
        id: 'rp6',
        name: 'Throttle Rentals & Services',
        imagePath: AppImages.bike,
        rating: 4.6,
        reviewCount: 72,
        distanceText: '3.5 km',
        locationText: 'Pattam, TVM',
        phoneNumber: '+91 98765 43255',
        openingHours: '08:00 AM - 07:00 PM',
        closesAtText: '08:00 AM - 07:00 PM',
        etaText: '8 mins',
        isOpen: false,
        vehicleTypesAvailable: ['Cruiser', 'Sports Bike'],
        priceMatrix: {'Cruiser': 749.0, 'Sports Bike': 949.0},
        deliveryAvailable: false,
        photoCount: 6,
      ),
      RentalProviderModel(
        id: 'rp7',
        name: 'Urban Scooter Rentals',
        imagePath: AppImages.bike,
        rating: 4.8,
        reviewCount: 142,
        distanceText: '0.8 km',
        locationText: 'Technopark, TVM',
        phoneNumber: '+91 98765 43256',
        openingHours: '07:00 AM - 10:00 PM',
        closesAtText: '07:00 AM - 10:00 PM',
        etaText: '2 mins',
        isOpen: true,
        vehicleTypesAvailable: ['Scooter', 'Electric Bike'],
        priceMatrix: {'Scooter': 299.0, 'Electric Bike': 399.0},
        deliveryAvailable: true,
        photoCount: 15,
      ),
    ];
  }

  List<RentalCarModel> getMockPopularCars() {
    return const [
      RentalCarModel(
        id: 'car1',
        name: 'Maruti Swift',
        imagePath: AppImages.car1,
        category: 'Hatchback',
        fuelType: 'Petrol',
        pricePerDay: 799.0,
      ),
      RentalCarModel(
        id: 'car2',
        name: 'Honda City',
        imagePath: AppImages.car2,
        category: 'Sedan',
        fuelType: 'Petrol',
        pricePerDay: 999.0,
      ),
      RentalCarModel(
        id: 'car3',
        name: 'Hyundai Creta',
        imagePath: AppImages.car3,
        category: 'SUV',
        fuelType: 'Petrol',
        pricePerDay: 1299.0,
      ),
    ];
  }

  List<RentalBikeModel> getMockPopularBikes() {
    return const [
      RentalBikeModel(
        id: 'bike1',
        name: 'Honda Activa 6G',
        brand: 'Honda',
        imagePath: AppImages.bike,
        category: 'Scooter',
        fuelType: 'Petrol',
        pricePerDay: 349.0,
        rating: 4.8,
        locationText: 'Technopark, TVM',
        isAvailable: true,
      ),
      RentalBikeModel(
        id: 'bike2',
        name: 'Royal Enfield Classic 350',
        brand: 'Royal Enfield',
        imagePath: AppImages.bike,
        category: 'Cruiser',
        fuelType: 'Petrol',
        pricePerDay: 699.0,
        rating: 4.9,
        locationText: 'Kazhakkoottam, TVM',
        isAvailable: true,
      ),
      RentalBikeModel(
        id: 'bike3',
        name: 'Yamaha YZF R15 V4',
        brand: 'Yamaha',
        imagePath: AppImages.bike,
        category: 'Sports Bike',
        fuelType: 'Petrol',
        pricePerDay: 899.0,
        rating: 4.7,
        locationText: 'Kowdiar, TVM',
        isAvailable: true,
      ),
      RentalBikeModel(
        id: 'bike4',
        name: 'TVS Jupiter 125',
        brand: 'TVS',
        imagePath: AppImages.bike,
        category: 'Scooter',
        fuelType: 'Petrol',
        pricePerDay: 299.0,
        rating: 4.6,
        locationText: 'Pattam, TVM',
        isAvailable: true,
      ),
    ];
  }
}
