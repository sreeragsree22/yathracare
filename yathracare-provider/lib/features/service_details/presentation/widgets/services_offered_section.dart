import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/service_details/data/models/service_offered_item_model.dart';

class ServicesOfferedSection extends StatelessWidget {
  const ServicesOfferedSection({
    super.key,
    required this.services,
    this.isVisible = true,
  });

  final List<ServiceOfferedItemModel> services;
  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    if (!isVisible || services.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'Services Offered',
            style: AppTextStyles.headingSmall(color: AppColors.textDarkBlue)
                .copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14.0,
            ),
          ),
        ),
        const SizedBox(height: 10.0),
        SizedBox(
          height: 92.0,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: services.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8.0),
            itemBuilder: (context, index) {
              final item = services[index];
              return Container(
                width: 100.0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 6.0,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: AppColors.cardBorder, width: 1.0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 26.0,
                      width: 26.0,
                      child: Center(
                        child: _buildServiceIcon(item),
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      item.title,
                      style: AppTextStyles.caption(color: AppColors.textDarkBlue)
                          .copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 10.0,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    if (item.price != null && item.price! > 0) ...[
                      const SizedBox(height: 2.0),
                      Text(
                        '₹${item.price!.toStringAsFixed(item.price! % 1 == 0 ? 0 : 2)}',
                        style: AppTextStyles.caption(color: AppColors.primary)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 9.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildServiceIcon(ServiceOfferedItemModel item) {
    if (item.iconSvgPath != null && item.iconSvgPath!.endsWith('.svg')) {
      return SvgPicture.asset(
        item.iconSvgPath!,
        width: 24.0,
        height: 24.0,
        colorFilter: const ColorFilter.mode(
          AppColors.primary,
          BlendMode.srcIn,
        ),
      );
    }

    if (item.iconData != null) {
      return Icon(
        item.iconData,
        size: 24.0,
        color: AppColors.primary,
      );
    }

    return const Icon(
      Icons.build_rounded,
      size: 22.0,
      color: AppColors.primary,
    );
  }
}

