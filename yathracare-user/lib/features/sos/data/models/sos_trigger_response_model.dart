import 'package:yathra_care/features/sos/data/models/emergency_helpline_model.dart';

class SosResponderModel {
  final String name;
  final double distanceKm;
  final String contact;

  const SosResponderModel({
    required this.name,
    required this.distanceKm,
    required this.contact,
  });

  factory SosResponderModel.fromJson(Map<String, dynamic> json) {
    return SosResponderModel(
      name: json['name']?.toString() ?? 'Emergency Responder',
      distanceKm: (json['distance_km'] is num)
          ? (json['distance_km'] as num).toDouble()
          : (double.tryParse(json['distance_km']?.toString() ?? '') ?? 0.0),
      contact: json['contact']?.toString() ?? json['phone']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'distance_km': distanceKm,
    'contact': contact,
  };
}

class SosTriggerResponseModel {
  final String sosId;
  final String status;
  final String emergencyType;
  final List<EmergencyHelplineModel> helplines;
  final List<SosResponderModel> nearbyResponders;
  final String createdAt;
  final String message;

  const SosTriggerResponseModel({
    required this.sosId,
    required this.status,
    required this.emergencyType,
    required this.helplines,
    required this.nearbyResponders,
    required this.createdAt,
    this.message = 'Emergency SOS alert recorded. Help is on the way.',
  });

  factory SosTriggerResponseModel.fromJson(Map<String, dynamic> json, {String? defaultMessage}) {
    final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;

    final id = data['sos_id']?.toString() ?? data['id']?.toString() ?? '';
    final status = data['status']?.toString() ?? 'PENDING';
    final eType = data['emergency_type']?.toString() ?? 'general';
    final cAt = data['created_at']?.toString() ?? '';

    List<EmergencyHelplineModel> parsedHelplines = [];
    if (data['helplines'] is List) {
      parsedHelplines = (data['helplines'] as List)
          .whereType<Map<String, dynamic>>()
          .map((h) => EmergencyHelplineModel.fromJson(h))
          .toList();
    }

    List<SosResponderModel> parsedResponders = [];
    if (data['nearby_responders'] is List) {
      parsedResponders = (data['nearby_responders'] as List)
          .whereType<Map<String, dynamic>>()
          .map((r) => SosResponderModel.fromJson(r))
          .toList();
    }

    return SosTriggerResponseModel(
      sosId: id,
      status: status,
      emergencyType: eType,
      helplines: parsedHelplines,
      nearbyResponders: parsedResponders,
      createdAt: cAt,
      message: json['message']?.toString() ?? defaultMessage ?? 'Emergency SOS alert recorded. Help is on the way.',
    );
  }
}
