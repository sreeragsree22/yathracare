import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/home/data/models/home_banner_model.dart';
import 'package:yathra_care/features/home/data/models/service_model.dart';
import 'package:yathra_care/features/home/data/models/vehicle_model.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';

class HomeRepository {
  final DioClient dioClient;

  HomeRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<HomeBannerModel>> fetchBanners({String? city}) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (city != null && city.trim().isNotEmpty) {
        queryParams['city'] = city.trim();
      }

      final response = await dioClient.dio.get(
        ApiEndpoints.userBanners,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200 && response.data != null) {
        final List raw = response.data['data'] ?? response.data['banners'] ?? [];
        return raw
            .map((b) => HomeBannerModel.fromJson(Map<String, dynamic>.from(b as Map)))
            .where((b) => b.isActive)
            .toList();
      }
    } catch (e) {
      debugPrint('❌ [HomeRepository] fetchBanners error: $e');
      rethrow;
    }
    return const [];
  }

  Future<List<VehicleModel>> fetchVehicleTypes() async {
    // API Call placeholder for future backend integration:
    // final response = await dioClient.client.get(ApiEndpoints.vehicleTypes);
    return getVehicleTypes();
  }

  Future<List<ServiceModel>> fetchServices() async {
    // API Call placeholder for future backend integration:
    // final response = await dioClient.client.get(ApiEndpoints.services);
    return getServices();
  }

  Future<List<WorkshopModel>> fetchPopularWorkshops() async {
    // API Call placeholder for future backend integration:
    // final response = await dioClient.client.get(ApiEndpoints.popularWorkshops);
    return getPopularWorkshops();
  }

  List<VehicleModel> getVehicleTypes() {
    return const [
      VehicleModel(id: 'car', title: 'Car', iconPath: AppImages.car),
      VehicleModel(id: 'bike', title: 'Bike', iconPath: AppImages.bike),
      VehicleModel(id: 'bus', title: 'Bus', iconPath: AppImages.bus),
      VehicleModel(id: 'truck', title: 'Truck', iconPath: AppImages.truck),
      VehicleModel(id: 'auto', title: 'Auto', iconPath: AppImages.auto),
      VehicleModel(id: 'jcb', title: 'JCB', iconPath: AppImages.jcb),
      VehicleModel(id: 'tanker', title: 'Tanker', iconPath: AppImages.tanker),
      VehicleModel(id: 'ev', title: 'Ev', iconPath: AppImages.ev),
      VehicleModel(id: 'bicycle', title: 'Bicycle', iconPath: AppImages.bicycle),
      VehicleModel(id: 'road_roller', title: 'Road Roller', iconPath: AppImages.roadRoller),
      VehicleModel(id: 'boat', title: 'Boat', iconPath: AppImages.boat),
      VehicleModel(id: 'crane', title: 'Crane', iconPath: AppImages.crane),
    ];
  }

  List<ServiceModel> getServices() {
    return const [
      ServiceModel(id: 'battery', title: 'Battery', iconPath: AppImages.serviceBattery),
      ServiceModel(id: 'ac', title: 'AC', iconPath: AppImages.serviceAc),
      ServiceModel(id: 'tyre', title: 'Tyre', iconPath: AppImages.serviceTyre),
    ];
  }

  List<WorkshopModel> getPopularWorkshops() {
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
