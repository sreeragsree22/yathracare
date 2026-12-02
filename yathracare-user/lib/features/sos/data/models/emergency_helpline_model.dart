import 'package:flutter/material.dart';

class EmergencyHelplineModel {
  final String id;
  final String name;
  final String title;
  final String number;
  final String subtitle;
  final String icon;
  final String colorHex;
  final String type;

  const EmergencyHelplineModel({
    required this.id,
    required this.name,
    required this.title,
    required this.number,
    this.subtitle = '',
    this.icon = '??',
    this.colorHex = '',
    this.type = 'general',
  });

  String get displayTitle =>
      title.isNotEmpty ? title : (name.isNotEmpty ? name : 'Emergency Helpline');

  Color get displayColor {
    if (colorHex.isNotEmpty) {
      try {
        String cleanHex = colorHex.replaceAll('#', '').trim();
        if (cleanHex.length == 6) {
          cleanHex = 'FF$cleanHex';
        }
        return Color(int.parse(cleanHex, radix: 16));
      } catch (_) {}
    }

    final lower = type.toLowerCase();
    if (lower.contains('police')) return const Color(0xFF1E88E5);
    if (lower.contains('medical') || lower.contains('ambulance')) return const Color(0xFFD32F2F);
    if (lower.contains('fire')) return const Color(0xFFE65100);
    if (lower.contains('all_in_one') || lower.contains('national')) return const Color(0xFF2E7D32);
    return const Color(0xFFD32F2F);
  }

  factory EmergencyHelplineModel.fromJson(Map<String, dynamic> json) {
    return EmergencyHelplineModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      title: json['title']?.toString() ?? json['name']?.toString() ?? '',
      number: json['number']?.toString() ?? json['phone']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      icon: json['icon']?.toString() ?? '??',
      colorHex: json['color']?.toString() ?? json['color_hex']?.toString() ?? '',
      type: json['type']?.toString() ?? 'general',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'title': title,
    'number': number,
    'subtitle': subtitle,
    'icon': icon,
    'color': colorHex,
    'type': type,
  };
}
