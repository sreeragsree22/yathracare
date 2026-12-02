import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class FavoriteItemModel {
  final int id;
  final String branchId;
  final String categoryId;
  final String branchName;
  final String address;
  final String? photo;

  const FavoriteItemModel({
    required this.id,
    required this.branchId,
    required this.categoryId,
    required this.branchName,
    required this.address,
    this.photo,
  });

  factory FavoriteItemModel.fromJson(Map<String, dynamic> json) {
    final cleanPhoto = normalizeImageUrl(json['photo']?.toString());

    final parsedId = (json['id'] as num?)?.toInt() ??
        int.tryParse(json['id']?.toString() ?? '') ??
        0;

    return FavoriteItemModel(
      id: parsedId,
      branchId: json['branch_id']?.toString().trim() ?? '',
      categoryId: json['category_id']?.toString().trim() ?? '',
      branchName: json['branch_name']?.toString().trim() ??
          json['name']?.toString().trim() ??
          'Service Branch',
      address: json['address']?.toString().trim() ?? '',
      photo: cleanPhoto,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'category_id': categoryId,
        'branch_name': branchName,
        'address': address,
        if (photo != null) 'photo': photo,
      };

  FavoriteItemModel copyWith({
    int? id,
    String? branchId,
    String? categoryId,
    String? branchName,
    String? address,
    String? photo,
  }) {
    return FavoriteItemModel(
      id: id ?? this.id,
      branchId: branchId ?? this.branchId,
      categoryId: categoryId ?? this.categoryId,
      branchName: branchName ?? this.branchName,
      address: address ?? this.address,
      photo: photo ?? this.photo,
    );
  }
}

class UserFavoritesResponse {
  final bool success;
  final String message;
  final List<FavoriteItemModel> data;

  const UserFavoritesResponse({
    required this.success,
    this.message = '',
    this.data = const [],
  });

  factory UserFavoritesResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] == true;
    final message = json['message']?.toString() ?? '';
    final rawData = json['data'];
    final List<FavoriteItemModel> items = [];

    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          items.add(FavoriteItemModel.fromJson(item));
        }
      }
    }

    return UserFavoritesResponse(
      success: success,
      message: message,
      data: items,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'message': message,
        'data': data.map((e) => e.toJson()).toList(),
      };
}

class ToggleFavoriteRequest {
  final String branchId;
  final String categoryId;

  const ToggleFavoriteRequest({
    required this.branchId,
    required this.categoryId,
  });

  Map<String, dynamic> toJson() => {
        'branch_id': branchId,
        'category_id': categoryId,
      };
}

class ToggleFavoriteResponse {
  final bool success;
  final bool isFavorite;
  final String message;

  const ToggleFavoriteResponse({
    required this.success,
    required this.isFavorite,
    this.message = '',
  });

  factory ToggleFavoriteResponse.fromJson(Map<String, dynamic> json) {
    return ToggleFavoriteResponse(
      success: json['success'] == true,
      isFavorite: json['is_favorite'] == true ||
          json['is_favorite'] == 1 ||
          json['is_favorite'] == 'true',
      message: json['message']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'is_favorite': isFavorite,
        'message': message,
      };
}
