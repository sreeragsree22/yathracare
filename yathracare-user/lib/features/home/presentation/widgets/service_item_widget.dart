import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_text_styles.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';

class ServiceItemWidget extends StatelessWidget {
  final String title;
  final String iconPath;
  final VoidCallback? onTap;

  const ServiceItemWidget({
    super.key,
    required this.title,
    required this.iconPath,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 108.0,
            height: 71.0,
            padding: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
                width: 0.8,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: AppAssetImage(
                path: iconPath,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            title,
            style: AppTextStyles.serviceLabel,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
