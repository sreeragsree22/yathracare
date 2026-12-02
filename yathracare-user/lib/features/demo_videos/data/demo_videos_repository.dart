import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/demo_videos/data/models/demo_video_model.dart';

class DemoVideosRepository {
  final DioClient dioClient;

  DemoVideosRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<List<DemoVideoModel>> fetchDemoVideos() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.demoVideos);
      if (response.statusCode == 200 && response.data != null) {
        final List raw = response.data['data'] ?? response.data['videos'] ?? [];
        return raw
            .map((item) =>
                DemoVideoModel.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList();
      }
    } catch (e) {
      debugPrint('❌ [DemoVideosRepository] fetchDemoVideos error: $e');
      rethrow;
    }
    return const [];
  }
}
