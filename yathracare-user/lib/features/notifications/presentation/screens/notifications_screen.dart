import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/widgets/page_header_with_subtitle.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/notifications/data/models/notification_model.dart';
import 'package:yathra_care/features/notifications/providers/notifications_providers.dart';
import 'package:yathra_care/features/services/presentation/services_navigation_helper.dart';
import 'package:yathra_care/features/workshops/presentation/screens/find_workshop_screen.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  void _handleNotificationAction(BuildContext context, NotificationModel item) {
    if (item.actionUrl != null && item.actionUrl!.isNotEmpty) {
      final url = item.actionUrl!;
      if (url.startsWith('http://') || url.startsWith('https://')) {
        final uri = Uri.tryParse(url);
        if (uri != null) {
          launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        return;
      } else {
        // Internal category action (e.g. "workshop", "fuel")
        ServicesNavigationHelper.navigateToCategory(
          context,
          id: url,
          title: item.title,
        );
        return;
      }
    }

    if (item.iconType == 'warning' || item.iconType == 'workshop') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const FindWorkshopScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final notifications = ref.watch(notificationsListProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final isLoading = ref.watch(notificationsLoadingProvider);
    final errorMessage = ref.watch(notificationsErrorProvider);

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          const SizedBox(height: 12.0),
          PageHeaderWithSubtitle(
            title: unreadCount > 0 ? 'Notifications ($unreadCount)' : 'Notification',
            subtitle: 'Stay updated with your recent activity.',
            centerTitle: true,
            onBackPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                ref.read(currentTabProvider.notifier).state = 0;
              }
            },
            trailing: unreadCount > 0
                ? TextButton(
                    onPressed: () {
                      ref.read(notificationsListProvider.notifier).markAllAsRead();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('All notifications marked as read')),
                      );
                    },
                    child: Text(
                      'Mark all as read',
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 12.0),
          Expanded(
            child: isLoading && notifications.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null && notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 48.0,
                              color: cs.error,
                            ),
                            const SizedBox(height: 12.0),
                            Text(
                              'Failed to load notifications',
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            ElevatedButton(
                              onPressed: () => ref
                                  .read(notificationsListProvider.notifier)
                                  .loadNotifications(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : notifications.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.notifications_off_outlined,
                                  size: 48.0,
                                  color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 12.0),
                                Text(
                                  'No notifications yet',
                                  style: TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  "We'll notify you when service updates arrive.",
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                    onRefresh: () =>
                        ref.read(notificationsListProvider.notifier).loadNotifications(),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: notifications.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14.0),
                      itemBuilder: (context, index) {
                        final item = notifications[index];
                        return _buildNotificationCard(
                          context,
                          model: item,
                          onCardTap: () {
                            if (item.hasUnreadDot) {
                              ref
                                  .read(notificationsListProvider.notifier)
                                  .markAsRead(item.id);
                            }
                            _handleNotificationAction(context, item);
                          },
                          onActionTap: () {
                            if (item.hasUnreadDot) {
                              ref
                                  .read(notificationsListProvider.notifier)
                                  .markAsRead(item.id);
                            }
                            _handleNotificationAction(context, item);
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context, {
    required NotificationModel model,
    required VoidCallback onCardTap,
    required VoidCallback? onActionTap,
  }) {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (model.iconType) {
      case 'fuel':
        iconData = Icons.local_gas_station_rounded;
        iconColor = AppColors.starGold;
        bgColor = AppColors.starGold.withAlpha(25);
        break;
      case 'workshop':
        iconData = Icons.build_rounded;
        iconColor = AppColors.primary;
        bgColor = AppColors.primary.withAlpha(25);
        break;
      case 'warning':
      default:
        iconData = Icons.warning_rounded;
        iconColor = AppColors.sosRed;
        bgColor = AppColors.sosRed.withAlpha(25);
        break;
    }

    final isUnread = model.hasUnreadDot;

    return InkWell(
      onTap: onCardTap,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: isUnread
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.05)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: isUnread
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
                : Theme.of(context).colorScheme.outline,
            width: isUnread ? 1.2 : 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 6.0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Icon(
                iconData,
                color: iconColor,
                size: 26.0,
              ),
            ),
            const SizedBox(width: 14.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          model.title,
                          style: TextStyle(
                            fontSize: 14.0,
                            fontWeight: isUnread ? FontWeight.w800 : FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        model.time,
                        style: TextStyle(
                          fontSize: 11.0,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          model.description,
                          style: TextStyle(
                            fontSize: 12.0,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.3,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8.0,
                          height: 8.0,
                          margin: const EdgeInsets.only(left: 8.0),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  if (model.actionText.isNotEmpty) ...[
                    const SizedBox(height: 8.0),
                    InkWell(
                      onTap: onActionTap,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            model.actionText,
                            style: const TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 4.0),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 14.0,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
