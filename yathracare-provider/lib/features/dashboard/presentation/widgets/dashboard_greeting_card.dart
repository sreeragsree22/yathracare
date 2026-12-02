import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class DashboardGreetingCard extends StatelessWidget {
  const DashboardGreetingCard({
    super.key,
    this.providerName = 'Auto Care Hub',
  });

  final String providerName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 112,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFE3F0FD),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Illustration Banner
          Image.asset(
            AppImages.dashboardGreetingBanner,
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            errorBuilder: (context, error, stackTrace) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFD6E8FD), Color(0xFFF1F6FE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // Greeting Text Content
          Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 18.0, right: 120.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'Hello, $providerName',
                        style: AppTextStyles.headingMedium(
                                color: AppColors.textDarkBlue)
                            .copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('👋', style: TextStyle(fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Manage your services , track requests and grow with Yatra Care',
                  style: AppTextStyles.bodySmall(color: AppColors.textSubBlue)
                      .copyWith(
                    fontSize: 10.5,
                    height: 1.35,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
