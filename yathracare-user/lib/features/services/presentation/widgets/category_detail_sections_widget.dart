import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';

class CategoryDetailSectionsWidget {
  /// Resolves known brand logo icon
  static String? getBrandIcon(String brandName) {
    final b = brandName.toLowerCase();
    if (b.contains('suzuki') || b.contains('maruti')) return AppIcons.suzuki;
    if (b.contains('tata')) return AppIcons.tata;
    if (b.contains('honda')) return AppIcons.honda;
    if (b.contains('toyota')) return AppIcons.toyota;
    if (b.contains('bmw')) return AppIcons.bmw;
    if (b.contains('kia')) return AppIcons.kia;
    return null;
  }

  /// Builds Supported Brands Section dynamically. Completely hides if list is empty.
  static Widget buildSupportedBrandsSection(
    BuildContext context,
    List<String> supportedBrands, {
    String title = 'Supported Brands',
    Map<String, String>? brandLogos,
  }) {
    if (supportedBrands.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 15.0,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 10.0),
        SizedBox(
          height: 72.0,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: supportedBrands.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10.0),
            itemBuilder: (context, index) {
              final brand = supportedBrands[index];
              final logoUrl = brandLogos?[brand.toLowerCase().trim()];
              final icon = (logoUrl != null && logoUrl.isNotEmpty) ? logoUrl : getBrandIcon(brand);

              return Container(
                width: 90.0,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12.0),
                  border:
                      Border.all(color: cs.outline.withAlpha(50), width: 0.8),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 28.0,
                      width: 50.0,
                      child: Center(
                        child: icon != null && icon.isNotEmpty
                            ? AppAssetImage(
                                path: icon,
                                fit: BoxFit.contain,
                              )
                            : Text(
                                brand.isNotEmpty ? brand[0].toUpperCase() : 'B',
                                style: TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                  color: cs.primary,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      brand,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20.0),
      ],
    );
  }

