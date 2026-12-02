import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

enum NotificationType {
  serviceUpdate,
  serviceApproval,
  bookingRequest,
  reviewUpdate,
  systemAlert,
}

class ServiceNotificationItem {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final NotificationType type;
  final bool isRead;
  final String? serviceName;

  const ServiceNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.type,
    this.isRead = false,
    this.serviceName,
  });

  ServiceNotificationItem copyWith({bool? isRead}) {
    return ServiceNotificationItem(
      id: id,
      title: title,
      message: message,
      timeAgo: timeAgo,
      type: type,
      isRead: isRead ?? this.isRead,
      serviceName: serviceName,
    );
  }
}

class ProviderNotificationsScreen extends StatefulWidget {
  const ProviderNotificationsScreen({super.key});

  @override
  State<ProviderNotificationsScreen> createState() =>
      _ProviderNotificationsScreenState();
}

class _ProviderNotificationsScreenState
    extends State<ProviderNotificationsScreen> {
  String _selectedFilter = 'all';

  late List<ServiceNotificationItem> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = [
      const ServiceNotificationItem(
        id: 'n1',
        title: 'Service Approved & Live',
        message:
            'Your service "TyreHub Auto Care" (Workshop) has been verified and approved by Yatra Care Admin. Customers can now book this service.',
        timeAgo: '10m ago',
        type: NotificationType.serviceApproval,
        isRead: false,
        serviceName: 'TyreHub Auto Care',
      ),
      const ServiceNotificationItem(
        id: 'n2',
        title: 'New Service Request',
        message:
            'A customer requested Brake Inspection & Oil Change near Kovalam Bypass (2.4 km away).',
        timeAgo: '45m ago',
        type: NotificationType.bookingRequest,
        isRead: false,
        serviceName: 'TyreHub Auto Care',
      ),
      const ServiceNotificationItem(
        id: 'n3',
        title: 'New 5-Star Customer Review',
        message:
            'Rahul Nair gave a 5.0 rating for Tyre Replacement: "Prompt response and great service!"',
        timeAgo: '2h ago',
        type: NotificationType.reviewUpdate,
        isRead: false,
        serviceName: 'Workshop',
      ),
      const ServiceNotificationItem(
        id: 'n4',
        title: 'Documents Verified',
        message:
            'Your Workshop Association Proof and Driving License were successfully approved.',
        timeAgo: '5h ago',
        type: NotificationType.serviceUpdate,
        isRead: true,
        serviceName: 'Compliance',
      ),
      const ServiceNotificationItem(
        id: 'n5',
        title: 'Service Rewards Milestone',
        message:
            'You have maintained an average rating of 4.5. Reach 4.8 to unlock the ₹2,000 monthly reward!',
        timeAgo: '1d ago',
        type: NotificationType.systemAlert,
        isRead: true,
        serviceName: 'Service Rewards',
      ),
      const ServiceNotificationItem(
        id: 'n6',
        title: 'Service Listed Under Review',
        message:
            'Your additional service "Battery Assistance" was submitted and is under admin review.',
        timeAgo: '2d ago',
        type: NotificationType.serviceUpdate,
        isRead: true,
        serviceName: 'Battery Service',
      ),
    ];
  }

  void _markAllAsRead() {
    setState(() {
      _notifications =
          _notifications.map((n) => n.copyWith(isRead: true)).toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _markSingleAsRead(String id) {
    setState(() {
      _notifications = _notifications.map((n) {
        if (n.id == id) return n.copyWith(isRead: true);
        return n;
      }).toList();
    });
  }

  List<ServiceNotificationItem> get _filteredNotifications {
    switch (_selectedFilter) {
      case 'services':
        return _notifications
            .where((n) =>
                n.type == NotificationType.serviceUpdate ||
                n.type == NotificationType.serviceApproval)
            .toList();
      case 'requests':
        return _notifications
            .where((n) => n.type == NotificationType.bookingRequest)
            .toList();
      case 'reviews':
        return _notifications
            .where((n) => n.type == NotificationType.reviewUpdate)
            .toList();
      default:
        return _notifications;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.serviceApproval:
        return Icons.verified_rounded;
      case NotificationType.serviceUpdate:
        return Icons.build_circle_outlined;
      case NotificationType.bookingRequest:
        return Icons.directions_car_rounded;
      case NotificationType.reviewUpdate:
        return Icons.star_rounded;
      case NotificationType.systemAlert:
        return Icons.emoji_events_rounded;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.serviceApproval:
        return const Color(0xFF10B981);
      case NotificationType.serviceUpdate:
        return AppColors.primary;
      case NotificationType.bookingRequest:
        return const Color(0xFFF59E0B);
      case NotificationType.reviewUpdate:
        return const Color(0xFF6366F1);
      case NotificationType.systemAlert:
        return const Color(0xFF0EA5E9);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredNotifications;
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          children: [
            Text(
              'Service Notifications',
              style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 16.0,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (unreadCount > 0)
              Text(
                '$unreadCount unread updates',
                style: AppTextStyles.caption(color: AppColors.primary).copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        centerTitle: true,
        actions: [
          if (unreadCount > 0)
            IconButton(
              icon: const Icon(Icons.done_all_rounded,
                  color: AppColors.primary, size: 22),
              tooltip: 'Mark all as read',
              onPressed: _markAllAsRead,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Chips
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              color: AppColors.surface,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                        label: 'All (${_notifications.length})', key: 'all'),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label:
                          'Services (${_notifications.where((n) => n.type == NotificationType.serviceUpdate || n.type == NotificationType.serviceApproval).length})',
                      key: 'services',
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label:
                          'Requests (${_notifications.where((n) => n.type == NotificationType.bookingRequest).length})',
                      key: 'requests',
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label:
                          'Reviews (${_notifications.where((n) => n.type == NotificationType.reviewUpdate).length})',
                      key: 'reviews',
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),

            // Notifications List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off_outlined,
                              size: 48,
                              color: AppColors.textHint.withAlpha(120)),
                          const SizedBox(height: 12),
                          Text(
                            'No notifications found',
                            style: AppTextStyles.bodyMedium(
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 12.0),
                      physics: const BouncingScrollPhysics(),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final color = _getNotificationColor(item.type);
                        final icon = _getNotificationIcon(item.type);

                        return InkWell(
                          onTap: () {
                            _markSingleAsRead(item.id);
                            if (item.type == NotificationType.serviceApproval ||
                                item.type == NotificationType.serviceUpdate) {
                              Navigator.of(context)
                                  .pushNamed(AppRouter.providerProfile);
                            }
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(14.0),
                            decoration: BoxDecoration(
                              color: item.isRead
                                  ? AppColors.surface
                                  : const Color(0xFFF1F6FE),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: item.isRead
                                    ? AppColors.border
                                    : AppColors.primary.withAlpha(60),
                                width: item.isRead ? 1.0 : 1.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x06000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Icon badge
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: color.withAlpha(25),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(icon, color: color, size: 20),
                                ),
                                const SizedBox(width: 12),

                                // Title, message, and time
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.title,
                                              style: AppTextStyles.bodyMedium(
                                                      color:
                                                          AppColors.textPrimary)
                                                  .copyWith(
                                                fontWeight: item.isRead
                                                    ? FontWeight.w600
                                                    : FontWeight.w700,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            item.timeAgo,
                                            style: AppTextStyles.caption(
                                                    color: AppColors.textHint)
                                                .copyWith(
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (item.serviceName != null) ...[
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryLight,
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            item.serviceName!,
                                            style: AppTextStyles.caption(
                                                    color: AppColors.primary)
                                                .copyWith(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 6),
                                      Text(
                                        item.message,
                                        style: AppTextStyles.bodySmall(
                                                color: AppColors.textSecondary)
                                            .copyWith(
                                          fontSize: 11.5,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                if (!item.isRead) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsets.only(top: 4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({required String label, required String key}) {
    final isSelected = _selectedFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color:
              isSelected ? AppColors.primary : AppColors.filterChipInactiveBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption(
            color: isSelected ? Colors.white : AppColors.filterChipInactiveText,
          ).copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
