import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/address/domain/models/address_model.dart';

class AddressRepository {
  final DioClient dioClient;

  AddressRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  /// Fetch all saved addresses from GET /api/user/addresses
  Future<List<AddressModel>> fetchAddresses() async {
    try {
      final response = await dioClient.client.get(ApiEndpoints.userAddresses);
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        List<dynamic>? list;
        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is List) {
            list = rawData['data'] as List<dynamic>;
          } else if (rawData['addresses'] is List) {
            list = rawData['addresses'] as List<dynamic>;
          }
        } else if (rawData is List) {
          list = rawData;
        }

        if (list != null) {
          return list
              .whereType<Map<String, dynamic>>()
              .map((json) => AddressModel.fromJson(json))
              .toList();
        }
      }
      return const [];
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to fetch addresses');
      debugPrint('❌ [AddressRepository] fetchAddresses DioException: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [AddressRepository] fetchAddresses error: $e');
      rethrow;
    }
  }

  /// Create a new address via POST /api/user/addresses
  Future<AddressModel> createAddress(AddressModel address) async {
    try {
      final response = await dioClient.client.post(
        ApiEndpoints.userAddresses,
        data: address.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final rawData = response.data;
        if (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>) {
          return AddressModel.fromJson(rawData['data'] as Map<String, dynamic>);
        }
      }
      return address;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to add address');
      debugPrint('❌ [AddressRepository] createAddress error: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [AddressRepository] createAddress error: $e');
      rethrow;
    }
  }

  /// Update an existing address via PUT /api/user/addresses/{id}
  Future<AddressModel> updateAddress(String id, AddressModel address) async {
    try {
      final response = await dioClient.client.put(
        ApiEndpoints.userAddressDetail(id),
        data: address.toJson(),
      );

      if (response.statusCode == 200) {
        final rawData = response.data;
        if (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>) {
          return AddressModel.fromJson(rawData['data'] as Map<String, dynamic>);
        }
      }
      return address.copyWith(id: id);
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to update address');
      debugPrint('❌ [AddressRepository] updateAddress error: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [AddressRepository] updateAddress error: $e');
      rethrow;
    }
  }

  /// Delete an address via DELETE /api/user/addresses/{id}
  Future<bool> deleteAddress(String id) async {
    try {
      final response = await dioClient.client.delete(
        ApiEndpoints.userAddressDetail(id),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to delete address');
      debugPrint('❌ [AddressRepository] deleteAddress error: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [AddressRepository] deleteAddress error: $e');
      rethrow;
    }
  }
}
