import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/drivers/data/models/driver_model.dart';

class DriversRepository {
  final DioClient dioClient;

  DriversRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<DriverModel>> fetchDrivers() async {
    return getMockDrivers();
  }

  List<DriverModel> getMockDrivers() {
    return const [
      DriverModel(
        id: 'dr1',
        name: 'Rohit Shankar',
        logoPath: AppImages.driver,
        imagePath: AppImages.driver,
        rating: 4.8,
        reviewCount: 128,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43230',
        openingHours: '08:00 AM - 08:00 PM',
        isOpen: true,
        priceStartsFrom: 120.0,
        priceStartsFromPeriod: 'hr',
        servicesOffered: ['Local Rides', 'Outstation', 'Airport Drop', 'Cooperate Rides'],
        experience: '6+ Years Exp.',
        jobsCompleted: '150+',
        workArea: 'Around 25 Km',
        languages: 'Malayalam, English, Hindi',
        aboutText: 'Professional and experienced driver with more than 6 years of expertise in local, outstation and airport transfers. Known for safe driving, punctuality and excellent customer service.',
        photoCount: 10,
        etaText: '15-20 mins',
        closesAtText: '08:00 AM - 08:00 PM',
        workers: 'Individual',
        isVerified: true,
        age: '32 Years',
        licenseNumber: 'KL01 2016 123456',
        licenseValidity: '12 May 2033',
        vehicleType: 'Sedan, SUV, Hatchback',
        statusText: 'Available',
        vehicleCategories: ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars'],
      ),
      DriverModel(
        id: 'dr2',
        name: 'Rohit Shankar',
        logoPath: AppImages.driver,
        imagePath: AppImages.driver,
        rating: 4.8,
        reviewCount: 128,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43231',
        openingHours: '08:00 AM - 08:00 PM',
        isOpen: true,
        priceStartsFrom: 120.0,
        priceStartsFromPeriod: 'hr',
        servicesOffered: ['Local Rides', 'Outstation', 'Airport Drop', 'Cooperate Rides'],
        experience: '6+ Years Exp.',
        jobsCompleted: '150+',
        workArea: 'Around 25 Km',
        languages: 'Malayalam, English, Hindi',
        aboutText: 'Professional and experienced driver with more than 6 years of expertise in local, outstation and airport transfers. Known for safe driving, punctuality and excellent customer service.',
        photoCount: 10,
        etaText: '15-20 mins',
        closesAtText: '08:00 AM - 08:00 PM',
        workers: 'Individual',
        isVerified: true,
        age: '32 Years',
        licenseNumber: 'KL01 2016 123456',
        licenseValidity: '12 May 2033',
        vehicleType: 'Sedan, SUV, Hatchback',
        statusText: 'Available',
      ),
      DriverModel(
        id: 'dr3',
        name: 'Rohit Shankar',
        logoPath: AppImages.driver,
        imagePath: AppImages.driver,
        rating: 4.8,
        reviewCount: 128,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43232',
        openingHours: '08:00 AM - 08:00 PM',
        isOpen: false,
        priceStartsFrom: 120.0,
        priceStartsFromPeriod: 'hr',
        servicesOffered: ['Local Rides', 'Outstation', 'Airport Drop', 'Cooperate Rides'],
        experience: '6+ Years Exp.',
        jobsCompleted: '150+',
        workArea: 'Around 25 Km',
        languages: 'Malayalam, English, Hindi',
        aboutText: 'Professional and experienced driver with more than 6 years of expertise in local, outstation and airport transfers. Known for safe driving, punctuality and excellent customer service.',
        photoCount: 10,
        etaText: '15-20 mins',
        closesAtText: '08:00 AM - 08:00 PM',
        workers: 'Individual',
        isVerified: true,
        age: '32 Years',
        licenseNumber: 'KL01 2016 123456',
        licenseValidity: '12 May 2033',
        vehicleType: 'Sedan, SUV, Hatchback',
        statusText: 'Busy',
      ),
    ];
  }
}
