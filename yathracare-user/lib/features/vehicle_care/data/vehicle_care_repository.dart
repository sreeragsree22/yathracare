import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/vehicle_care/data/models/vehicle_care_model.dart';

class VehicleCareRepository {
  final DioClient dioClient;

  VehicleCareRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<VehicleCareModel>> fetchVehicleCareServices() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.vehicleCare);
    return getMockVehicleCareServices();
  }

  List<VehicleCareModel> getMockVehicleCareServices() {
    return const [
      VehicleCareModel(
        id: 'vc1',
        name: 'Auto Care Hub',
        logoPath: AppImages.serviceCentre,
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 12,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43230',
        openingHours: '08:00 AM - 08:00 PM',
        priceStartsFrom: 2999.0,
        priceStartsFromPeriod: 'month',
        servicesOffered: ['Vehicle Monitoring', 'Premium Detailing', 'Monthly Inspection', 'Battery Check', 'Engine Start & Run', 'Photo & Video Report'],
        experience: '5+Yrs Exp',
        jobsCompleted: '20+',
        workArea: 'Around 20 Km',
        languages: 'Malayalam, English',
        aboutText: 'Auto Care Hub is a premium vehicle care destination designed to provide complete maintenance solutions for your car. From regular servicing to advanced diagnostics and detailing, our experts ensure your vehicle stays safe, reliable, and performance-ready.',
        photoCount: 10,
        etaText: '5 mins',
        closesAtText: '08:00 AM - 08:00 PM',
        workers: '10+Workers',
        isVerified: true,
      ),
      VehicleCareModel(
        id: 'vc2',
        name: 'Auto Care Hub',
        logoPath: AppImages.serviceCentre,
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 12,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43231',
        openingHours: '08:00 AM - 08:00 PM',
        isOpen: false,
        priceStartsFrom: 3499.0,
        priceStartsFromPeriod: 'month',
        servicesOffered: ['Vehicle Monitoring', 'Premium Detailing'],
        experience: '5+Yrs Exp',
        jobsCompleted: '15+',
        workArea: 'Around 20 Km',
        languages: 'Malayalam, English',
        aboutText: 'Auto Care Hub is a premium vehicle care destination designed to provide complete maintenance solutions for your car.',
        photoCount: 10,
        etaText: '5 mins',
        closesAtText: '08:00 AM - 08:00 PM',
        workers: '10+Workers',
        isVerified: true,
      ),
      VehicleCareModel(
        id: 'vc3',
        name: 'Auto Care Hub',
        logoPath: AppImages.serviceCentre,
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 12,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43232',
        openingHours: '08:00 AM - 08:00 PM',
        priceStartsFrom: 3999.0,
        priceStartsFromPeriod: 'month',
        servicesOffered: ['Vehicle Monitoring', 'Premium Detailing'],
        experience: '5+Yrs Exp',
        jobsCompleted: '30+',
        workArea: 'Around 20 Km',
        languages: 'Malayalam, English',
        aboutText: 'Auto Care Hub is a premium vehicle care destination designed to provide complete maintenance solutions for your car.',
        photoCount: 10,
        etaText: '5 mins',
        closesAtText: '08:00 AM - 08:00 PM',
        workers: '10+Workers',
        isVerified: true,
      ),
    ];
  }
}

