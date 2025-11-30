import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miapp/models/notification_message.dart';
import 'package:miapp/services/api_service.dart';
import 'package:miapp/services/notification_service.dart';

class NotificationsNotifier extends StateNotifier<List<NotificationMessage>> {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  NotificationsNotifier() : super([]) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    if (_isLoading) return;
    
    _isLoading = true;
    try {
      final notifications = await _apiService.getNotifications();
      state = notifications;
    } catch (e) {
      // Si falla, mantener lista vacía
      state = [];
    } finally {
      _isLoading = false;
    }
  }

  Future<void> showNewNotifications() async {
    final unread = state.where((n) => !n.isRead).toList();
    for (final notification in unread) {
      await NotificationService.showNotification(notification);
    }
  }

  void markAsRead(String notificationId) {
    state = state.map((n) {
      if (n.id == notificationId) {
        return NotificationMessage(
          id: n.id,
          title: n.title,
          message: n.message,
          type: n.type,
          timestamp: n.timestamp,
          isRead: true,
          actionUrl: n.actionUrl,
        );
      }
      return n;
    }).toList();
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<NotificationMessage>>((ref) {
  return NotificationsNotifier();
});

