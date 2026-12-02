import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/mechanics/data/models/mechanic_model.dart';

class MechanicsRepository {
  final DioClient dioClient;

  MechanicsRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<MechanicModel>> fetchMechanics() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.mechanics);
    return getMockMechanics();
  }

  List<Map<String, dynamic>> fetchMechanicCategories() {
    return const [
      {'id': 'All', 'label': 'All', 'iconPath': null, 'iconData': null},
      {'id': 'Tyre', 'label': 'Tyre', 'iconPath': AppIcons.roentgenTyre, 'iconData': null},
      {'id': 'Electrical', 'label': 'Electrical', 'iconPath': AppIcons.electrical, 'iconData': null},
      {'id': 'AC', 'label': 'AC', 'iconPath': AppIcons.acUnit, 'iconData': null},
      {'id': 'Battery', 'label': 'Battery', 'iconPath': AppIcons.battery, 'iconData': null},
      {'id': 'Engine', 'label': 'Engine', 'iconPath': AppIcons.engine, 'iconData': null},
    ];
  }

  List<MechanicModel> getMockMechanics() {
    return const [
      MechanicModel(
        id: 'm1',
        name: 'Rohit Shankar',
        rating: 4.8,
        reviewCount: 128,
        experienceYears: 6,
        jobsCompleted: 150,
        specialization: 'Engine Repair, AC, Tyre',
        skillsList: ['Engine Repair', 'AC', 'Tyre Repair'],
        etaText: '15-20 mins',
        distanceText: '2.4 km',
        isAvailable: true,
        photoPath: AppImages.mechanic,
      ),
      MechanicModel(
        id: 'm2',
        name: 'Anoop Kumar',
        rating: 4.9,
        reviewCount: 210,
        experienceYears: 8,
        jobsCompleted: 340,
        specialization: 'Battery Service, Electrical, AC',
        skillsList: ['Battery Service', 'Electrical', 'AC Repair'],
        etaText: '10-15 mins',
        distanceText: '1.2 km',
        isAvailable: true,
        photoPath: AppImages.mechanic,
      ),
      MechanicModel(
        id: 'm3',
        name: 'Suresh Nair',
        rating: 4.7,
        reviewCount: 95,
        experienceYears: 5,
        jobsCompleted: 120,
        specialization: 'Tyre Service, Doorstep Mechanic',
        skillsList: ['Tyre Service', 'Engine Repair'],
        etaText: '20-25 mins',
        distanceText: '3.8 km',
        isAvailable: false,
        photoPath: AppImages.mechanic,
      ),
      MechanicModel(
        id: 'm4',
        name: 'Vikrant Verma',
        rating: 4.9,
        reviewCount: 180,
        experienceYears: 10,
        jobsCompleted: 410,
        specialization: 'Complete Overhaul, AC, Brake Repair',
        skillsList: ['Engine Repair', 'AC Repair', 'Electrical'],
        etaText: '12-18 mins',
        distanceText: '1.8 km',
        isAvailable: true,
        photoPath: AppImages.mechanic,
      ),
    ];
  }
}
