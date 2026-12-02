import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';

class WorkshopsRepository {
  final DioClient dioClient;

  WorkshopsRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<WorkshopModel>> fetchWorkshops({String? vehicleType, String? category}) async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(
    //   ApiEndpoints.workshops,
    //   queryParameters: {
    //     if (vehicleType != null && vehicleType.isNotEmpty) 'vehicle_type': vehicleType,
    //     if (category != null && category.isNotEmpty && category != 'All') 'category': category,
    //   },
    // );
    return getMockWorkshops();
  }

  List<Map<String, dynamic>> fetchWorkshopCategories() {
    return const [
      {'id': 'All', 'label': 'All', 'iconPath': null, 'iconData': null},
      {'id': 'Tyre', 'label': 'Tyre', 'iconPath': AppIcons.tyre, 'iconData': null},
      {'id': 'Electrical', 'label': 'Electrical', 'iconPath': AppIcons.electrical, 'iconData': null},
      {'id': 'AC', 'label': 'AC', 'iconPath': AppIcons.acIcon, 'iconData': null},
      {'id': 'Battery', 'label': 'Battery', 'iconPath': AppIcons.battery, 'iconData': null},
    ];
  }

  List<WorkshopModel> getMockWorkshops() {
    return const [
      WorkshopModel(
        id: 'w1',
        name: 'Manoda Auto Service',
        imagePath: AppImages.workshopManoda,
        isVerified: true,
        rating: 4.8,
        reviewCount: 128,
        isOpen: true,
        servicesOffered: 'General Service, Engine, Tyre , Electrical',
        locationText: 'Vengode, TVM',
        distanceText: '2.4 km away',
        etaText: '15-20 mins',
        phoneNumber: '+919876543210',
      ),
      WorkshopModel(
        id: 'w2',
        name: 'City Care Garage',
        imagePath: AppImages.workshopManoda,
        isVerified: true,
        rating: 4.6,
        reviewCount: 94,
        isOpen: true,
        servicesOffered: 'AC Repair, Battery, Alignment',
        locationText: 'Venjaramoodu, TVM',
        distanceText: '1.2 km away',
        etaText: '10-15 mins',
        phoneNumber: '+919876543211',
      ),
    ];
  }
}
