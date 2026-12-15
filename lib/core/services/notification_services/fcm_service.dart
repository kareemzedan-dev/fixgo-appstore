import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fixgo/config/routes/routes_manager.dart';
import 'package:fixgo/core/di/di.dart';
import 'package:fixgo/core/helper/check_subscription_exprid.dart';
import 'package:fixgo/core/services/notification_services/fcm_routes.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/firebase_options.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';

const AndroidNotificationChannel fixgoNotificationChannel =
    AndroidNotificationChannel(
      'fixgo_high',
      'إشعارات Fixgo',
      description: 'رسائل الدردشة والتقييمات والتنبيهات',
      importance: Importance.high,
    );

final FlutterLocalNotificationsPlugin fixgoLocalNotifications =
    FlutterLocalNotificationsPlugin();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

@pragma('vm:entry-point')
void onLocalNotificationTap(NotificationResponse response) {
  final payload = response.payload;
  if (payload == null || payload.isEmpty) return;

  final decoded = jsonDecode(payload);
  if (decoded is Map) {
    FcmService.openData(Map<String, dynamic>.from(decoded));
  }
}

class FcmService {
  static String languageCode = 'ar';
  static bool _started = false;
  static String? _pendingRoute;
  static int _navigationAttempts = 0;

  static Future<void> initialize() async {
    if (kIsWeb || _started) return;
    _started = true;

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await fixgoLocalNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: onLocalNotificationTap,
    );

    await fixgoLocalNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(fixgoNotificationChannel);

    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await fixgoLocalNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => openData(message.data),
    );
    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      syncToken(token: token);
    });

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      openData(initialMessage.data);
    }
  }

  static Future<void> syncToken({String? languageCode, String? token}) async {
    if (kIsWeb) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (languageCode != null && languageCode.isNotEmpty) {
      FcmService.languageCode = languageCode;
    }

    final nextToken = token ?? await FirebaseMessaging.instance.getToken();
    if (nextToken == null || nextToken.isEmpty) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fcmToken': nextToken,
      'notificationLocale': FcmService.languageCode,
    }, SetOptions(merge: true));

    debugPrint('FCM token saved');
  }

  static Future<void> clearToken() async {
    if (kIsWeb) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fcmToken': FieldValue.delete(),
      }, SetOptions(merge: true));
    }

    await FirebaseMessaging.instance.deleteToken();
  }

  static void openData(Map<String, dynamic> data) {
    // if (checksubscriptionExpired() ?? false) {
    //   return;
    // }
    final route = routeForFcmData(data);
    if (route == null) return;

    _pendingRoute = route;
    _navigationAttempts = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) => flushPendingRoute());
  }

  static void flushPendingRoute() {
    final route = _pendingRoute;
    if (route == null || _navigationAttempts > 20) return;

    _navigationAttempts += 1;
    try {
      AppRouter.router.push(route);
      _pendingRoute = null;
    } catch (error) {
      debugPrint('FCM navigation waiting: $error');
      WidgetsBinding.instance.addPostFrameCallback((_) => flushPendingRoute());
    }
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();
    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    if (defaultTargetPlatform != TargetPlatform.android) return;

    await fixgoLocalNotifications.show(
      id: message.hashCode,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          fixgoNotificationChannel.id,
          fixgoNotificationChannel.name,
          channelDescription: fixgoNotificationChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }
}
