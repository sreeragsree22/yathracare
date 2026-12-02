import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class DemoVideoModel {
  final String id;
  final String title;
  final String durationText;
  final String thumbnailPath;
  final String vehicleType; // e.g. "Car", "Bike", "Truck"
  final String category; // e.g. "Tyre", "Battery", "Engine", "Brakes", "AC"
  final String videoUrl;
  final String description;
  final String thumbnailUrl;
  final int durationSeconds;

  const DemoVideoModel({
    required this.id,
    required this.title,
    this.durationText = '',
    this.thumbnailPath = '',
    this.vehicleType = 'All',
    this.category = 'General',
    required this.videoUrl,
    this.description = '',
    this.thumbnailUrl = '',
    this.durationSeconds = 0,
  });

  /// Formatted duration in standard mm:ss format: e.g. "01:35"
  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    final mStr = minutes.toString().padLeft(2, '0');
    final sStr = seconds.toString().padLeft(2, '0');
    return '$mStr:$sStr';
  }

  factory DemoVideoModel.fromJson(Map<String, dynamic> json) {
    final rawThumb = json['thumbnail_url']?.toString() ??
        json['thumbnail']?.toString() ??
        json['thumbnail_path']?.toString() ??
        '';

    final rawVideo = json['video_url']?.toString() ??
        json['video']?.toString() ??
        json['url']?.toString() ??
        '';

    final rawDuration = json['duration_seconds'] ?? json['duration'];
    final duration = rawDuration is int
        ? rawDuration
        : int.tryParse(rawDuration?.toString() ?? '0') ?? 0;

    String computedDurationText = '';
    if (duration > 0) {
      final minutes = duration ~/ 60;
      final seconds = duration % 60;
      if (minutes > 0 && seconds > 0) {
        computedDurationText =
            '$minutes min${minutes > 1 ? 's' : ''} $seconds sec';
      } else if (minutes > 0) {
        computedDurationText = '$minutes min${minutes > 1 ? 's' : ''}';
      } else {
        computedDurationText = '$seconds sec';
      }
    }

    final normalizedThumb = rawThumb.isNotEmpty
        ? (normalizeImageUrl(rawThumb) ?? rawThumb)
        : '';

    return DemoVideoModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      videoUrl: rawVideo.trim(),
      thumbnailUrl: normalizedThumb,
      thumbnailPath: normalizedThumb,
      durationSeconds: duration,
      durationText: computedDurationText,
      vehicleType: json['vehicle_type']?.toString() ?? 'All',
      category: json['category']?.toString() ?? 'General',
    );
  }
}
