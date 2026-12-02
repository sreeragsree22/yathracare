import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/vehicles/data/models/user_vehicle_model.dart';

class UserVehiclesRepository {
  final DioClient dioClient;

  UserVehiclesRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  /// Fetch user registered vehicles from GET /api/user/vehicles
  Future<List<UserVehicleModel>> fetchVehicles() async {
    try {
      final response = await dioClient.client.get(ApiEndpoints.userVehicles);
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        List<dynamic>? list;
        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is List) {
            list = rawData['data'] as List<dynamic>;
          } else if (rawData['vehicles'] is List) {
            list = rawData['vehicles'] as List<dynamic>;
          }
        } else if (rawData is List) {
          list = rawData;
        }

        if (list != null) {
          return list
              .whereType<Map<String, dynamic>>()
              .map((json) => UserVehicleModel.fromJson(json))
              .toList();
        }
      }
      return const [];
    } on DioException catch (e) {
      debugPrint('❌ [UserVehiclesRepository] fetchVehicles DioException: ${e.message}');
      return const [];
    } catch (e) {
      debugPrint('❌ [UserVehiclesRepository] fetchVehicles error: $e');
      return const [];
    }
  }

  /// Add a vehicle via POST /api/user/vehicles (supports multipart/form-data when an image is attached)
  Future<UserVehicleModel> addVehicle(
    UserVehicleModel vehicle, {
    File? imageFile,
  }) async {
    try {
      Response response;
      if (imageFile != null) {
        final formMap = <String, dynamic>{
          'vehicle_type': vehicle.vehicleType,
          'brand': vehicle.brand.isNotEmpty ? vehicle.brand : vehicle.model,
          'model': vehicle.model,
          if (vehicle.variant != null && vehicle.variant!.isNotEmpty) 'variant': vehicle.variant,
          'fuel_type': vehicle.fuelType,
          'registration_number': vehicle.registrationNumber,
          if (vehicle.year != null && vehicle.year! > 0) 'year': vehicle.year.toString(),
          if (vehicle.color != null && vehicle.color!.trim().isNotEmpty) 'color': vehicle.color!.trim(),
          'is_active': vehicle.isActive ? 1 : 0,
        };

        final fileName = imageFile.path.split(Platform.pathSeparator).last;
        // Exact multipart field names matching backend: image & vehicle_image
        formMap['image'] = await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        );
        formMap['vehicle_image'] = await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        );

        final formData = FormData.fromMap(formMap);
        response = await dioClient.client.post(
          ApiEndpoints.userVehicles,
          data: formData,
        );
      } else {
        response = await dioClient.client.post(
          ApiEndpoints.userVehicles,
          data: vehicle.toJson(),
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final rawData = response.data;
        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is Map<String, dynamic>) {
            return UserVehicleModel.fromJson(rawData['data'] as Map<String, dynamic>);
          } else if (rawData['vehicle'] is Map<String, dynamic>) {
            return UserVehicleModel.fromJson(rawData['vehicle'] as Map<String, dynamic>);
          } else if (rawData['id'] != null) {
            return UserVehicleModel.fromJson(rawData);
          }
        }
      }
      return vehicle;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to add vehicle');
      debugPrint('❌ [UserVehiclesRepository] addVehicle error: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [UserVehiclesRepository] addVehicle error: $e');
      rethrow;
    }
  }

  /// Update an existing vehicle via PUT /api/user/vehicles/{id} (or multipart POST with _method=PUT)
  Future<UserVehicleModel> updateVehicle(
    String id,
    UserVehicleModel vehicle, {
    File? imageFile,
  }) async {
    try {
      Response response;
      if (imageFile != null) {
        final formMap = <String, dynamic>{
          'vehicle_type': vehicle.vehicleType,
          'brand': vehicle.brand,
          'model': vehicle.model,
          'variant': vehicle.variant ?? '',
          'fuel_type': vehicle.fuelType,
          'registration_number': vehicle.registrationNumber,
          if (vehicle.year != null) 'year': vehicle.year.toString(),
          if (vehicle.color != null && vehicle.color!.trim().isNotEmpty) 'color': vehicle.color!.trim(),
          'is_active': vehicle.isActive ? 1 : 0,
          '_method': 'PUT',
        };

        final fileName = imageFile.path.split(Platform.pathSeparator).last;
        formMap['vehicle_image'] = await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        );

        final formData = FormData.fromMap(formMap);
        response = await dioClient.client.post(
          ApiEndpoints.userVehicleDetail(id),
          data: formData,
        );
      } else {
        response = await dioClient.client.put(
          ApiEndpoints.userVehicleDetail(id),
          data: vehicle.toJson(),
        );
      }

      if (response.statusCode == 200) {
        final rawData = response.data;
        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is Map<String, dynamic>) {
            return UserVehicleModel.fromJson(rawData['data'] as Map<String, dynamic>);
          } else if (rawData['vehicle'] is Map<String, dynamic>) {
            return UserVehicleModel.fromJson(rawData['vehicle'] as Map<String, dynamic>);
          } else if (rawData['id'] != null) {
            return UserVehicleModel.fromJson(rawData);
          }
        }
      }
      return vehicle.copyWith(id: id);
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to update vehicle');
      debugPrint('❌ [UserVehiclesRepository] updateVehicle error: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [UserVehiclesRepository] updateVehicle error: $e');
      rethrow;
    }
  }

  /// Delete a vehicle via DELETE /api/user/vehicles/{id}
  Future<bool> deleteVehicle(String id) async {
    try {
      final response = await dioClient.client.delete(
        ApiEndpoints.userVehicleDetail(id),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to delete vehicle');
      debugPrint('❌ [UserVehiclesRepository] deleteVehicle error: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [UserVehiclesRepository] deleteVehicle error: $e');
      rethrow;
    }
  }

  /// Fetch vehicle brands from GET /api/user/brands
  Future<List<String>> fetchBrands() async {
    try {
      final response = await dioClient.client.get(ApiEndpoints.userBrands);
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        List<dynamic>? list;
        if (rawData is Map<String, dynamic> && rawData['data'] is List) {
          list = rawData['data'] as List<dynamic>;
        } else if (rawData is List) {
          list = rawData;
        }

        if (list != null) {
          return list.map((item) {
            if (item is Map && item['name'] != null) {
              return item['name'].toString();
            }
            return item.toString();
          }).toList();
        }
      }
      return getDefaultBrands();
    } catch (e) {
      debugPrint('ℹ️ [UserVehiclesRepository] fetchBrands error (using fallback): $e');
      return getDefaultBrands();
    }
  }

  List<String> getDefaultBrands() => const [
    'Maruti Suzuki',
    'Hyundai',
    'Tata',
    'Mahindra',
    'Toyota',
    'Honda',
    'Kia',
    'Volkswagen',
    'Skoda',
    'MG',
    'BMW',
    'Mercedes-Benz',
    'Audi',
    'Royal Enfield',
    'Hero',
    'Bajaj',
    'TVS',
    'Yamaha',
  ];

  List<UserVehicleModel> getMockVehicles() => const [];
}