  /// Builds Supported Vehicles Section dynamically. Completely hides if list is empty.
  static Widget buildSupportedVehiclesSection(
    BuildContext context,
    List<String> supportedVehicles, {
    String title = 'Supported Vehicles',
  }) {
    if (supportedVehicles.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 15.0,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 10.0),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: supportedVehicles.map((vehicle) {
            final isBike = vehicle.toLowerCase().contains('two') ||
                vehicle.toLowerCase().contains('bike') ||
                vehicle.toLowerCase().contains('scooter');
            final icon = isBike
                ? Icons.two_wheeler_rounded
                : Icons.directions_car_rounded;

            return Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10.0),
                border: Border.all(color: cs.outline.withAlpha(50), width: 0.8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16.0, color: cs.primary),
                  const SizedBox(width: 6.0),
                  Text(
                    vehicle,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20.0),
      ],
    );
  }

  /// Builds Website Clickable Row. Hides if empty or invalid.
  static Widget buildWebsiteRow(BuildContext context, String? websiteUrl) {
    if (websiteUrl == null || websiteUrl.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    final cleanUrl = websiteUrl.trim();
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
      child: InkWell(
        onTap: () async {
          final uri = Uri.tryParse(
            cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://')
                ? cleanUrl
                : 'https://$cleanUrl',
          );
          if (uri != null && await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        },
        borderRadius: BorderRadius.circular(8.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: cs.primary.withAlpha(15),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: cs.primary.withAlpha(40), width: 0.8),
          ),
          child: Row(
            children: [
              Icon(Icons.language_rounded, size: 16.0, color: cs.primary),
              const SizedBox(width: 8.0),
              Expanded(
                child: Text(
                  cleanUrl,
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                    decoration: TextDecoration.underline,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.open_in_new_rounded, size: 14.0, color: cs.primary),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds Payment Methods Row/Chips. Hides if empty.
  static Widget buildPaymentMethodsRow(
      BuildContext context, List<String> paymentMethods) {
    if (paymentMethods.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.payment_rounded,
                  size: 16.0, color: cs.onSurfaceVariant),
              const SizedBox(width: 6.0),
              Text(
                'Payment Methods',
                style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: Wrap(
              spacing: 6.0,
              runSpacing: 4.0,
              alignment: WrapAlignment.end,
              children: paymentMethods.map((m) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6.0, vertical: 2.0),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4.0),
                    border:
                        Border.all(color: cs.outline.withAlpha(60), width: 0.6),
                  ),
                  child: Text(
                    m,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: cs.onSurface,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Safely launches the phone dialer with a contact number
  static Future<bool> launchPhoneDialer(String? rawPhoneNumber, {BuildContext? context}) {
    return PhoneDialerUtil.launchDialer(context, rawPhoneNumber);
  }

  /// Builds Category-Specific Information Section with readable keys
  static Widget buildCategorySpecificSection(
    BuildContext context,
    Map<String, dynamic> categorySpecificData, {
    String title = 'Details',
    Set<String> excludedKeys = const {},
  }) {
    if (categorySpecificData.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    final entries = <MapEntry<String, String>>[];
    final lowerExcluded = excludedKeys.map((k) => k.toLowerCase()).toSet();

    for (final e in categorySpecificData.entries) {
      final key = e.key.trim();
      final val = e.value;
      if (val == null) continue;

      final norm = key.toLowerCase();

      // Skip internal keys, raw arrays, or fields that have dedicated UI sections
      if (norm.contains('cctv') ||
          norm.contains('pickup') ||
          norm.contains('scrap') ||
          norm.contains('amenit') ||
          norm.contains('service_offered') ||
          norm.contains('services_offered') ||
          norm.contains('station_highlight') ||
          norm.contains('staff') ||
          norm.contains('mechanic') ||
          norm.contains('worker') ||
          norm.contains('payment_method') ||
          norm.contains('payment_mode') ||
          norm == 'payments' ||
          norm.contains('supported_brand') ||
          norm.contains('supported_brands') ||
          norm.contains('brand_supported') ||
          norm.contains('brands_supported') ||
          norm.contains('supported_vehicle') ||
          norm.contains('supported_vehicles') ||
          norm.contains('vehicle_supported') ||
          norm.contains('vehicles_supported') ||
          norm == 'vehicles' ||
          norm == 'brands' ||
          norm == 'about' ||
          norm == 'about_text' ||
          norm == 'about_us' ||
          norm == 'description' ||
          norm == 'website' ||
          norm.contains('language') ||
          norm.contains('working_hour') ||
          norm.contains('working_day') ||
          norm.contains('opening_time') ||
          norm.contains('closing_time') ||
          norm == 'phone' ||
          norm == 'phone_number' ||
          norm == 'contact_number' ||
          norm == 'mobile' ||
          norm == 'whatsapp' ||
          norm == 'whatsapp_number' ||
          norm == 'email' ||
          norm == 'popular_vehicles' ||
          norm.contains('popular_car') ||
          norm.contains('popular_bike') ||
          norm.contains('available_car') ||
          norm.contains('available_bike') ||
          norm.contains('car_type') ||
          norm.contains('bike_type') ||
          norm.contains('experience') ||
          norm == 'pricing' ||
          norm == 'rates' ||
          lowerExcluded.contains(norm)) {
        continue;
      }

      String label = _formatKeyLabel(key);
      String displayVal = _formatValue(val);
      if (displayVal.isNotEmpty) {
        entries.add(MapEntry(label, displayVal));
      }
    }

    if (entries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 15.0,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 10.0),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: cs.outline.withAlpha(50), width: 0.8),
          ),
          child: Column(
            children: [
              for (int i = 0; i < entries.length; i++) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entries[i].key,
                      style: TextStyle(
                        fontSize: 12.0,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12.0),
                    Flexible(
                      child: Text(
                        entries[i].value,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (i < entries.length - 1)
                  Divider(height: 16.0, color: cs.outline.withAlpha(40)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20.0),
      ],
    );
  }

  /// Builds Supported Tyre Brands Section dynamically. Completely hides if list is empty.
  static Widget buildSupportedTyreBrandsSection(
    BuildContext context,
    List<String> supportedTyreBrands, {
    String title = 'Supported Tyre Brands',
  }) {
    if (supportedTyreBrands.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 15.0,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 10.0),
        SizedBox(
          height: 42.0,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: supportedTyreBrands.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8.0),
            itemBuilder: (context, index) {
              final brand = supportedTyreBrands[index];
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10.0),
                  border:
                      Border.all(color: cs.outline.withAlpha(50), width: 0.8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.tire_repair_outlined,
                        size: 16.0, color: AppColors.primary),
                    const SizedBox(width: 6.0),
                    Text(
                      brand,
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20.0),
      ],
    );
  }

  static String _formatKeyLabel(String rawKey) {
    final lower = rawKey.toLowerCase().trim();
    if (lower == 'model_name') return 'Model';
    if (lower == 'body_type') return 'Body Type';
    if (lower == 'fuel_type') return 'Fuel Type';
    if (lower == 'vehicle_type') return 'Vehicle Type';
    if (lower == 'reg_year' || lower == 'year') return 'Year';
    if (lower == 'seating_capacity') return 'Seating';
    if (lower == 'transmission_type') return 'Transmission';

    return rawKey
        .replaceAll('_', ' ')
        .split(' ')
        .where((s) => s.isNotEmpty)
        .map((s) => s[0].toUpperCase() + s.substring(1))
        .join(' ');
  }

  static String _formatValue(dynamic val) {
    if (val is bool) {
      return val ? 'Yes' : 'No';
    } else if (val is List) {
      if (val.isEmpty) return '';
      if (val.first is Map) {
        return val.map((item) {
          if (item is Map) {
            return item.entries
                .where((e) => e.key.toString().toLowerCase() != 'id' && !e.key.toString().toLowerCase().contains('image'))
                .map((e) => '${_formatKeyLabel(e.key.toString())}: ${e.value}')
                .join(' • ');
          }
          return item.toString();
        }).join('\n');
      }
      return val.map((e) => e.toString()).join(', ');
    } else if (val is Map) {
      return val.entries
          .map((e) => '${_formatKeyLabel(e.key.toString())}: ${e.value}')
          .join(', ');
    }
    final s = val.toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null') return '';
    final numVal = int.tryParse(s.replaceAll(',', ''));
    if (numVal != null && numVal >= 1000) {
      return numVal.toString().replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          );
    }
    return s;
  }
}
