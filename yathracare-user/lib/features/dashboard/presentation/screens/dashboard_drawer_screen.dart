import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/features/auth/presentation/screens/login_screen.dart';
import 'package:yathra_care/features/auth/providers/auth_provider.dart';
import 'package:yathra_care/features/dashboard/presentation/screens/documents_vehicle_list_screen.dart';
import 'package:yathra_care/features/reviews/presentation/screens/reviews_screen.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';

class DashboardDrawerScreen extends ConsumerWidget {
  const DashboardDrawerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    // Shared Profile State
    final user = ref.watch(userProfileProvider);
    final personalInfo = ref.watch(personalInfoProvider);
    final profileAvatarFile = ref.watch(profileAvatarFileProvider);
    final personalAddress = ref.watch(personalAddressProvider);

    final displayName = personalInfo['fullName']?.isNotEmpty == true
        ? personalInfo['fullName']!
        : user.fullName;

    final displayLocation = personalAddress.state.isNotEmpty
        ? '${personalAddress.state}, India'
        : 'Kerala, India';

    ImageProvider? avatarImageProvider;
    if (profileAvatarFile != null) {
      avatarImageProvider = FileImage(profileAvatarFile);
    } else if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
      avatarImageProvider = NetworkImage(user.avatarUrl!);
    } else if (user.profileImageUrl != null &&
        user.profileImageUrl!.isNotEmpty &&
        user.profileImageUrl!.startsWith('assets/')) {
      avatarImageProvider = AssetImage(user.profileImageUrl!);
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Semi-transparent backdrop overlay
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              color: Colors.black45,
            ),
          ),

          // Drawer Body placed at top-left corner (compact height, starting from top 0.0)
          Positioned(
            top: 0.0,
            left: 0.0,
            width: MediaQuery.of(context).size.width * 0.62,
            child: Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(20.0),
                    bottomRight: Radius.circular(20.0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(50),
                      blurRadius: 12.0,
                      offset: const Offset(2.0, 4.0),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Profile Header Card with Blue Curved Section
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(
                        12.0,
                        MediaQuery.of(context).padding.top + 8.0,
                        16.0,
                        20.0,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFF1B3B86),
                        borderRadius: BorderRadius.only(
                          bottomRight: Radius.circular(60.0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Back Arrow Button
                          Align(
                            alignment: Alignment.centerLeft,
                            child: InkWell(
                              onTap: () => Navigator.pop(context),
                              child: const Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Icon(
                                  Icons.arrow_back,
                                  color: Colors.white,
                                  size: 22.0,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4.0),

                          // Profile Image
                          Container(
                            width: 76.0,
                            height: 76.0,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white24, width: 2.0),
                            ),
                            child: CircleAvatar(
                              radius: 36.0,
                              backgroundColor: Colors.white24,
                              backgroundImage: avatarImageProvider,
                              child: avatarImageProvider == null
                                  ? Text(
                                      displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                                      style: const TextStyle(
                                        fontSize: 28.0,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 10.0),

                          // Profile Name
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 15.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 2.0),

                          // Profile Location
                          Text(
                            displayLocation,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white70,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12.0),

                    // Menu Items
                    _DashboardMenuItem(
                      icon: Icons.assignment_outlined,
                      iconColor: const Color(0xFF1B3B86),
                      title: 'Documents',
                      onTap: () {
                        Navigator.pop(context); // Close drawer
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DocumentsVehicleListScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 4.0),

                    _DashboardMenuItem(
                      icon: Icons.chat_bubble_outline_rounded,
                      iconColor: const Color(0xFF1B3B86),
                      title: 'Your Reviews',
                      onTap: () {
                        Navigator.pop(context); // Close drawer
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ReviewsScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 8.0),
                    const Divider(indent: 16.0, endIndent: 16.0, height: 1.0),
                    const SizedBox(height: 8.0),

                    // Logout Menu Item
                    _DashboardMenuItem(
                      icon: Icons.logout_rounded,
                      iconColor: AppColors.sosRed,
                      title: 'Logout',
                      titleColor: AppColors.sosRed,
                      onTap: () {
                        _showLogoutConfirmationDialog(context, ref);
                      },
                    ),
                    const SizedBox(height: 16.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to log out of YathraCare?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sosRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx); // Close dialog
              if (Navigator.canPop(context)) {
                Navigator.pop(context); // Close drawer
              }
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _DashboardMenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Color? titleColor;
  final VoidCallback onTap;

  const _DashboardMenuItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.titleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final effectiveIconColor = titleColor != null
        ? titleColor!
        : (isDark ? Colors.white : iconColor);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withAlpha(20) : effectiveIconColor.withAlpha(25),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Icon(icon, color: effectiveIconColor, size: 20.0),
            ),
            const SizedBox(width: 14.0),
            Text(
              title,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: titleColor ?? cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
