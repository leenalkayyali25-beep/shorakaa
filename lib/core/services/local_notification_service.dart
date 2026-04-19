import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sales_rep2/Features/charges_order/presentation/views/order_state.dart';
import 'package:sales_rep2/core/utils/navigation_service.dart';
import 'package:sales_rep2/Features/home/presentation/views/home_page.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        _handleNotificationClick(details.payload);
      },
    );
  }

  /// دالة معالجة الضغط على الإشعار
  static void _handleNotificationClick(String? payload) {
    if (payload == null) return;

    if (payload == "orders") {
      NavigationService.navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const OrdersPage()),
      );
    } 
    // [جديد] عند الضغط على إشعار التحديث، نفتح الصفحة الرئيسية مع وسيط (argument)
    else if (payload == "refresh_data") {
      NavigationService.navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomePage(autoShowRefresh: true)),
        (route) => false,
      );
    }
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      playSound: true,
    );

    const NotificationDetails details =
    NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      body,
      details,
      payload: payload,
    );
  }
}
