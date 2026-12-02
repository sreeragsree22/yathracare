import 'package:yathracare_provider/core/network/api_constants.dart';

class VehicleBrandItem {
  final int id;
  final String name;
  final String slug;
  final String vehicleCategory;
  final String logoUrl;

  const VehicleBrandItem({
    required this.id,
    required this.name,
    required this.slug,
    required this.vehicleCategory,
    required this.logoUrl,
  });

  factory VehicleBrandItem.fromJson(Map<String, dynamic> json) {
    final rawLogo = (json['logo_url'] ?? json['logo'] ?? '').toString().trim();
    return VehicleBrandItem(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (json['name'] ?? '').toString().trim(),
      slug: (json['slug'] ?? '').toString().trim(),
      vehicleCategory: (json['vehicle_category'] ?? 'Cars & SUVs').toString().trim(),
      logoUrl: resolveBrandLogoUrl(rawLogo),
    );
  }

  static String resolveBrandLogoUrl(String raw) {
    if (raw.isEmpty) return '';
    final origin = ApiConstants.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      final lower = raw.toLowerCase();
      if (lower.contains('localhost') || lower.contains('127.0.0.1') || lower.contains('10.0.2.2')) {
        final idx = raw.indexOf('/uploads/');
        if (idx != -1) {
          return '$origin/public${raw.substring(idx)}';
        }
        final storageIdx = raw.indexOf('/storage/');
        if (storageIdx != -1) {
          return '$origin${raw.substring(storageIdx)}';
        }
      }
      return raw;
    }
    final clean = raw.replaceFirst(RegExp(r'^/+'), '');
    if (clean.startsWith('uploads/') || clean.startsWith('superadmin_assets/')) {
      return '$origin/public/$clean';
    }
    return '$origin/$clean';
  }
}

class VehicleBrandCategoryGroup {
  final String name;
  final String slug;
  final int brandCount;
  final List<VehicleBrandItem> brands;

  const VehicleBrandCategoryGroup({
    required this.name,
    required this.slug,
    required this.brandCount,
    required this.brands,
  });

  factory VehicleBrandCategoryGroup.fromJson(Map<String, dynamic> json) {
    final rawBrands = json['brands'] as List<dynamic>? ?? const [];
    final parsed = rawBrands
        .whereType<Map>()
        .map((e) => VehicleBrandItem.fromJson(Map<String, dynamic>.from(e)))
        .where((b) => b.name.isNotEmpty)
        .toList();
    return VehicleBrandCategoryGroup(
      name: (json['name'] ?? '').toString().trim(),
      slug: (json['slug'] ?? '').toString().trim(),
      brandCount: int.tryParse(json['brand_count']?.toString() ?? '') ?? parsed.length,
      brands: parsed,
    );
  }
}

class VehicleBrandCatalogData {
  static const List<String> canonicalCategories = [
    'Cars & SUVs',
    'Motorcycles & Scooters',
    'Electric Vehicle Brands',
    'Trucks & Heavy Commercial Vehicles',
    'Buses & Coaches',
    'Vans & Light Commercial Vehicles',
    'Three-Wheelers & Auto Rickshaws',
    'Tractors & Agricultural Vehicles',
    'Construction & Off-Highway Equipment',
    'ATVs, UTVs & Off-Road Vehicles',
  ];

  final List<VehicleBrandCategoryGroup> categories;

  const VehicleBrandCatalogData({this.categories = const []});

  factory VehicleBrandCatalogData.fromJson(Map<String, dynamic> json) {
    final rawList = json['categories'] as List<dynamic>? ?? const [];
    final parsed = rawList
        .whereType<Map>()
        .map((e) => VehicleBrandCategoryGroup.fromJson(Map<String, dynamic>.from(e)))
        .where((c) => c.name.isNotEmpty)
        .toList();
    return VehicleBrandCatalogData(categories: parsed);
  }

  /// Resolves catalog category groups corresponding to selected vehicle types/categories,
  /// supporting both exact Super Admin category names and legacy labels.
  static List<VehicleBrandCategoryGroup> resolveMatchedCategories(
    List<VehicleBrandCategoryGroup> allGroups,
    List<String> selectedCategories,
  ) {
    if (allGroups.isEmpty || selectedCategories.isEmpty) return const [];

    final byLowerName = <String, VehicleBrandCategoryGroup>{};
    for (final g in allGroups) {
      if (g.brands.isNotEmpty) {
        byLowerName[g.name.toLowerCase().trim()] = g;
      }
    }

    final matched = <VehicleBrandCategoryGroup>[];
    final seenNames = <String>{};

    void addCategoryByName(String targetName) {
      final group = byLowerName[targetName.toLowerCase().trim()];
      if (group != null && seenNames.add(group.name)) {
        matched.add(group);
      }
    }

    for (final raw in selectedCategories) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;
      final lower = trimmed.toLowerCase();

      if (byLowerName.containsKey(lower)) {
        addCategoryByName(trimmed);
        continue;
      }

      if (lower.contains('two wheeler') ||
          lower.contains('bike') ||
          lower.contains('motorcycle') ||
          lower.contains('scooter')) {
        addCategoryByName('Motorcycles & Scooters');
      }
      if (lower.contains('four wheeler') ||
          lower.contains('cars & suvs') ||
          lower == 'car' ||
          lower == 'cars' ||
          lower == 'hatchback' ||
          lower == 'sedan' ||
          lower == 'suv' ||
          lower.contains('luxury car')) {
        addCategoryByName('Cars & SUVs');
      }
      if (lower.contains('electric') || lower == 'ev' || lower.contains('(ev)')) {
        addCategoryByName('Electric Vehicle Brands');
      }
      if (lower.contains('three wheeler') ||
          lower.contains('three-wheeler') ||
          lower.contains('auto')) {
        addCategoryByName('Three-Wheelers & Auto Rickshaws');
      }
      if (lower.contains('heavy vehicle')) {
        addCategoryByName('Trucks & Heavy Commercial Vehicles');
        addCategoryByName('Buses & Coaches');
      }
      if (lower.contains('truck')) {
        addCategoryByName('Trucks & Heavy Commercial Vehicles');
      }
      if (lower.contains('bus') || lower.contains('coach')) {
        addCategoryByName('Buses & Coaches');
      }
      if (lower.contains('commercial') || lower.contains('van') || lower.contains('muv')) {
        addCategoryByName('Vans & Light Commercial Vehicles');
      }
      if (lower.contains('tractor') || lower.contains('agricult')) {
        addCategoryByName('Tractors & Agricultural Vehicles');
      }
      if (lower.contains('construction') || lower.contains('off-highway') || lower.contains('machinery')) {
        addCategoryByName('Construction & Off-Highway Equipment');
      }
      if (lower.contains('atv') || lower.contains('utv') || lower.contains('off-road')) {
        addCategoryByName('ATVs, UTVs & Off-Road Vehicles');
      }
    }

    return matched;
  }
}
