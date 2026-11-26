import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:convert';
import 'dart:async';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/navigation/app_navigator.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  log("Handling a background message: ${message.messageId}");
  if (message.notification != null) return;
  final title = _fallbackNotificationTitle(message.data);
  final body = _fallbackNotificationBody(message.data);
  if (title.isEmpty || body.isEmpty) return;

  try {
    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'Lead and chat notifications',
      importance: Importance.max,
    );
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    await plugin.show(
      id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription: 'Lead and chat notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/launcher_icon',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  } catch (error, stackTrace) {
    log(
      'Unable to display a data-only notification: $error',
      stackTrace: stackTrace,
    );
  }
}

String _fallbackNotificationTitle(Map<String, dynamic> data) {
  final title = data['title']?.toString();
  if (title != null && title.isNotEmpty) return title;
  return data['type'] == 'lead_message_received'
      ? 'رسالة جديدة'
      : 'فرصة تواصل جديدة';
}

String _fallbackNotificationBody(Map<String, dynamic> data) {
  final body = (data['body'] ?? data['message'])?.toString();
  if (body != null && body.isNotEmpty) return body;
  return data['type'] == 'lead_message_received'
      ? 'وصلك تحديث في محادثتك على روديك.'
      : 'لديك إشعار جديد من روديك.';
}

