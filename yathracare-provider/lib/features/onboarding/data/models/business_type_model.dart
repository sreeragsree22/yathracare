class BusinessTypeModel {
  const BusinessTypeModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    this.description = '',
    this.iconPath = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String imagePath;
  final String iconPath;

  BusinessTypeModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? imagePath,
    String? iconPath,
  }) {
    return BusinessTypeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      iconPath: iconPath ?? this.iconPath,
    );
  }

  factory BusinessTypeModel.fromJson(Map<String, dynamic> json,
      [String? iconPath]) {
    final rawDesc =
        json['description']?.toString() ?? json['subtitle']?.toString() ?? '';
    final rawIcon = iconPath ?? json['icon_path']?.toString() ?? '';
    return BusinessTypeModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: rawDesc,
      description: rawDesc,
      imagePath:
          json['image_path']?.toString() ?? json['imagePath']?.toString() ?? '',
      iconPath: rawIcon,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description.isNotEmpty ? description : subtitle,
      'subtitle': subtitle,
      'image_path': imagePath,
      'icon_path': iconPath,
    };
  }
}

class SelectBusinessTypeResponse {
  const SelectBusinessTypeResponse({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  factory SelectBusinessTypeResponse.fromJson(Map<String, dynamic> json) {
    return SelectBusinessTypeResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (data != null) 'data': data,
    };
  }
}
