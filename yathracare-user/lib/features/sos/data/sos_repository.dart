import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/sos/data/models/emergency_helpline_model.dart';
import 'package:yathra_care/features/sos/data/models/sos_trigger_response_model.dart';

class SosRepository {
  final DioClient _dioClient;

  SosRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  /// Fetch dynamic emergency helplines from GET /api/user/sos/helplines
  Future<List<EmergencyHelplineModel>> fetchHelplines() async {
    try {
      final response = await _dioClient.client.get(ApiEndpoints.sosHelplines);

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        List<dynamic>? list;

        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is List) {
            list = rawData['data'] as List<dynamic>;
          } else if (rawData['helplines'] is List) {
            list = rawData['helplines'] as List<dynamic>;
          }
        } else if (rawData is List) {
          list = rawData;
        }

        if (list != null && list.isNotEmpty) {
          return list
              .whereType<Map<String, dynamic>>()
              .map((json) => EmergencyHelplineModel.fromJson(json))
              .toList();
        }
      }
    } on DioException catch (e) {
      debugPrint('ℹ️ [SosRepository] fetchHelplines DioException: ${e.message}');
    } catch (e) {
      debugPrint('❌ [SosRepository] fetchHelplines error: $e');
    }

    // Safety fallback: standard Indian emergency helpline numbers
    return const [
      EmergencyHelplineModel(
        id: '1',
        name: 'National Emergency',
        title: 'National Emergency',
        number: '112',
        subtitle: 'All-in-One Helpline',
        icon: '?',
        colorHex: '#2E7D32',
        type: 'all_in_one',
      ),
      EmergencyHelplineModel(
        id: '2',
        name: 'Police Helpline',
        title: 'Police Helpline',
        number: '100',
        subtitle: 'State Police Emergency',
        icon: '??',
        colorHex: '#1E88E5',
        type: 'police',
      ),
      EmergencyHelplineModel(
        id: '3',
        name: 'Ambulance & Medical',
        title: 'Ambulance Service',
        number: '108',
        subtitle: 'Medical Emergency & Rescue',
        icon: '??',
        colorHex: '#D32F2F',
        type: 'medical',
      ),
      EmergencyHelplineModel(
        id: '4',
        name: 'Fire Force',
        title: 'Fire Force',
        number: '101',
        subtitle: 'Fire & Disaster Rescue',
        icon: '??',
        colorHex: '#E65100',
        type: 'fire',
      ),
    ];
  }

  /// Trigger emergency SOS alert via POST /api/user/sos/trigger
  Future<SosTriggerResponseModel> triggerSos({
    required double latitude,
    required double longitude,
    required String address,
    required String emergencyType,
    int? vehicleId,
    String? note,
  }) async {
    try {
      final body = <String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'emergency_type': emergencyType,
      };

      if (vehicleId != null) {
        body['vehicle_id'] = vehicleId;
      }
      if (note != null && note.trim().isNotEmpty) {
        body['note'] = note.trim();
      }

      final response = await _dioClient.client.post(
        ApiEndpoints.sosTrigger,
        data: body,
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data != null) {
        final rawData = response.data;
        if (rawData is Map<String, dynamic>) {
          return SosTriggerResponseModel.fromJson(rawData);
        }
      }

      throw Exception('Unexpected server response format');
    } on DioException catch (e) {
      final msg = (e.response?.data is Map && (e.response?.data as Map)['message'] != null)
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to trigger SOS alert');
      debugPrint('❌ [SosRepository] triggerSos error: $msg');
      throw Exception(msg);
    } catch (e) {
      debugPrint('❌ [SosRepository] triggerSos error: $e');
      rethrow;
    }
  }
}
