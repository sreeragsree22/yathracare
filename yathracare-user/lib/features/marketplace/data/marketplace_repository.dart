import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_item_model.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_vehicle_model.dart';

class MarketplaceRepository {
  List<MarketplaceItemModel> getMarketplaceItems() {
    return const [
      MarketplaceItemModel(
        id: 'mp_1',
        name: 'AutoTrust Motors',
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 126,
        locationText: 'Vengode, TVM',
        distanceText: '2.4 km',
        phoneNumber: '+919876543210',
        openingHours: '08:00 AM - 09:00 PM',
        sundayHours: '08:00 AM - 08:00 PM',
        isOpen: true,
        isFavorite: false,
        etaText: '5 mins',
        vehicleTypesAvailable: ['Hatchback', 'Sedan', 'SUV'],
        photoCount: 10,
        aboutText:
            'AutoTrust Motors is a trusted multi-brand car showroom offering buy and sell services for new and used cars. We provide finance, insurance and exchange options with 100% transparency.',
      ),
      MarketplaceItemModel(
        id: 'mp_2',
        name: 'AutoTrust Motors',
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 126,
        locationText: 'Vengode, TVM',
        distanceText: '2.4 km',
        phoneNumber: '+919876543211',
        openingHours: '08:00 AM - 09:00 PM',
        sundayHours: '08:00 AM - 08:00 PM',
        isOpen: true,
        isFavorite: false,
        etaText: '5 mins',
        vehicleTypesAvailable: ['Hatchback', 'Sedan', 'SUV'],
        photoCount: 10,
        aboutText:
            'AutoTrust Motors is a trusted multi-brand car showroom offering buy and sell services for new and used cars. We provide finance, insurance and exchange options with 100% transparency.',
      ),
      MarketplaceItemModel(
        id: 'mp_3',
        name: 'AutoTrust Motors',
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 126,
        locationText: 'Vengode, TVM',
        distanceText: '2.4 km',
        phoneNumber: '+919876543212',
        openingHours: '08:00 AM - 09:00 PM',
        sundayHours: '08:00 AM - 08:00 PM',
        isOpen: false,
        isFavorite: false,
        etaText: '5 mins',
        vehicleTypesAvailable: ['Hatchback', 'Sedan', 'SUV'],
        photoCount: 10,
        aboutText:
            'AutoTrust Motors is a trusted multi-brand car showroom offering buy and sell services for new and used cars. We provide finance, insurance and exchange options with 100% transparency.',
      ),
      MarketplaceItemModel(
        id: 'mp_4',
        name: 'Wheels & Deals Marketplace',
        imagePath: AppImages.car1,
        rating: 4.7,
        reviewCount: 98,
        locationText: 'Kazhakkoottam, TVM',
        distanceText: '4.1 km',
        phoneNumber: '+919876543213',
        openingHours: '09:00 AM - 08:00 PM',
        sundayHours: '10:00 AM - 06:00 PM',
        isOpen: true,
        isFavorite: false,
        etaText: '8 mins',
        vehicleTypesAvailable: ['Caravan', 'Bike', 'Sedan'],
        photoCount: 8,
        aboutText:
            'Wheels & Deals Marketplace connects verified sellers and buyers with certified inspection reports and quick financing support.',
      ),
    ];
  }

  List<MarketplaceVehicleModel> getPopularVehicles() {
    return const [
      MarketplaceVehicleModel(
        id: 'mv_1',
        name: 'Maruti Swift',
        imagePath: AppImages.car1,
        category: 'Hatchback',
        fuelType: 'Petrol',
      ),
      MarketplaceVehicleModel(
        id: 'mv_2',
        name: 'Honda City',
        imagePath: AppImages.car2,
        category: 'Sedan',
        fuelType: 'Petrol',
      ),
      MarketplaceVehicleModel(
        id: 'mv_3',
        name: 'Hyundai Creta',
        imagePath: AppImages.car3,
        category: 'SUV',
        fuelType: 'Diesel',
      ),
      MarketplaceVehicleModel(
        id: 'mv_4',
        name: 'Tata Nexon EV',
        imagePath: AppImages.car1,
        category: 'SUV',
        fuelType: 'Electric',
      ),
    ];
  }
}
