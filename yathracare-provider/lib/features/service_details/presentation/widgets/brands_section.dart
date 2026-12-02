import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/service_details/data/models/brand_item_model.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/brand_logo_card.dart';

class BrandsSection extends StatelessWidget {
  const BrandsSection({
    super.key,
    required this.brands,
  });

  final List<BrandItemModel> brands;

  @override
  Widget build(BuildContext context) {
    if (brands.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'Brands',
            style: AppTextStyles.headingSmall(color: AppColors.textDarkBlue)
                .copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14.0,
            ),
          ),
        ),
        const SizedBox(height: 10.0),
        SizedBox(
          height: 80.0,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: brands.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8.0),
            itemBuilder: (context, index) {
              return BrandLogoCard(brand: brands[index]);
            },
          ),
        ),
      ],
    );
  }
}

