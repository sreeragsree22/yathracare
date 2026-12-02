import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class ServiceInfoSection extends StatelessWidget {
  const ServiceInfoSection({
    super.key,
    required this.serviceName,
    required this.description,
    required this.locationText,
    required this.statusText,
    required this.selectedTabIndex,
    required this.onTabChanged,
  });

  final String serviceName;
  final String description;
  final String locationText;
  final String statusText;
  final int selectedTabIndex;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. Business / Service Name (Centered, Bold, Dark Blue)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            serviceName,
            style: AppTextStyles.headingMedium(color: AppColors.textDarkBlue)
                .copyWith(
              fontSize: 18.0,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 12.0),

        // 2. Tab Bar: About | Photos | Review
        _buildTabBar(),
        const SizedBox(height: 14.0),

        // 3. Tab Specific Info Header (shown when About is active)
        if (selectedTabIndex == 0) ...[
          // Description with explicit 'About' heading
          if (description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About',
                      style: AppTextStyles.headingSmall(color: AppColors.textDarkBlue)
                          .copyWith(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    Text(
                      description,
                      style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                          .copyWith(
                        fontSize: 12.0,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12.0),

          // Location & Working Status Row (Only shown when actual location or status is present)
          if (locationText.trim().isNotEmpty || statusText.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  if (locationText.trim().isNotEmpty) ...[
                    const Icon(
                      Icons.location_on,
                      size: 15,
                      color: Colors.black,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        locationText.trim(),
                        style: AppTextStyles.caption(color: AppColors.textPrimary)
                            .copyWith(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  if (statusText.trim().isNotEmpty) ...[
                    if (locationText.trim().isNotEmpty) const SizedBox(width: 8),
                    // Red/Status Indicator Dot + Status Text
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE72A36),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      statusText.trim(),
                      style: AppTextStyles.caption(color: const Color(0xFFE72A36))
                          .copyWith(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildTabBar() {
    final tabs = ['About', 'Photos', 'Review'];

    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 1.0),
        ),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = selectedTabIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () => onTabChanged(index),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      tabs[index],
                      style: AppTextStyles.bodyMedium(
                        color: isSelected
                            ? AppColors.textDarkBlue
                            : AppColors.textSecondary,
                      ).copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13.0,
                      ),
                    ),
                  ),
                  Container(
                    height: 2.5,
                    color: isSelected ? AppColors.primary : Colors.transparent,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

