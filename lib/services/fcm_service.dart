import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:zipo_user/helpers/sp_helper.dart';
import 'package:zipo_user/utils/sp_keys.dart' as sp_keys;

/// Top-level handler for background/terminated FCM messages.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('[FCM] Background init error: $e');
  }
  debugPrint(
    '[FCM] Background message: ${message.messageId} | ${message.notification?.title}',
  );
}

/// Manages Firebase initialization, FCM token retrieval/refresh, and foreground
/// push notification presentation.
class FcmService {
  FcmService._();

  static final FcmService instance = FcmService._();

  static const String channelId = 'xliv_go_high_importance_channel';
  static const String channelName = 'XLIV GO Notifications';
  static const String channelDescription =
      'Ride updates, driver alerts, and account notifications';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _firebaseAvailable = false;
  String? _cachedToken;
  StreamSubscription<String>? _tokenRefreshSub;

  /// Initializes Firebase, notification channels, permissions, and message
  /// listeners. Fails safely without throwing if Firebase config is absent.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _firebaseAvailable = true;
    } catch (e) {
      debugPrint('[FCM] Firebase.initializeApp failed: $e');
      return;
    }

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      debugPrint('[FCM] onBackgroundMessage registration failed: $e');
    }

    await _initLocalNotifications();
    await _requestPermission();
    _listenMessages();

    // Load cached token immediately, then refresh from Firebase.
    _cachedToken = await SpHelper.getString(sp_keys.keyFcmToken);
    await refreshToken();

    _tokenRefreshSub ??=
        FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      _cachedToken = token;
      await SpHelper.saveString(sp_keys.keyFcmToken, token);
      debugPrint('[FCM] Token refreshed => $token');
    });
  }

  Future<void> _initLocalNotifications() async {
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(initSettings);

      const androidChannel = AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.high,
      );

      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(androidChannel);
    } catch (e) {
      debugPrint('[FCM] Local notification init failed: $e');
    }
  }

  Future<void> _requestPermission() async {
    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('[FCM] Permission request failed: $e');
    }
  }

  void _listenMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final title =
          message.notification?.title ?? message.data['title']?.toString();
      final body =
          message.notification?.body ?? message.data['body']?.toString();

      if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
        return;
      }

      _localNotifications.show(
        message.hashCode,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('[FCM] Notification opened app: ${message.data}');
    });
  }

  /// Fetches the current FCM token, falling back to cached storage or empty
  /// string if unavailable. Never throws.
  Future<String> getToken() async {
    if (!_initialized) {
      await initialize();
    }
    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken!;
    }
    final refreshed = await refreshToken();
    if (refreshed.isNotEmpty) return refreshed;

    final stored = await SpHelper.getString(sp_keys.keyFcmToken);
    if (stored != null && stored.isNotEmpty) {
      _cachedToken = stored;
      return stored;
    }
    return '';
  }

  Future<String> refreshToken() async {
    if (!_firebaseAvailable) return '';
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        _cachedToken = token;
        await SpHelper.saveString(sp_keys.keyFcmToken, token);
        debugPrint('[FCM] Token => $token');
        return token;
      }
    } catch (e) {
      debugPrint('[FCM] getToken failed: $e');
    }
    return '';
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }
}
