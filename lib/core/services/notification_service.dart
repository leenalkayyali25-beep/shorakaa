import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import 'local_notification_service.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final Dio _dio = Dio();

  static Future<void> init() async {
    try {
      // 1. طلب الصلاحيات بشكل احترافي
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (kDebugMode) {
        print(' Notification permission: ${settings.authorizationStatus}');
      }

      // 2. جلب الـ Token
      String? token = await _firebaseMessaging.getToken();
      if (kDebugMode) print(' FCM Token: $token');

      if (token != null) {
        await sendTokenToBackend(token);
      }

      // 3. التعامل مع الإشعارات والتطبيق في المقدمة (Foreground)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (kDebugMode) print(' Foreground Message: ${message.notification?.title}');
        
        if (message.notification != null) {
          // [تعديل] العنوان والرسالة كما طلبت
          LocalNotificationService.showNotification(
            title: 'شركاء', 
            body: 'تم إضافة منتجات جديدة يرجى تحديث البيانات',
            // نستخدم 'refresh_data' كـ payload لضمان فتح دايولوج التحديث عند الضغط
            payload: message.data['type'] ?? "refresh_data",
          );
        }
      });

      // 4. التعامل مع الإشعارات عند الضغط عليها والتطبيق في الخلفية (Background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        if (kDebugMode) print(' Notification clicked while in background!');
      });

      // 5. التعامل مع الإشعار الذي تسبب في فتح التطبيق وهو مغلق (Terminated)
      RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        if (kDebugMode) print(' App opened from terminated state by notification');
      }

      // تحديث التوكن تلقائياً في حال تغيره
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        sendTokenToBackend(newToken);
      });

    } catch (e) {
      if (kDebugMode) print(' [NotificationService] Init Error: $e');
    }
  }

  // إرسال التوكن للباكيند لربطه بالمندوب
  static Future<void> sendTokenToBackend(String token) async {
    try {
      final rawId = CacheHelper.getData('seller_id');
      if (rawId == null) return;

      final int? sellerId = int.tryParse(rawId.toString());
      if (sellerId == null || sellerId == 0) return;

      await _dio.post(
        'https://makeup2.shorakaa-sy.com/public/api/register-id',
        options: Options(
          headers: {'Content-Type': 'application/json'},
          sendTimeout: const Duration(seconds: 5),
        ),
        data: {
          'RegisterID': token,
          'Seller_id': sellerId,
        },
      );
      if (kDebugMode) print(' [NotificationService] Token Registered Successfully');
    } catch (e) {
      if (kDebugMode) print(' [NotificationService] Registration failed: $e');
    }
  }
}
