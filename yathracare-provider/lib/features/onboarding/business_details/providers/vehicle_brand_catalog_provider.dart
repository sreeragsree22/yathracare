import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/network/dio_client.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/vehicle_brand_catalog_model.dart';

final vehicleBrandCatalogProvider = FutureProvider<VehicleBrandCatalogData>((ref) async {
  try {
    final response = await DioClient.instance.client.get(ApiEndpoints.vehicleBrandsCatalog);
    final raw = response.data;
    if (raw is Map<String, dynamic> && raw['success'] == true) {
      final dataMap = raw['data'];
      if (dataMap is Map<String, dynamic>) {
        return VehicleBrandCatalogData.fromJson(dataMap);
      }
      if (dataMap is Map) {
        return VehicleBrandCatalogData.fromJson(Map<String, dynamic>.from(dataMap));
      }
    }
  } catch (e) {
    debugPrint('Failed to load vehicle brand catalog: $e');
  }
  return const VehicleBrandCatalogData();
});
