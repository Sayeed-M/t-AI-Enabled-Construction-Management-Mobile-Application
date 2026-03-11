import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/notifications/domain/notification_model.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  static const String _boxName = 'notificationsBox';
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationService() {
    _initNotifications();
  }

  void _initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    await _notificationsPlugin.initialize(initializationSettings);
  }

  Future<Box<NotificationModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<NotificationModel>(_boxName);
    } else {
      return await Hive.openBox<NotificationModel>(_boxName);
    }
  }

  Future<void> sendNotification(NotificationModel notification) async {
    final box = await _box;
    await box.add(notification);

    // Show Local Notification
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'your_channel_id',
      'General Notifications',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await _notificationsPlugin.show(
      DateTime.now().millisecond, // ID
      notification.title,
      notification.body,
      platformChannelSpecifics,
      payload: notification.id,
    );
  }

  Future<List<NotificationModel>> getNotificationsForRole(String role) async {
    final box = await _box;
    return box.values
        .where((n) => n.targetRole == role || n.targetRole == 'All')
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> markAsRead(String notificationId) async {
    final box = await _box;
    final Map<dynamic, NotificationModel> map = box.toMap();
    dynamic keyHelper;
    map.forEach((key, value) {
      if (value.id == notificationId) {
        keyHelper = key;
      }
    });

    if (keyHelper != null) {
      final notification = box.get(keyHelper)!;
      await box.put(keyHelper, notification.copyWith(isRead: true));
    }
  }
}
