final class BrandItemModel {
  const BrandItemModel({
    required this.name,
    this.logoAssetPath,
    this.logoNetworkUrl,
    this.isCustom = false,
  });

  final String name;
  final String? logoAssetPath;
  final String? logoNetworkUrl;
  final bool isCustom;

  factory BrandItemModel.fromJson(Map<String, dynamic> json) {
    return BrandItemModel(
      name: json['name'] as String? ?? '',
      logoAssetPath: json['logo_asset_path'] as String?,
      logoNetworkUrl: json['logo_network_url'] as String?,
      isCustom: json['is_custom'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      if (logoAssetPath != null) 'logo_asset_path': logoAssetPath,
      if (logoNetworkUrl != null) 'logo_network_url': logoNetworkUrl,
      'is_custom': isCustom,
    };
  }
}

