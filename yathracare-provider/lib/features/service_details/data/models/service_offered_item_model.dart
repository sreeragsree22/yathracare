import 'package:flutter/material.dart';

final class ServiceOfferedItemModel {
  const ServiceOfferedItemModel({
    required this.id,
    required this.title,
    this.iconSvgPath,
    this.iconData,
    this.price,
  });

  final String id;
  final String title;
  final String? iconSvgPath;
  final IconData? iconData;
  final double? price;

  factory ServiceOfferedItemModel.fromJson(Map<String, dynamic> json) {
    return ServiceOfferedItemModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      iconSvgPath: json['icon_svg_path'] as String?,
      price: (json['price'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      if (iconSvgPath != null) 'icon_svg_path': iconSvgPath,
      if (price != null) 'price': price,
    };
  }
}

