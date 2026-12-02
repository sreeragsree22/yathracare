import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';

void main() {
  test('Check asset paths for all categories', () {
    final categories = [
      'tyre_repair',
      'Tyre Repair',
      'accessories',
      'Accessories',
      'ambulance',
      'Ambulance',
      'parking',
      'Parking',
      'workshop',
      'Workshop',
    ];

    for (final cat in categories) {
      final banner = AppImages.getHeroBannerForService(cat);
      final file = File(banner);
      print('Category: "$cat" -> banner: "$banner", exists on disk: ${file.existsSync()}');
    }
  });
}

