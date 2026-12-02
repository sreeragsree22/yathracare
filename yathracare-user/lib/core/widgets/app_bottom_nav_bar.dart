import 'package:flutter/material.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/features/sos/presentation/screens/sos_emergency_screen.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTapTab;
  final VoidCallback? onTapSos;

  const AppBottomNavBar({
    super.key,
    this.currentIndex = 0,
    this.onTapTab,
    this.onTapSos,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    final capsuleColor = cs.surface;
    final shadowColor = isDark ? Colors.black38 : cs.onSurface.withAlpha(20);

    return SafeArea(
      top: false,
      child: Container(
        color: Colors.transparent,
        height: 50.0,
        margin: const EdgeInsets.only(bottom: 6.0),
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Left Capsule (Home, Services)
            Expanded(
              child: Container(
                height: 45.0,
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                decoration: BoxDecoration(
                  color: capsuleColor,
                  borderRadius: BorderRadius.circular(28.0),
                  border: isDark
                      ? Border.all(color: AppColors.darkOutline, width: 0.8)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: shadowColor,
                      blurRadius: 4.0,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      context: context,
                      index: 0,
                      iconPath: AppIcons.home,
                      label: 'Home',
                    ),
                    _buildNavItem(
                      context: context,
                      index: 1,
                      iconPath: AppIcons.services,
                      label: 'Services',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4.0),

            // Center SOS Capsule
            _buildSosButton(context),

            const SizedBox(width: 4.0),

            // Right Capsule (Notification, Profile)
            Expanded(
              child: Container(
                height: 45.0,
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                decoration: BoxDecoration(
                  color: capsuleColor,
                  borderRadius: BorderRadius.circular(28.0),
                  border: isDark
                      ? Border.all(color: AppColors.darkOutline, width: 0.8)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: shadowColor,
                      blurRadius: 4.0,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      context: context,
                      index: 2,
                      iconPath: AppIcons.alert,
                      label: 'Notification',
                    ),
                    _buildNavItem(
                      context: context,
                      index: 3,
                      iconPath: AppIcons.profile,
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required String iconPath,
    required String label,
  }) {
    final cs = Theme.of(context).colorScheme;
    final isSelected = currentIndex == index;
    final iconColor = isSelected ? cs.primary : cs.onSurface.withAlpha(180);
    final textColor = isSelected ? cs.primary : cs.onSurface.withAlpha(180);

    return InkWell(
      onTap: () => onTapTab?.call(index),
      borderRadius: BorderRadius.circular(20.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppAssetImage(
              path: iconPath,
              width: 20.0,
              height: 20.0,
              color: iconColor,
            ),
            const SizedBox(height: 2.0),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSosButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTapSos != null) {
          onTapSos!();
        }
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SosEmergencyScreen()),
        );
      },
      child: Container(
        width: 68.0,
        height: 45.0,
        decoration: BoxDecoration(
          color: AppColors.sosRed,
          borderRadius: BorderRadius.circular(28.0),
          boxShadow: [
            BoxShadow(
              color: AppColors.sosRed.withAlpha(70),
              blurRadius: 6.0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppAssetImage(
              path: AppIcons.phonecall,
              width: 20.0,
              height: 20.0,
              color: AppColors.white,
            ),
            SizedBox(height: 2.0),
            Text(
              'SOS',
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
