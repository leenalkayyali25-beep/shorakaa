import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'navigation_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  // تهيئة الإشعارات
  static Future<void> init() async {
    // طلب الصلاحيات
    await FirebaseMessaging.instance.requestPermission();

    // إعداد Android
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        _handleNavigation(response.payload);
      },
    );

    // Foreground
    FirebaseMessaging.onMessage.listen((message) {
      _showNotification(message);
    });

    // Background (app opened)
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleNavigation(message.data['route']);
    });

    // Terminated
    final message =
    await FirebaseMessaging.instance.getInitialMessage();
    if (message != null) {
      _handleNavigation(message.data['route']);
    }
  }

  // عرض الإشعار
  static Future<void> _showNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'default_channel',
      'Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details =
    NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      details,
      payload: message.data['route'],
    );
  }

  // التنقل
  static void _handleNavigation(String? route) {
    if (route == null) return;

    NavigationService.navigatorKey.currentState
        ?.pushNamed(route);
  }
}
