import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/network/api_constants.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/core/utils/image_url_normalizer.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_centre_model.dart';
import 'package:yathra_care/features/dashboard/data/models/vehicle_document_model.dart';
import 'package:yathra_care/features/dashboard/data/repositories/vehicle_document_repository.dart';
import 'package:yathra_care/features/profile/data/models/user_model.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/data/models/category_branch_item_model.dart';
import 'package:yathra_care/features/vehicles/data/models/user_vehicle_model.dart';
import 'package:yathra_care/features/vehicles/data/user_vehicles_repository.dart';
import 'package:yathra_care/features/wishlist/data/models/favorite_item_model.dart';

void main() {
  group('1. Image URL Normalizer Tests', () {
    test('handles null, empty, whitespace, and null-string safely', () {
      expect(normalizeImageUrl(null), isNull);
      expect(normalizeImageUrl(''), isNull);
      expect(normalizeImageUrl('   '), isNull);
      expect(normalizeImageUrl('null'), isNull);
      expect(normalizeImageUrl('NULL'), isNull);
      expect(normalizeImageUrl('undefined'), isNull);
    });

    test('preserves valid absolute HTTP and HTTPS URLs', () {
      const url1 = 'https://relaxplzz.com/yatracare/storage/provider_photos/work/abc.jpg';
      const url2 = 'http://example.com/images/car.png';
      expect(normalizeImageUrl(url1), equals(url1));
      expect(normalizeImageUrl(url2), equals(url2));
    });

    test('resolves protocol-relative URLs', () {
      expect(normalizeImageUrl('//cdn.example.com/pic.jpg'), equals('https://cdn.example.com/pic.jpg'));
    });

    test('preserves local Flutter bundle asset paths without prepending server host', () {
      expect(normalizeImageUrl('assets/images/workshop.png'), equals('assets/images/workshop.png'));
      expect(normalizeImageUrl('assets/icons/car.svg'), equals('assets/icons/car.svg'));
    });

    test('normalizes relative storage paths without duplicating /storage/', () {
      final serverBase = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');
      
      // Leading slash with storage
      expect(
        normalizeImageUrl('/storage/provider_photos/work/abc.jpg'),
        equals('$serverBase/storage/provider_photos/work/abc.jpg'),
      );

      // Without leading slash but with storage
      expect(
        normalizeImageUrl('storage/provider_photos/work/abc.jpg'),
        equals('$serverBase/storage/provider_photos/work/abc.jpg'),
      );

      // Relative path without storage keyword defaults to Laravel public storage
      expect(
        normalizeImageUrl('provider_photos/work/abc.jpg'),
        equals('$serverBase/storage/provider_photos/work/abc.jpg'),
      );
      expect(
        normalizeImageUrl('vehicles/car_1.jpg'),
        equals('$serverBase/storage/vehicles/car_1.jpg'),
      );
    });

    test('normalizes public server assets (superadmin_assets, uploads)', () {
      final serverBase = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');
      expect(
        normalizeImageUrl('/superadmin_assets/img/logo-small.png'),
        equals('$serverBase/superadmin_assets/img/logo-small.png'),
      );
      expect(
        normalizeImageUrl('superadmin_assets/img/logo-small.png'),
        equals('$serverBase/superadmin_assets/img/logo-small.png'),
      );
      expect(
        normalizeImageUrl('/uploads/avatar.png'),
        equals('$serverBase/uploads/avatar.png'),
      );
    });
  });

  group('2. Vehicle Add & Listing Tests', () {
    test('UserVehicleModel effectiveImageUrl handles absolute, relative, and null paths', () {
      final serverBase = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');

      // Absolute URL
      const vAbs = UserVehicleModel(
        id: '1',
        vehicleType: 'car',
        brand: 'Maruti',
        model: 'Swift',
        registrationNumber: 'KL-01-AB-1234',
        imageUrl: 'https://relaxplzz.com/yatracare/storage/vehicles/swift.jpg',
      );
      expect(vAbs.effectiveImageUrl, equals('https://relaxplzz.com/yatracare/storage/vehicles/swift.jpg'));

      // Relative with /storage/
      const vRel1 = UserVehicleModel(
        id: '2',
        vehicleType: 'car',
        brand: 'Hyundai',
        model: 'i20',
        registrationNumber: 'KL-01-AB-5678',
        vehicleImage: '/storage/vehicles/i20.jpg',
      );
      expect(vRel1.effectiveImageUrl, equals('$serverBase/storage/vehicles/i20.jpg'));

      // Relative without /storage/
      const vRel2 = UserVehicleModel(
        id: '3',
        vehicleType: 'car',
        brand: 'Tata',
        model: 'Nexon',
        registrationNumber: 'KL-01-AB-9999',
        imageUrl: 'vehicles/nexon.jpg',
      );
      expect(vRel2.effectiveImageUrl, equals('$serverBase/storage/vehicles/nexon.jpg'));

      // Null image
      const vNull = UserVehicleModel(
        id: '4',
        vehicleType: 'car',
        brand: 'Honda',
        model: 'City',
        registrationNumber: 'KL-01-CD-0001',
        imageUrl: null,
        vehicleImage: null,
      );
      expect(vNull.effectiveImageUrl, isNull);
    });
  });

  group('3. Branch Details Model Tests', () {
    test('BranchDetailsData parses absolute and relative photos and normalizes them', () {
      final serverBase = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');

      final json = {
        'id': 'b1',
        'branch_id': 'branch_101',
        'provider_id': 'prov_1',
        'category_id': 'workshop',
        'name': 'Speed Motors',
        'thumbnail_url': '/storage/provider_photos/thumb.jpg',
        'photos': [
          'https://relaxplzz.com/yatracare/storage/photos/1.jpg',
          '/storage/photos/2.jpg',
          'photos/3.jpg',
          '',
          null,
        ],
      };

      final data = BranchDetailsData.fromJson(json);

      expect(data.thumbnailUrl, equals('$serverBase/storage/provider_photos/thumb.jpg'));
      expect(data.photos.length, equals(3));
      expect(data.photos[0], equals('https://relaxplzz.com/yatracare/storage/photos/1.jpg'));
      expect(data.photos[1], equals('$serverBase/storage/photos/2.jpg'));
      expect(data.photos[2], equals('$serverBase/storage/photos/3.jpg'));
    });
  });

  group('4. User Favorites Model Tests', () {
    test('FavoriteItemModel preserves and normalizes relative photo paths', () {
      final serverBase = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');

      // Relative photo
      final favRel = FavoriteItemModel.fromJson({
        'id': 10,
        'branch_id': 'b_10',
        'category_id': 'doorstep_service',
        'branch_name': 'ABC Motors',
        'address': 'Kochi',
        'photo': '/storage/provider_photos/work/lqajNku6mUr9Zk.jpg',
      });
      expect(favRel.photo, equals('$serverBase/storage/provider_photos/work/lqajNku6mUr9Zk.jpg'));

      // Absolute photo
      final favAbs = FavoriteItemModel.fromJson({
        'id': 11,
        'branch_id': 'b_11',
        'category_id': 'workshop',
        'branch_name': 'XYZ Motors',
        'address': 'Kochi',
        'photo': 'https://relaxplzz.com/yatracare/storage/provider_photos/work/test.jpg',
      });
      expect(favAbs.photo, equals('https://relaxplzz.com/yatracare/storage/provider_photos/work/test.jpg'));

      // Null photo
      final favNull = FavoriteItemModel.fromJson({
        'id': 12,
        'branch_id': 'b_12',
        'category_id': 'fuel',
        'branch_name': 'HP Fuel',
        'address': 'Kochi',
        'photo': null,
      });
      expect(favNull.photo, isNull);
    });
  });

  group('5. Brand Service Centres Model Tests', () {
    test('BrandServiceCentreItem & BrandInfoModel normalize relative photo_url and logo_url', () {
      final serverBase = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');

      final brandInfo = BrandInfoModel.fromJson({
        'id': 1,
        'name': 'Maruti Suzuki',
        'slug': 'maruti-suzuki',
        'logo_url': '/superadmin_assets/img/logo-small.png',
      });
      expect(brandInfo.logoUrl, equals('$serverBase/superadmin_assets/img/logo-small.png'));

      final centreItem = BrandServiceCentreItem.fromJson({
        'branch_id': 'branch_391',
        'name': 'Authorized Maruti Centre',
        'category_id': 'workshop',
        'address': 'Kochi',
        'photo_url': '/storage/provider_photos/work/maruti.jpg',
      });
      expect(centreItem.photoUrl, equals('$serverBase/storage/provider_photos/work/maruti.jpg'));
    });
  });

  group('6. User Profile Model Tests', () {
    test('UserModel parses relative, absolute, and null avatar URLs correctly', () {
      final serverBase = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');

      // Relative avatar
      final uRel = UserModel.fromJson({
        'id': '100',
        'name': 'John Doe',
        'email': 'john@example.com',
        'avatar_url': '/storage/avatars/user_100.jpg',
      });
      expect(uRel.profileImageUrl, equals('$serverBase/storage/avatars/user_100.jpg'));
      expect(uRel.avatarUrl, equals('$serverBase/storage/avatars/user_100.jpg'));

      // Absolute avatar
      final uAbs = UserModel.fromJson({
        'id': '101',
        'name': 'Jane Doe',
        'email': 'jane@example.com',
        'avatar_url': 'https://relaxplzz.com/yatracare/storage/avatars/user_101.jpg',
      });
      expect(uAbs.avatarUrl, equals('https://relaxplzz.com/yatracare/storage/avatars/user_101.jpg'));

      // Null avatar
      final uNull = UserModel.fromJson({
        'id': '102',
        'name': 'Bob',
        'email': 'bob@example.com',
        'avatar_url': null,
      });
      expect(uNull.avatarUrl, isNull);
    });
  });

  group('7. Vehicle Documents Repository Error Handling Tests', () {
    test('VehicleDocumentRepository throws on HTTP errors without fabricating fake uploaded document', () async {
      final dio = Dio();
      // Setup adapter to simulate 500 error
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(
                requestOptions: options,
                statusCode: 500,
                data: {'message': 'Internal Server Error'},
              ),
              type: DioExceptionType.badResponse,
            ),
          );
        },
      ));

      final repo = VehicleDocumentRepository(dioClient: DioClient.withDio(dio));

      expect(
        () async => await repo.uploadDocument(
          vehicleId: 'veh_1',
          documentType: 'rc_book',
          title: 'RC Book',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('VehicleDocumentRepository throws on 422 validation error', () async {
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(
                requestOptions: options,
                statusCode: 422,
                data: {'message': 'The document file is required.'},
              ),
              type: DioExceptionType.badResponse,
            ),
          );
        },
      ));

      final repo = VehicleDocumentRepository(dioClient: DioClient.withDio(dio));

      expect(
        () async => await repo.uploadDocument(
          vehicleId: 'veh_1',
          documentType: 'insurance_policy',
          title: 'Insurance Policy',
        ),
        throwsA(predicate((e) => e.toString().contains('The document file is required.'))),
      );
    });

    test('VehicleDocumentRepository parses valid 200/201 response correctly', () async {
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'success': true,
                'data': {
                  'id': 'doc_real_55',
                  'vehicle_id': 'veh_1',
                  'document_type': 'rc_book',
                  'title': 'RC Book',
                  'document_number': 'KL01AB1234',
                  'status': 'verified',
                },
              },
            ),
          );
        },
      ));

      final repo = VehicleDocumentRepository(dioClient: DioClient.withDio(dio));

      final doc = await repo.uploadDocument(
        vehicleId: 'veh_1',
        documentType: 'rc_book',
        title: 'RC Book',
      );

      expect(doc.id, equals('doc_real_55'));
      expect(doc.vehicleId, equals('veh_1'));
      expect(doc.documentType, equals('rc_book'));
      expect(doc.documentNumber, equals('KL01AB1234'));
    });
  });

  group('8. Fuel Listing Without Hardcoded Prices Tests', () {
    test('toFuelStationModel does not contain hardcoded 104.50 or 94.20 prices', () {
      final item = CategoryBranchItemModel.fromJson({
        'id': 'fuel_1',
        'branch_id': 'fuel_1',
        'name': 'Indian Oil Petrol Pump',
        'rating': 4.6,
        'reviews_count': 120,
        'is_open': true,
        'distance': '1.2 km',
        'eta_text': '5 mins',
        'address': 'MG Road, Kochi',
        'photo': '/storage/provider_photos/work/fuel.jpg',
      });

      final station = item.toFuelStationModel();

      expect(station.id, equals('fuel_1'));
      expect(station.name, equals('Indian Oil Petrol Pump'));
      expect(station.petrolPrice, isNull);
      expect(station.dieselPrice, isNull);
      expect(station.cngPrice, isNull);
      expect(station.imagePath, equals(normalizeImageUrl('/storage/provider_photos/work/fuel.jpg')));
    });
  });
}
