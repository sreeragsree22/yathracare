import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/notifications/data/models/notification_model.dart';
import 'package:yathra_care/features/notifications/data/notifications_repository.dart';

export 'package:yathra_care/features/notifications/data/models/notification_model.dart';
export 'package:yathra_care/features/notifications/data/notifications_repository.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return NotificationsRepository();
});

final notificationsLoadingProvider = StateProvider<bool>((ref) => true);
final notificationsErrorProvider = StateProvider<String?>((ref) => null);

class NotificationsNotifier extends StateNotifier<List<NotificationModel>> {
  final NotificationsRepository _repository;
  final Ref? _ref;

  NotificationsNotifier(this._repository, [this._ref]) : super(const <NotificationModel>[]) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    _ref?.read(notificationsLoadingProvider.notifier).state = true;
    _ref?.read(notificationsErrorProvider.notifier).state = null;
    try {
      final list = await _repository.fetchNotifications();
      if (mounted) {
        state = list;
      }
    } catch (e) {
      debugPrint('ℹ️ [NotificationsNotifier] loadNotifications error: $e');
      if (mounted) {
        _ref?.read(notificationsErrorProvider.notifier).state = e.toString();
      }
    } finally {
      if (mounted) {
        _ref?.read(notificationsLoadingProvider.notifier).state = false;
      }
    }
  }

  Future<void> markAsRead(String id) async {
    // Optimistic UI update
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(hasUnreadDot: false) else item,
    ];
    try {
      await _repository.markNotificationAsRead(id);
    } catch (e) {
      debugPrint('ℹ️ [NotificationsNotifier] markAsRead sync error: $e');
    }
  }

  Future<void> markAllAsRead() async {
    // Optimistic UI update
    state = [
      for (final item in state) item.copyWith(hasUnreadDot: false),
    ];
    try {
      await _repository.markAllAsRead();
    } catch (e) {
      debugPrint('ℹ️ [NotificationsNotifier] markAllAsRead sync error: $e');
    }
  }
}

final notificationsListProvider =
    StateNotifierProvider<NotificationsNotifier, List<NotificationModel>>((ref) {
  final repository = ref.watch(notificationsRepositoryProvider);
  return NotificationsNotifier(repository, ref);
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsListProvider);
  return list.where((n) => n.hasUnreadDot).length;
});
