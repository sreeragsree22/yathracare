import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';

class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({
    super.key,
    this.onMenuPressed,
    this.onNotificationPressed,
  });

  final VoidCallback? onMenuPressed;
  final VoidCallback? onNotificationPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(providerOnlineStatusProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Hamburger Menu Icon
          InkWell(
            onTap: onMenuPressed ?? () => Scaffold.of(context).openDrawer(),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(6.0),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.menu_rounded,
                size: 24,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          // Center: YATRA CARE Official Logo
          Transform.translate(
            offset: const Offset(0, -2),
            child: Image.asset(
              AppImages.yatraLogo,
              height: 48,
              width: 110,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.directions_car_rounded,
                      color: AppColors.primary, size: 24),
                  const SizedBox(width: 6),
                  Text('YATRA CARE',
                      style:
                          AppTextStyles.headingSmall(color: AppColors.primary)),
                ],
              ),
            ),
          ),

          // Right: Notifications Bell + Availability Toggle Switch
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Notification Bell Icon with Unread Indicator
              InkWell(
                onTap: onNotificationPressed ??
                    () => Navigator.of(context)
                        .pushNamed(AppRouter.notifications),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(6.0),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        size: 22,
                        color: AppColors.textPrimary,
                      ),
                      Positioned(
                        top: 1,
                        right: 1,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Custom Online/Offline Toggle Switch
              GestureDetector(
                onTap: () {
                  ref.read(providerOnlineStatusProvider.notifier).state =
                      !isOnline;
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color:
                        isOnline ? AppColors.primary : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isOnline) ...[
                        const SizedBox(width: 4),
                        Text(
                          'ON',
                          style:
                              AppTextStyles.caption(color: AppColors.textWhite)
                                  .copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ] else ...[
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'OFF',
                          style:
                              AppTextStyles.caption(color: AppColors.textWhite)
                                  .copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