class FcmService with WidgetsBindingObserver {
  FcmService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description:
        'This channel is used for important notifications.', // description
    importance: Importance.max,
  );

  bool _isInitialized = false;
  bool _firebaseAvailable = false;
  Map<String, dynamic>? _pendingDeepLink;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;
  final StreamController<Map<String, dynamic>> _foregroundMessages =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get foregroundMessages =>
      _foregroundMessages.stream;

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      _firebaseAvailable = true;
      WidgetsBinding.instance.addObserver(this);
      await _configureLocalNotifications();
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      _foregroundSubscription = FirebaseMessaging.onMessage.listen(
        _handleForegroundMessage,
      );
      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
        _handleNotificationTap,
      );
      _tokenRefreshSubscription = _fcm.onTokenRefresh.listen((token) {
        if (AppPreferences().isLoggedIn) {
          unawaited(_registerToken(token));
        }
      });

      final initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        _rememberNotificationTarget(initialMessage.data);
      }
      final localLaunch = await _localNotificationsPlugin
          .getNotificationAppLaunchDetails();
      final localPayload = localLaunch?.notificationResponse?.payload;
      if (localLaunch?.didNotificationLaunchApp == true &&
          localPayload != null &&
          localPayload.isNotEmpty) {
        final decoded = jsonDecode(localPayload);
        if (decoded is Map) {
          _rememberNotificationTarget(Map<String, dynamic>.from(decoded));
        }
      }
      _isInitialized = true;
    } catch (error, stackTrace) {
      _firebaseAvailable = false;
      WidgetsBinding.instance.removeObserver(this);
      log('FCM initialization unavailable: $error', stackTrace: stackTrace);
    }
  }

  /// Called after a successful OTP or Google sign in. Push is optional, so
  /// failures here never affect the authenticated session.
  Future<void> onLoginSuccess() async {
    if (!_firebaseAvailable) return;
    try {
      if (!await isPushEnabledOnServer()) return;
      final settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      if (!_permissionGranted(settings.authorizationStatus)) return;
      await _registerCurrentToken();
    } catch (error, stackTrace) {
      log(
        'Unable to register push notifications: $error',
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> onSessionRestored() async {
    if (!_firebaseAvailable) return;
    await _registerIfPermissionGranted();
  }

  /// Replays a notification target after the app has navigated into its
  /// authenticated shell.
  void openPendingNotification() {
    final target = _pendingDeepLink;
    if (target == null || !AppPreferences().isLoggedIn) return;
    if (AppNavigator.openDeepLink(target)) _pendingDeepLink = null;
  }

  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
    await _tokenRefreshSubscription?.cancel();
    _isInitialized = false;
    _firebaseAvailable = false;
  }

  Future<void> unregisterOnLogout() async {
    if (!_firebaseAvailable) return;
    final preferences = AppPreferences();
    try {
      final token =
          await _fcm.getToken() ?? preferences.getString(_storedTokenKey);
      if (token == null || token.isEmpty) return;
      await _apiClient.delete(
        AppEndPoints.pushTokensEndPoint,
        data: {'token': token},
        options: Options(receiveTimeout: const Duration(seconds: 8)),
      );
      await preferences.remove(_storedTokenKey);
    } catch (error, stackTrace) {
      // Logout should proceed even when push cleanup is unavailable.
      log('Unable to unregister push token: $error', stackTrace: stackTrace);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed ||
        !AppPreferences().isLoggedIn ||
        !_firebaseAvailable) {
      return;
    }
    unawaited(_registerIfPermissionGranted());
  }

  Future<void> _registerIfPermissionGranted() async {
    try {
      final settings = await _fcm.getNotificationSettings();
      if (_permissionGranted(settings.authorizationStatus)) {
        await _registerCurrentToken();
      }
    } catch (error) {
      log('Unable to refresh push token after resume: $error');
    }
  }

  Future<void> _registerCurrentToken() async {
    final token = await _fcm.getToken();
    if (token != null) await _registerToken(token);
  }

  Future<void> _registerToken(String token) async {
    if (!_firebaseAvailable ||
        !AppPreferences().isLoggedIn ||
        token.length < 20 ||
        token.length > 512) {
      return;
    }

    if (!await isPushEnabledOnServer()) return;

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      await _apiClient.post(
        AppEndPoints.pushTokensEndPoint,
        data: {
          'token': token,
          'platform': _platformName,
          'app_version': packageInfo.version,
        },
        options: Options(receiveTimeout: const Duration(seconds: 8)),
      );
      await AppPreferences().setString(_storedTokenKey, token);
    } catch (error, stackTrace) {
      log('Push token registration failed: $error', stackTrace: stackTrace);
    }
  }

  Future<bool> isPushEnabledOnServer() async {
    try {
      final response = await _apiClient.get(
        AppEndPoints.pushStatusEndPoint,
        options: Options(receiveTimeout: const Duration(seconds: 6)),
      );
      final body = response.data;
      if (body is Map) {
        final data = body['data'];
        if (data is Map && data['fcm_enabled'] == false) return false;
      }
    } catch (error) {
      log('Push status check unavailable: $error');
    }
    return true;
  }

  void _handleForegroundMessage(RemoteMessage message) {
    log('Received foreground FCM message: ${message.data}');
    _foregroundMessages.add(Map<String, dynamic>.from(message.data));
    final hasNotification = message.notification != null;
    if (hasNotification || message.data.isNotEmpty) {
      _showLocalNotification(message);
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    _rememberNotificationTarget(message.data);
    openPendingNotification();
  }

  void _rememberNotificationTarget(Map<String, dynamic> data) {
    final rawLink = data['deep_link'];
    if (rawLink is Map) {
      _pendingDeepLink = Map<String, dynamic>.from(rawLink);
      return;
    }
    if (rawLink is String && rawLink.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawLink);
        if (decoded is Map) {
          _pendingDeepLink = Map<String, dynamic>.from(decoded);
          return;
        }
      } catch (error) {
        log('Invalid FCM deep_link JSON: $error');
      }
    }

    final reference = data['lead_reference']?.toString();
    if (reference == null || reference.isEmpty) return;
    _pendingDeepLink = {
      'type': 'screen',
      'screen': data['channel'] == 'chat' ? 'chat' : 'portal_lead',
      'params': {'reference': reference},
    };
  }

  bool _permissionGranted(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;

  String get _platformName {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => 'unknown',
    };
  }

  static const String _storedTokenKey = 'fcm_device_token';

  Future<void> _configureLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: DarwinInitializationSettings(),
        );

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final decoded = jsonDecode(payload);
          if (decoded is Map) {
            _rememberNotificationTarget(Map<String, dynamic>.from(decoded));
            openPendingNotification();
          }
        } catch (error) {
          log('Invalid local notification payload: $error');
        }
      },
    );

    if (defaultTargetPlatform == TargetPlatform.android) {
      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);
    }
  }

  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    final android = message.notification?.android;
    final title =
        notification?.title ?? _fallbackNotificationTitle(message.data);
    final body = notification?.body ?? _fallbackNotificationBody(message.data);
    if (message.data.isEmpty &&
        (notification?.title == null || notification?.body == null)) {
      return;
    }
    unawaited(
      _localNotificationsPlugin.show(
        id:
            notification?.hashCode ??
            message.messageId?.hashCode ??
            DateTime.now().millisecondsSinceEpoch,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            icon: android?.smallIcon ?? '@mipmap/launcher_icon',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: jsonEncode(message.data),
      ),
    );
  }

  Future<String?> getToken() async {
    try {
      return await _fcm.getToken();
    } catch (e) {
      log('Error getting FCM token: $e');
      return null;
    }
  }

  Stream<String> get onTokenRefresh => _fcm.onTokenRefresh;
}
