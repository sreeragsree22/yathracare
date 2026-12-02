import 'package:flutter/foundation.dart';

@immutable
class BrandServiceModel {
  final String id;
  final String title;
  final String description;
  final String? iconPath;
  final double startingPrice;
  final double? originalPrice;
  final String durationText;
  final String? badgeTag;
  final double rating;
  final List<String> features;

  const BrandServiceModel({
    required this.id,
    required this.title,
    required this.description,
    this.iconPath,
    required this.startingPrice,
    this.originalPrice,
    required this.durationText,
    this.badgeTag,
    this.rating = 4.8,
    this.features = const [],
  });

  factory BrandServiceModel.fromJson(Map<String, dynamic> json) {
    return BrandServiceModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      iconPath: json['iconPath'] as String?,
      startingPrice: (json['startingPrice'] as num?)?.toDouble() ?? 0.0,
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
      durationText: json['durationText'] as String? ?? '',
      badgeTag: json['badgeTag'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      features: (json['features'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'iconPath': iconPath,
      'startingPrice': startingPrice,
      'originalPrice': originalPrice,
      'durationText': durationText,
      'badgeTag': badgeTag,
      'rating': rating,
      'features': features,
    };
  }
}
