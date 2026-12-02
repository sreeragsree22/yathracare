class ServiceCatalogItemModel {
  const ServiceCatalogItemModel({
    required this.id,
    required this.title,
    this.iconSvgPath,
    required this.categoryId,
    this.isSelected = false,
    this.isCustom = false,
    this.price,
    this.description,
  });

  final String id;
  final String title;
  final String? iconSvgPath;
  final String categoryId;
  final bool isSelected;
  final bool isCustom;
  final double? price;
  final String? description;

  ServiceCatalogItemModel copyWith({
    String? id,
    String? title,
    String? iconSvgPath,
    String? categoryId,
    bool? isSelected,
    bool? isCustom,
    double? price,
    String? description,
  }) {
    return ServiceCatalogItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      iconSvgPath: iconSvgPath ?? this.iconSvgPath,
      categoryId: categoryId ?? this.categoryId,
      isSelected: isSelected ?? this.isSelected,
      isCustom: isCustom ?? this.isCustom,
      price: price ?? this.price,
      description: description ?? this.description,
    );
  }

  factory ServiceCatalogItemModel.fromJson(Map<String, dynamic> json) {
    return ServiceCatalogItemModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      iconSvgPath: json['icon_svg_path'] as String?,
      categoryId: json['category_id'] as String? ?? '',
      isSelected: json['is_selected'] as bool? ?? false,
      isCustom: json['is_custom'] as bool? ?? false,
      price: (json['price'] as num?)?.toDouble(),
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'icon_svg_path': iconSvgPath,
      'category_id': categoryId,
      'is_selected': isSelected,
      'is_custom': isCustom,
      'price': price,
      'description': description,
    };
  }
}
