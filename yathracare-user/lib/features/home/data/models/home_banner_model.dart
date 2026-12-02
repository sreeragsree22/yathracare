import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class HomeBannerModel {
  final int id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String actionType;
  final String? actionValue;
  final String? targetCategory;
  final String? targetUrl;
  final bool isActive;

  const HomeBannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.actionType = 'none',
    this.actionValue,
    this.targetCategory,
    this.targetUrl,
    this.isActive = true,
  });

  factory HomeBannerModel.fromJson(Map<String, dynamic> json) {
    final rawImg = json['banner_image_url']?.toString() ??
        json['image_url']?.toString() ??
        json['image']?.toString() ??
        json['banner_image']?.toString() ??
        '';

    final isActiveVal = json['is_active'];
    final bool parsedIsActive = isActiveVal is bool
        ? isActiveVal
        : (isActiveVal == 1 ||
            isActiveVal?.toString().toLowerCase() == 'true' ||
            isActiveVal?.toString() == '1' ||
            isActiveVal == null);

    final targetCat = json['target_category']?.toString();
    final targetUrl = json['target_url']?.toString();
    final actionVal = json['action_value']?.toString() ?? targetCat ?? targetUrl;

    return HomeBannerModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ??
          json['description']?.toString() ??
          '',
      imageUrl:
          rawImg.isNotEmpty ? (normalizeImageUrl(rawImg) ?? rawImg) : '',
      actionType: json['action_type']?.toString().toLowerCase() ?? 'none',
      actionValue: actionVal,
      targetCategory: targetCat,
      targetUrl: targetUrl,
      isActive: parsedIsActive,
    );
  }
}
