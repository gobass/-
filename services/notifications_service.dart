import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationsService {
  static final _fcm = FirebaseMessaging.instance;
  static final _local = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    await _fcm.requestPermission();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    await _local.initialize(settings);
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _local.show(
        0,
        message.notification?.title,
        message.notification?.body,
        const NotificationDetails(
          android: AndroidNotificationDetails('main', 'Main'),
          iOS: DarwinNotificationDetails(),
        ),
      );
    });
  }

  static Future<void> showLocalNotification(String title, String body) async {
    await _local.show(
      0,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails('main', 'Main'),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
} 