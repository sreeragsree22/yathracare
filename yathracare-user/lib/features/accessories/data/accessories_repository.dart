import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/features/accessories/data/models/accessory_shop_model.dart';

class AccessoriesRepository {
  List<AccessoryShopModel> getAccessoryShops() {
    return const [
      AccessoryShopModel(
        id: 'acc_1',
        name: 'Auto Craft Accessories',
        locationText: 'Vengode, TVM',
        distanceText: '2.4 km away',
        closesAtText: '09:00 AM- 09:00 PM',
        rating: '4.8',
        reviewCount: '125',
        imagePath: AppImages.serviceCentre,
        isOpen: true,
        isFavorite: false,
        servicesOffered: ['Car Accessories', 'Alloy Wheel', 'LED Lights', 'Seat Covers', 'Audio Systems'],
      ),
      AccessoryShopModel(
        id: 'acc_2',
        name: 'Auto Luxe',
        locationText: 'Vengode, TVM',
        distanceText: '3.4 km away',
        closesAtText: '09:00 AM- 09:00 PM',
        rating: '4.8',
        reviewCount: '125',
        imagePath: AppImages.workshopManoda,
        isOpen: false,
        isFavorite: false,
        servicesOffered: ['Car Accessories', 'Alloy Wheel', 'LED Lights', 'Seat Covers'],
      ),
      AccessoryShopModel(
        id: 'acc_3',
        name: 'Velocity Accessories',
        locationText: 'Vengode, TVM',
        distanceText: '1.8 km away',
        closesAtText: '09:00 AM- 09:00 PM',
        rating: '4.8',
        reviewCount: '125',
        imagePath: AppImages.car1,
        isOpen: true,
        isFavorite: false,
        servicesOffered: ['Car Accessories', 'Alloy Wheel', 'Seat Covers', 'Audio Systems'],
      ),
    ];
  }
}
