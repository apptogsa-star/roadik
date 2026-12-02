import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/chat/presentation/chat_badge_coordinator.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  log("Handling a background message: ${message.messageId}");
  if (message.notification != null) return;
  final title = _fallbackNotificationTitle(message.data);
  final body = _fallbackNotificationBody(message.data);
  if (title.isEmpty || body.isEmpty) return;

  try {
    const channel = AndroidNotificationChannel(
      'high_importance_channel_v5',
      'High Importance Notifications',
      description: 'Lead and chat notifications',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
    );
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_notification'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    final rawId =
        message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch;
    final notificationId = rawId & 0x7fffffff;
    await plugin.show(
      id: notificationId,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel_v5',
          'High Importance Notifications',
          channelDescription: 'Lead and chat notifications',
          importance: Importance.max,
          priority: Priority.max,
          icon: 'ic_stat_notification',
          playSound: true,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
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
  static const String _storedTokenKey = 'fcm_device_token';

  FcmService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel_v5', // id
    'High Importance Notifications', // title
    description: 'This channel is used for important notifications.',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
    enableLights: true,
  );

  bool _isInitialized = false;
  bool _firebaseAvailable = false;
  Future<void>? _initFuture;
  Future<void>? _registerInFlight;
  String? _lastRegisteredFcmToken;
  String? _lastRegisteredAuthToken;
  Map<String, dynamic>? _pendingDeepLink;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;
  final StreamController<Map<String, dynamic>> _foregroundMessages =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get foregroundMessages =>
      _foregroundMessages.stream;

  /// Currently open conversation reference or room id to suppress in-app notifications
  String? activeLeadReference;
  int? activeChatRoomId;

  bool isNotificationForActiveConversation(Map<String, dynamic> data) {
    if (activeLeadReference != null && activeLeadReference!.isNotEmpty) {
      final ref = data['lead_reference']?.toString();
      if (ref != null && ref == activeLeadReference) return true;
    }
    if (activeChatRoomId != null && activeChatRoomId! > 0) {
      final roomId = int.tryParse(
        data['chat_room_id']?.toString() ?? data['room_id']?.toString() ?? '',
      );
      if (roomId != null && roomId == activeChatRoomId) return true;
    }
    return false;
  }

  Future<void> initialize() {
    if (_isInitialized) return Future<void>.value();
    final inFlight = _initFuture;
    if (inFlight != null) return inFlight;

    final future = _initializeInternal();
    _initFuture = future;
    return future.whenComplete(() {
      if (identical(_initFuture, future)) {
        _initFuture = null;
      }
    });
  }

  Future<void> _initializeInternal() async {
    try {
      _firebaseAvailable = true;
      WidgetsBinding.instance.addObserver(this);

      await _configureLocalNotifications();

      // Suppress native heads-up banner in foreground so flutter_local_notifications controls display cleanly
      await _fcm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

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
        log('FCM Token Refreshed: $token', name: 'FCM');
        debugPrint('\n======================================================================');
        debugPrint('🔥 [FCM DEVICE TOKEN REFRESHED]');
        debugPrint(token);
        debugPrint('======================================================================\n');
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

      // Fetch/print token and register without stalling initialization or listeners.
      unawaited(printDeviceToken());
      if (AppPreferences().isLoggedIn) {
        unawaited(_registerIfPermissionGranted());
        unawaited(NotificationBadgeCoordinator.instance.refresh());
        unawaited(ChatBadgeCoordinator.instance.refresh());
      }
    } catch (error, stackTrace) {
      _firebaseAvailable = false;
      WidgetsBinding.instance.removeObserver(this);
      log('FCM initialization unavailable: $error', stackTrace: stackTrace);
    }
  }

  /// Called after a successful OTP or Google sign in. Push is optional, so
  /// failures here never affect the authenticated session.
  Future<void> onLoginSuccess() async {
    _lastRegisteredFcmToken = null;
    _lastRegisteredAuthToken = null;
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
    if (AppNavigator.navigatorKey.currentState == null) return;
    AppNavigator.openDeepLink(target);
    _pendingDeepLink = null;
  }

  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
    await _tokenRefreshSubscription?.cancel();
    _initFuture = null;
    _registerInFlight = null;
    _lastRegisteredFcmToken = null;
    _lastRegisteredAuthToken = null;
    _isInitialized = false;
    _firebaseAvailable = false;
  }

  Future<void> unregisterOnLogout() async {
    _lastRegisteredFcmToken = null;
    _lastRegisteredAuthToken = null;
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
    unawaited(NotificationBadgeCoordinator.instance.refresh());
    unawaited(ChatBadgeCoordinator.instance.refresh());
  }

  Future<void> _registerIfPermissionGranted() async {
    try {
      final settings = await _fcm.getNotificationSettings();
      debugPrint(
        '🔔 [FCM REGISTER CHECK] isLoggedIn=${AppPreferences().isLoggedIn}, permission=${settings.authorizationStatus.name}',
      );
      if (_permissionGranted(settings.authorizationStatus)) {
        await _registerCurrentToken();
      } else {
        debugPrint(
          '⚠️ [FCM REGISTER SKIPPED] Notification permission not granted (${settings.authorizationStatus.name})',
        );
      }
    } catch (error) {
      debugPrint('⚠️ [FCM REGISTER CHECK ERROR] $error');
      log('Unable to refresh push token after resume: $error');
    }
  }

  Future<void> _registerCurrentToken() async {
    final token = await _getTokenWithRetry();
    if (token != null) {
      await _registerToken(token);
    } else {
      debugPrint(
        '⚠️ [FCM REGISTER SKIPPED] Could not obtain FCM token (SERVICE_NOT_AVAILABLE or Play Services unreachable)',
      );
    }
  }

  Future<String?> _getTokenWithRetry({
    Duration initialDelay = const Duration(seconds: 2),
  }) async {
    const maxAttempts = 3;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final token = await _fcm.getToken();
        if (token != null && token.isNotEmpty) {
          return token;
        }
      } catch (error) {
        debugPrint(
          '⚠️ [FCM TOKEN ATTEMPT $attempt/$maxAttempts FAILED]: $error',
        );
        if (attempt == maxAttempts) {
          log('Unable to obtain FCM token after retries: $error');
          return null;
        }
      }
      if (attempt < maxAttempts) {
        await Future<void>.delayed(initialDelay * attempt);
      }
    }
    return null;
  }

  Future<void> _registerToken(String token, {String? appVersion}) {
    final inFlight = _registerInFlight;
    if (inFlight != null) return inFlight;

    final future = _registerTokenInternal(token, appVersion: appVersion);
    _registerInFlight = future;
    return future.whenComplete(() {
      if (identical(_registerInFlight, future)) {
        _registerInFlight = null;
      }
    });
  }

  Future<void> _registerTokenInternal(String token, {String? appVersion}) async {
    final prefs = AppPreferences();
    final authToken = prefs.token;
    if (!_firebaseAvailable ||
        !prefs.isLoggedIn ||
        authToken == null ||
        authToken.isEmpty ||
        token.length < 20 ||
        token.length > 512) {
      debugPrint(
        '⚠️ [FCM REGISTER SKIPPED] firebaseAvailable=$_firebaseAvailable, isLoggedIn=${prefs.isLoggedIn}, hasAuthToken=${authToken != null && authToken.isNotEmpty}, tokenLen=${token.length}',
      );
      return;
    }

    if (_lastRegisteredFcmToken == token &&
        _lastRegisteredAuthToken == authToken) {
      return;
    }

    if (!await isPushEnabledOnServer()) {
      debugPrint(
        '⚠️ [FCM REGISTER SKIPPED] Backend /push/status returned fcm_enabled=false',
      );
      return;
    }

    try {
      String? resolvedVersion = appVersion;
      if (resolvedVersion == null) {
        try {
          final packageInfo = await PackageInfo.fromPlatform();
          if (packageInfo.version.trim().isNotEmpty) {
            resolvedVersion = packageInfo.version.trim();
          }
        } catch (_) {
          // PackageInfo may be unavailable in isolated tests; omit app_version cleanly.
        }
      }

      final payload = <String, dynamic>{
        'token': token,
        'platform': _platformName,
        if (resolvedVersion != null && resolvedVersion.isNotEmpty)
          'app_version': resolvedVersion,
      };
      final response = await _apiClient.post(
        AppEndPoints.pushTokensEndPoint,
        data: payload,
        options: Options(receiveTimeout: const Duration(seconds: 8)),
      );
      _lastRegisteredFcmToken = token;
      _lastRegisteredAuthToken = authToken;
      await prefs.setString(FcmService._storedTokenKey, token);
      debugPrint(
        '✅ [FCM TOKEN REGISTERED ON BACKEND] HTTP ${response.statusCode} -> ${response.data}',
      );
    } catch (error, stackTrace) {
      if (error is DioException) {
        debugPrint(
          '❌ [FCM TOKEN REGISTRATION FAILED]: HTTP ${error.response?.statusCode} -> ${error.response?.data ?? error.message}',
        );
      } else {
        debugPrint('❌ [FCM TOKEN REGISTRATION FAILED]: $error');
      }
      log('Push token registration failed: $error', stackTrace: stackTrace);
    }
  }

  /// Exposed for unit testing of `/push/status` + `/push/tokens` registration behavior.
  @visibleForTesting
  Future<void> registerDeviceTokenForTesting(
    String token, {
    String? appVersion,
  }) async {
    _firebaseAvailable = true;
    await _registerToken(token, appVersion: appVersion);
  }

  Future<bool> isPushEnabledOnServer() async {
    try {
      final response = await _apiClient.get(
        AppEndPoints.pushStatusEndPoint,
        options: Options(receiveTimeout: const Duration(seconds: 6)),
      );
      final body = response.data;
      debugPrint(
        '🔔 [FCM BACKEND STATUS] HTTP ${response.statusCode} -> $body',
      );
      if (body is Map) {
        final data = body['data'];
        if (data is Map && data['fcm_enabled'] == false) return false;
      }
    } catch (error) {
      debugPrint('⚠️ [FCM BACKEND STATUS ERROR]: $error');
      log('Push status check unavailable: $error');
    }
    return true;
  }

  void _handleForegroundMessage(RemoteMessage message) {
    log('Received foreground FCM message: ${message.data}');
    debugPrint('🔔 [FCM FOREGROUND MESSAGE RECEIVED]: Title: "${message.notification?.title}", Body: "${message.notification?.body}", Data: ${message.data}');
    _foregroundMessages.add(Map<String, dynamic>.from(message.data));

    final isChat = message.data['channel'] == 'chat' ||
        message.data['type'] == 'lead_message_received' ||
        message.data['type'] == 'chat_message' ||
        message.data.containsKey('lead_reference');

    if (isChat) {
      unawaited(ChatBadgeCoordinator.instance.refresh());
    } else {
      unawaited(NotificationBadgeCoordinator.instance.refresh());
    }

    if (isNotificationForActiveConversation(message.data)) {
      log('Foreground notification suppressed: user is currently viewing this conversation');
      return;
    }

    final hasNotification = message.notification != null;
    if (hasNotification || message.data.isNotEmpty) {
      _showLocalNotification(message);
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    _handleNotificationNavigation(message.data);
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    _rememberNotificationTarget(data);
    if (_pendingDeepLink != null) {
      openPendingNotification();
      return;
    }
    // If deep_link was explicitly supplied but invalid/malformed, stay safe no-op.
    final rawLink = data['deep_link'];
    if (rawLink != null && rawLink.toString().trim().isNotEmpty) {
      return;
    }
    _openNotificationsInbox();
  }

  void _openNotificationsInbox() {
    final navigator = AppNavigator.navigatorKey.currentState;
    if (navigator != null && AppPreferences().isLoggedIn) {
      navigator.pushNamed(AppRoutes.notifications);
    }
  }

  @visibleForTesting
  static Map<String, dynamic>? parseDeepLinkPayload(Map<String, dynamic> data) {
    final rawLink = data['deep_link'];
    if (rawLink is Map) {
      final map = Map<String, dynamic>.from(rawLink);
      return map['type']?.toString() == 'screen' ? map : null;
    }
    if (rawLink is String && rawLink.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawLink);
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          return map['type']?.toString() == 'screen' ? map : null;
        }
      } catch (error) {
        log('Invalid FCM deep_link JSON: $error');
      }
      return null;
    }

    final reference = data['lead_reference']?.toString().trim();
    if (reference == null || reference.isEmpty) return null;
    return {
      'type': 'screen',
      'screen': data['channel']?.toString() == 'chat' ? 'chat' : 'portal_lead',
      'params': {'reference': reference},
    };
  }

  void _rememberNotificationTarget(Map<String, dynamic> data) {
    _pendingDeepLink = parseDeepLinkPayload(data);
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

  Future<void> _configureLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('ic_stat_notification');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) {
          _openNotificationsInbox();
          return;
        }
        try {
          final decoded = jsonDecode(payload);
          if (decoded is Map) {
            _handleNotificationNavigation(Map<String, dynamic>.from(decoded));
          } else {
            _openNotificationsInbox();
          }
        } catch (error) {
          log('Invalid local notification payload: $error');
          _openNotificationsInbox();
        }
      },
    );

    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.deleteNotificationChannel(channelId: 'high_importance_channel');
      await androidPlugin?.deleteNotificationChannel(channelId: 'high_importance_channel_v4');
      await androidPlugin?.createNotificationChannel(FcmService._channel);
      await androidPlugin?.requestNotificationsPermission();
    }
  }

  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    final title =
        notification?.title ?? _fallbackNotificationTitle(message.data);
    final body = notification?.body ?? _fallbackNotificationBody(message.data);
    if (title.isEmpty && body.isEmpty) {
      debugPrint('⚠️ [FCM LOCAL NOTIFICATION SKIPPED] Empty title and body');
      return;
    }
    final rawId =
        notification?.hashCode ??
        message.messageId?.hashCode ??
        DateTime.now().millisecondsSinceEpoch;
    final notificationId = rawId & 0x7fffffff;

    debugPrint(
      '🔔 [FCM LOCAL NOTIFICATION DISPLAYED]: ID: $notificationId, Title: "$title", Body: "$body"',
    );

    unawaited(
      _localNotificationsPlugin
          .show(
            id: notificationId,
            title: title,
            body: body,
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                FcmService._channel.id,
                FcmService._channel.name,
                channelDescription: FcmService._channel.description,
                icon: 'ic_stat_notification',
                importance: Importance.max,
                priority: Priority.max,
                playSound: true,
                enableVibration: true,
              ),
              iOS: const DarwinNotificationDetails(
                presentAlert: true,
                presentBadge: true,
                presentSound: true,
              ),
            ),
            payload: jsonEncode(message.data),
          )
          .catchError((Object error, StackTrace stackTrace) {
            debugPrint('❌ [FCM LOCAL NOTIFICATION SHOW FAILED]: $error');
            log(
              'Failed to display local notification: $error',
              stackTrace: stackTrace,
            );
          }),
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

  Future<void> printDeviceToken() async {
    try {
      final token = await _getTokenWithRetry();
      if (token != null && token.isNotEmpty) {
        log('FCM Device Token: $token', name: 'FCM');
        debugPrint('\n======================================================================');
        debugPrint('🔥 [FCM DEVICE TOKEN FOR TESTING]:');
        debugPrint(token);
        debugPrint('======================================================================\n');
      } else {
        debugPrint('\n⚠️ [FCM TOKEN] Token unavailable (check network / Google Play Services)\n');
      }
    } catch (e) {
      debugPrint('\n⚠️ [FCM TOKEN ERROR] Could not get FCM device token: $e\n');
    }
  }

  Stream<String> get onTokenRefresh => _fcm.onTokenRefresh;
}
