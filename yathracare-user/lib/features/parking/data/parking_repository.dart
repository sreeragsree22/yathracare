import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/features/parking/data/models/parking_spot_model.dart';

class ParkingRepository {
  List<ParkingSpotModel> getParkingSpots() {
    return const [
      ParkingSpotModel(
        id: 'pk_1',
        name: 'Lulu Mall- Trivandrum',
        locationText: 'Vengode, TVM',
        distanceText: '2.4 km away',
        closesAtText: '06:00 AM- 09:00 PM',
        rating: '4.8',
        reviewCount: '126',
        imagePath: AppImages.workshopManoda,
        availableSlots: 125,
        totalSlots: 180,
        isFavorite: false,
        isVerified: true,
        amenities: ['Covered parking', 'CCTV', 'EV Charging', 'Security', 'Washroom'],
      ),
      ParkingSpotModel(
        id: 'pk_2',
        name: 'Saphalyam Complex',
        locationText: 'Vengode, TVM',
        distanceText: '2.4 km away',
        closesAtText: '06:00 AM- 09:00 PM',
        rating: '4.8',
        reviewCount: '126',
        imagePath: AppImages.serviceCentre,
        availableSlots: 0,
        totalSlots: 180,
        isFavorite: false,
        isVerified: true,
        amenities: ['Covered parking', 'CCTV', 'EV Charging', 'Security'],
      ),
      ParkingSpotModel(
        id: 'pk_3',
        name: 'Lulu Mall- Trivandrum',
        locationText: 'Vengode, TVM',
        distanceText: '3.4 km away',
        closesAtText: '06:00 AM- 09:00 PM',
        rating: '4.8',
        reviewCount: '126',
        imagePath: AppImages.car2,
        availableSlots: 125,
        totalSlots: 180,
        isFavorite: false,
        isVerified: true,
        amenities: ['Covered parking', 'CCTV', 'EV Charging'],
      ),
    ];
  }
}
