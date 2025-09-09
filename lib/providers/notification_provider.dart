import 'package:flutter/foundation.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String type;
  final bool read;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.read,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? '',
      read: json['read'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class NotificationProvider with ChangeNotifier {
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  
  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  
  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    if (!notification.read) {
      _unreadCount++;
    }
    notifyListeners();
  }
  
  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !_notifications[index].read) {
      _unreadCount--;
      notifyListeners();
    }
  }
  
  void markAllAsRead() {
    _unreadCount = 0;
    notifyListeners();
  }
  
  void loadNotifications(List<Map<String, dynamic>> notificationsData) {
    _notifications = notificationsData
        .map((json) => AppNotification.fromJson(json))
        .toList();
    _unreadCount = _notifications.where((n) => !n.read).length;
    notifyListeners();
  }
}