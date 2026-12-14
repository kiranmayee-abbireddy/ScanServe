import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    const androidSettings =
        AndroidInitializationSettings('@drawable/ic_notification');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();

    _initialized = true;
  }

  static Future<void> showOrderAlert({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!_initialized) await init();

    const androidDetails = AndroidNotificationDetails(
      'scanserve_orders_v3',
      'Order & Kitchen Alerts',
      channelDescription:
          'Notifications for new orders, unaccepted orders, and prep SLAs',
      importance: Importance.max,
      priority: Priority.high,
      visibility: NotificationVisibility.public,
      largeIcon: DrawableResourceAndroidBitmap('@drawable/ic_notification'),
      color: Color(0xFF6B1220),
      colorized: true,
      ledColor: Color(0xFFC49A3C),
      ledOnMs: 1000,
      ledOffMs: 500,
      sound: RawResourceAndroidNotificationSound('scanserve_chime'),
      enableVibration: true,
      playSound: true,
    );

    await _plugin.show(
      id,
      title,
      body,
      const NotificationDetails(android: androidDetails),
    );
  }
}
