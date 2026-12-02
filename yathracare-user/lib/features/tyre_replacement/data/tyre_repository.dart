import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/tyre_replacement/data/models/tyre_service_model.dart';

class TyreRepository {
  final DioClient dioClient;

  TyreRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<TyreServiceModel>> fetchTyreServices() async {
    // Backend API Integration point:
    // final response = await dioClient.client.get(ApiEndpoints.tyreServices);
    return getMockTyreServices();
  }

  List<TyreServiceModel> getMockTyreServices() {
    return const [
      TyreServiceModel(
        id: 'ts1',
        name: 'TyreHub Auto Care',
        logoPath: AppImages.mechanicAvatar,
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 126,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43260',
        servicesOffered: [
          'Tyre Replacement',
          'Puncture Repair',
          'On-site Tyre Repair',
          'Wheel Alignment'
        ],
        isOpen: true,
        openingHours: '08:00 AM - 09:00 PM',
        closesAtText: '08:00 AM - 09:00 PM',
        etaText: '5 mins',
        priceStartsFrom: 199.0,
        priceStartsFromPeriod: 'job',
        experience: '5+ Years',
        jobsCompleted: '30+',
        workArea: 'Around 20 Km',
        languages: 'Malayalam, English',
        aboutText:
            'TyreHub Autocare provides professional tyre repair and replacement services for all types of vehicles at its service center. For added convenience, our team also offers on-site tyre repair and replacement at your location, ensuring fast and reliable assistance whenever you need it.',
        photoCount: 10,
        workers: '10+Workers',
        isVerified: true,
      ),
      TyreServiceModel(
        id: 'ts2',
        name: 'TyreHub Auto Care',
        logoPath: AppImages.mechanicAvatar,
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 126,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43261',
        servicesOffered: [
          'Tyre Replacement',
          'Puncture Repair',
          'On-site Tyre Repair',
          'Wheel Balancing'
        ],
        isOpen: false,
        openingHours: '08:00 AM - 09:00 PM',
        closesAtText: '08:00 AM - 09:00 PM',
        etaText: '5 mins',
        priceStartsFrom: 199.0,
        priceStartsFromPeriod: 'job',
        experience: '5+ Years',
        jobsCompleted: '30+',
        workArea: 'Around 20 Km',
        languages: 'Malayalam, English',
        aboutText:
            'TyreHub Autocare provides professional tyre repair and replacement services for all types of vehicles at its service center.',
        photoCount: 10,
        workers: '10+Workers',
        isVerified: true,
      ),
      TyreServiceModel(
        id: 'ts3',
        name: 'TyreHub Auto Care',
        logoPath: AppImages.mechanicAvatar,
        imagePath: AppImages.serviceCentre,
        rating: 4.8,
        reviewCount: 126,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43262',
        servicesOffered: [
          'Tyre Replacement',
          'Puncture Repair',
          'On-site Tyre Repair',
          'Wheel Alignment'
        ],
        isOpen: true,
        openingHours: '08:00 AM - 09:00 PM',
        closesAtText: '08:00 AM - 09:00 PM',
        etaText: '5 mins',
        priceStartsFrom: 199.0,
        priceStartsFromPeriod: 'job',
        experience: '5+ Years',
        jobsCompleted: '30+',
        workArea: 'Around 20 Km',
        languages: 'Malayalam, English',
        aboutText:
            'TyreHub Autocare provides professional tyre repair and replacement services for all types of vehicles at its service center.',
        photoCount: 10,
        workers: '10+Workers',
        isVerified: true,
      ),
    ];
  }

}
