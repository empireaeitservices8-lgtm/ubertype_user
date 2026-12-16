import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/helpers/sp_helper.dart';
import 'package:zipo_user/utils/sp_keys.dart' as sp_keys;

/// Top-level handler for background/terminated FCM messages.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await FcmService.ensureFirebaseInitialized();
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

  static const FirebaseOptions _androidFallbackOptions = FirebaseOptions(
    apiKey: 'AIzaSyAVstzAZxwX13XWmL-mJ3cstbuPiFh57WU',
    appId: '1:27311549608:android:b0ba197183f5a650d0a69d',
    messagingSenderId: '27311549608',
    projectId: 'xliv-go',
    storageBucket: 'xliv-go.firebasestorage.app',
  );

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _listenersRegistered = false;
  bool _localNotifInitialized = false;
  String? _cachedToken;
  StreamSubscription<String>? _tokenRefreshSub;
  final StreamController<RemoteMessage> _messageController =
      StreamController<RemoteMessage>.broadcast();

  /// Broadcast stream of incoming foreground or tapped FCM messages.
  Stream<RemoteMessage> get onMessageStream => _messageController.stream;

  static ({String status, String event, String title, String body})
      _notificationMeta(RemoteMessage message) {
    return (
      status: (message.data['status'] ?? message.data['ride_status'] ?? '')
          .toString()
          .toLowerCase(),
      event: (message.data['event'] ?? message.data['type'] ?? '')
          .toString()
          .toLowerCase(),
      title: (message.notification?.title ?? message.data['title'] ?? '')
          .toString()
          .toLowerCase(),
      body: (message.notification?.body ?? message.data['body'] ?? '')
          .toString()
          .toLowerCase(),
    );
  }

  /// Extracts an optional ride ID from a push notification payload.
  static int? extractRideId(RemoteMessage message) {
    return int.tryParse(
      (message.data['ride_id'] ?? message.data['ride'] ?? '').toString(),
    );
  }

  /// Returns true when the push notification indicates the driver arrived.
  static bool isDriverArrivedNotification(RemoteMessage message) {
    final m = _notificationMeta(message);
    return m.status == 'arrived' ||
        m.status == 'driver_arrived' ||
        m.status == 'at_pickup' ||
        m.event.contains('arrived') ||
        m.title.contains('arrived') ||
        m.body.contains('arrived');
  }

  /// Returns true when the push notification indicates the trip has started.
  static bool isTripStartedNotification(RemoteMessage message) {
    final m = _notificationMeta(message);
    return m.status == 'in_progress' ||
        m.status == 'started' ||
        m.status == 'trip_started' ||
        m.status == 'ride_started' ||
        m.status == 'ongoing' ||
        m.event.contains('started') ||
        m.event.contains('in_progress') ||
        m.title.contains('started') ||
        m.title.contains('in progress') ||
        m.body.contains('started') ||
        m.body.contains('in progress');
  }

  /// Returns true when the push notification indicates the trip is completed.
  static bool isTripCompletedNotification(RemoteMessage message) {
    final m = _notificationMeta(message);
    return m.status == 'completed' ||
        m.status == 'finished' ||
        m.status == 'trip_completed' ||
        m.status == 'ride_completed' ||
        m.event.contains('completed') ||
        m.event.contains('finished') ||
        m.title.contains('completed') ||
        m.title.contains('trip complete') ||
        m.title.contains('ride complete') ||
        m.body.contains('completed') ||
        m.body.contains('trip complete') ||
        m.body.contains('ride complete');
  }

  /// Ensures Firebase Core is initialized, falling back to Android options
  /// from google-services.json if native XML resources are unavailable.
  static Future<bool> ensureFirebaseInitialized() async {
    if (Firebase.apps.isNotEmpty) return true;
    try {
      await Firebase.initializeApp();
      return Firebase.apps.isNotEmpty;
    } catch (e) {
      debugPrint('[FCM] Default Firebase.initializeApp() failed: $e');
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await Firebase.initializeApp(options: _androidFallbackOptions);
        return Firebase.apps.isNotEmpty;
      } catch (e) {
        debugPrint('[FCM] Fallback Firebase.initializeApp() failed: $e');
      }
    }
    return Firebase.apps.isNotEmpty;
  }

  /// Initializes Firebase, notification channels, listeners, and warms up the
  /// FCM token. Does not prompt runtime UI dialogs before runApp().
  Future<void> initialize() async {
    final ready = await ensureFirebaseInitialized();
    if (!ready) return;

    if (!_listenersRegistered) {
      _listenersRegistered = true;
      try {
        FirebaseMessaging.onBackgroundMessage(
          firebaseMessagingBackgroundHandler,
        );
      } catch (e) {
        debugPrint('[FCM] onBackgroundMessage registration failed: $e');
      }
      await _initLocalNotifications();
      _listenMessages();
      _tokenRefreshSub ??=
          FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
        _cachedToken = token;
        await SpHelper.saveString(sp_keys.keyFcmToken, token);
        debugPrint('[FCM] Token refreshed => $token');
      });
    }

    _cachedToken ??= await SpHelper.getString(sp_keys.keyFcmToken);
    unawaited(refreshToken());
  }

  Future<void> _initLocalNotifications() async {
    if (_localNotifInitialized) return;
    _localNotifInitialized = true;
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

  /// Requests notification permissions once the app UI/Activity is ready.
  Future<void> requestPermission() async {
    if (!await ensureFirebaseInitialized()) return;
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
      _handleIncomingMessage(message);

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
      _handleIncomingMessage(message);
    });

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleIncomingMessage(message);
      }
    });
  }

  void _handleIncomingMessage(RemoteMessage message) {
    debugPrint(
      '[FCM] Message received: ${message.notification?.title} | ${message.data}',
    );
    if (isDriverArrivedNotification(message)) {
      BookingSession.instance.driverArrived = true;
    }
    if (isTripStartedNotification(message)) {
      BookingSession.instance.tripStarted = true;
    }
    if (isTripCompletedNotification(message)) {
      BookingSession.instance.tripCompleted = true;
    }
    _messageController.add(message);
  }

  /// Fetches the current FCM token (retrying once on transient errors), falling
  /// back to cached storage or empty string if unavailable. Never throws.
  Future<String> getToken() async {
    await initialize();

    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken!;
    }

    final refreshed = await refreshToken(retryOnEmpty: true);
    if (refreshed.isNotEmpty) return refreshed;

    final stored = await SpHelper.getString(sp_keys.keyFcmToken);
    if (stored != null && stored.isNotEmpty) {
      _cachedToken = stored;
      return stored;
    }

    debugPrint('[FCM] Returning empty fcm_token (unavailable on device)');
    return '';
  }

  Future<String> refreshToken({bool retryOnEmpty = false}) async {
    if (!await ensureFirebaseInitialized()) return '';

    for (int attempt = 0; attempt < (retryOnEmpty ? 2 : 1); attempt++) {
      try {
        final token = await FirebaseMessaging.instance
            .getToken()
            .timeout(const Duration(seconds: 6));
        if (token != null && token.isNotEmpty) {
          _cachedToken = token;
          await SpHelper.saveString(sp_keys.keyFcmToken, token);
          debugPrint('[FCM] Token => $token');
          return token;
        }
      } catch (e) {
        debugPrint('[FCM] getToken attempt ${attempt + 1} failed: $e');
      }

      if (retryOnEmpty && attempt == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
    return '';
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }
}
