import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/audio/data/sound_preferences.dart';
import 'package:roadik/core/notifications/data/fcm_notification_presenter.dart';
import 'package:roadik/core/notifications/data/push_notification_channels.dart';
import 'package:roadik/core/notifications/domain/push_notification_policy.dart';
import 'package:roadik/features/notifications/data/notification_api.dart';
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
  // Background notification payloads are rendered by Android/APNs. The backend
  // selects the same channel/sound names; never display them a second time.
  if (message.notification != null) return;
  try {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    await PushNotificationChannels.create(plugin);
    final presenter = FcmNotificationPresenter(plugin: plugin);
    try {
      await presenter.show(message);
    } finally {
      await presenter.dispose();
    }
  } catch (error, trace) {
    log(
      'Unable to display a data-only FCM notification: $error',
      stackTrace: trace,
    );
  }
}

class FcmService with WidgetsBindingObserver {
  static const String _storedTokenKey = 'fcm_device_token';
  static const MethodChannel _notificationSettingsChannel = MethodChannel(
    'com.goroadik.app/notification_settings',
  );

  FcmService({
    required ApiClient apiClient,
    @visibleForTesting Future<AuthorizationStatus> Function()?
        authorizationStatusReader,
    @visibleForTesting Future<AuthorizationStatus> Function()?
        permissionRequester,
    @visibleForTesting Future<void> Function()? tokenRegistrar,
    @visibleForTesting Future<bool> Function()? settingsOpener,
  }) : _apiClient = apiClient,
       _authorizationStatusReader = authorizationStatusReader,
       _permissionRequester = permissionRequester,
       _tokenRegistrar = tokenRegistrar,
       _settingsOpener = settingsOpener;

  final ApiClient _apiClient;
  final Future<AuthorizationStatus> Function()? _authorizationStatusReader;
  final Future<AuthorizationStatus> Function()? _permissionRequester;
  final Future<void> Function()? _tokenRegistrar;
  final Future<bool> Function()? _settingsOpener;
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  FcmNotificationPresenter? _presenter;
  FcmNotificationPresenter get _pushPresenter => _presenter ??=
      FcmNotificationPresenter(plugin: _localNotificationsPlugin);
  final PushDeliveryTracker _deliveries = PushDeliveryTracker();

  bool _isInitialized = false;
  bool _firebaseAvailable = false;
  bool _pendingSyncAfterInit = false;
  bool _pendingSyncRequestPermission = false;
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
        alert: false,
        badge: true,
        sound: false,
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
        debugPrint(
          '\n======================================================================',
        );
        debugPrint('🔥 [FCM DEVICE TOKEN REFRESHED]');
        debugPrint(token);
        debugPrint(
          '======================================================================\n',
        );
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

      final hasPendingSync = _pendingSyncAfterInit;
      final shouldRequestPermission = _pendingSyncRequestPermission;
      _pendingSyncAfterInit = false;
      _pendingSyncRequestPermission = false;

      // Fetch/print token and register without stalling initialization or listeners.
      unawaited(printDeviceToken());
      if (AppPreferences().isLoggedIn) {
        if (hasPendingSync && shouldRequestPermission) {
          unawaited(onLoginSuccess());
        } else {
          unawaited(_refreshSoundPreferences());
          unawaited(_registerIfPermissionGranted());
        }
        unawaited(NotificationBadgeCoordinator.instance.refresh());
        unawaited(ChatBadgeCoordinator.instance.refresh());
      }
    } catch (error, stackTrace) {
      _firebaseAvailable = false;
      WidgetsBinding.instance.removeObserver(this);
      log('FCM initialization unavailable: $error', stackTrace: stackTrace);
    }
  }

  /// Called after a successful OTP or Google sign in. Never fires the raw OS
  /// notification permission prompt directly so the friendly pre-permission
  /// dialog on [MainScreen] can preserve the single iOS prompt chance.
  /// If notification permission is already granted, registers the token now.
  Future<void> onLoginSuccess() async {
    _lastRegisteredFcmToken = null;
    _lastRegisteredAuthToken = null;
    if (!_isInitialized || !_firebaseAvailable) {
      _pendingSyncAfterInit = true;
      _pendingSyncRequestPermission = false;
      return;
    }
    _pendingSyncAfterInit = false;
    _pendingSyncRequestPermission = false;
    unawaited(_refreshSoundPreferences());
    try {
      if (!await isPushEnabledOnServer()) return;
      await _registerIfPermissionGranted();
    } catch (error, stackTrace) {
      log(
        'Unable to register push notifications: $error',
        stackTrace: stackTrace,
      );
    }
  }

  /// Returns the current OS notification authorization status without prompting.
  Future<AuthorizationStatus> getAuthorizationStatus() async {
    final reader = _authorizationStatusReader;
    if (reader != null) return reader();
    if (!_firebaseAvailable) return AuthorizationStatus.notDetermined;
    try {
      final settings = await _fcm.getNotificationSettings();
      return settings.authorizationStatus;
    } catch (error, stackTrace) {
      log(
        'Unable to read notification authorization status: $error',
        stackTrace: stackTrace,
      );
      return AuthorizationStatus.notDetermined;
    }
  }

  /// Triggers the OS notification permission prompt and immediately registers
  /// the FCM token with the backend when granted.
  Future<AuthorizationStatus> requestPermissionAndRegister() async {
    await AppPreferences().setBool(
      AppPreferences.notificationPermissionOsRequestedKey,
      true,
    );
    final requester = _permissionRequester;
    final AuthorizationStatus status;
    if (requester != null) {
      status = await requester();
    } else if (!_firebaseAvailable) {
      return AuthorizationStatus.notDetermined;
    } else {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        try {
          final androidPlugin = _localNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
          await androidPlugin?.requestNotificationsPermission();
        } catch (error) {
          log('Android local notifications permission error: $error');
        }
      }
      final settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      status = settings.authorizationStatus;
    }

    if (_permissionGranted(status) && AppPreferences().isLoggedIn) {
      final registrar = _tokenRegistrar;
      if (registrar != null) {
        await registrar();
      } else if (await isPushEnabledOnServer()) {
        await _registerCurrentToken();
      }
    }
    return status;
  }

  /// Opens the app's notification settings screen in iOS / Android OS settings.
  Future<bool> openNotificationSettings() async {
    final opener = _settingsOpener;
    if (opener != null) return opener();
    try {
      final opened = await _notificationSettingsChannel.invokeMethod<bool>(
        'openNotificationSettings',
      );
      return opened ?? false;
    } catch (error, stackTrace) {
      log(
        'Unable to open notification settings: $error',
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  @visibleForTesting
  void markReadyForTesting({bool initialized = true, bool available = true}) {
    _isInitialized = initialized;
    _firebaseAvailable = available;
  }

  Future<void> onSessionRestored() async {
    if (!_isInitialized || !_firebaseAvailable) {
      _pendingSyncAfterInit = true;
      return;
    }
    _pendingSyncAfterInit = false;
    unawaited(_refreshSoundPreferences());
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
    await _presenter?.dispose();
    _presenter = null;
    _initFuture = null;
    _registerInFlight = null;
    _lastRegisteredFcmToken = null;
    _lastRegisteredAuthToken = null;
    _isInitialized = false;
    _firebaseAvailable = false;
    _pendingSyncAfterInit = false;
    _pendingSyncRequestPermission = false;
  }

  Future<void> unregisterOnLogout() async {
    _lastRegisteredFcmToken = null;
    _lastRegisteredAuthToken = null;
    if (!_firebaseAvailable) return;
    final preferences = AppPreferences();
    try {
      final String? token;
      if (_isIOS && await _fcm.getAPNSToken() == null) {
        token = preferences.getString(_storedTokenKey);
      } else {
        token =
            await _fcm.getToken() ?? preferences.getString(_storedTokenKey);
      }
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
    unawaited(_refreshSoundPreferences());
    unawaited(_registerIfPermissionGranted());
    unawaited(NotificationBadgeCoordinator.instance.refresh());
    unawaited(ChatBadgeCoordinator.instance.refresh());
  }

  Future<void> _registerIfPermissionGranted() async {
    try {
      final status = await getAuthorizationStatus();
      debugPrint(
        '🔔 [FCM REGISTER CHECK] isLoggedIn=${AppPreferences().isLoggedIn}, permission=${status.name}',
      );
      if (_permissionGranted(status)) {
        final registrar = _tokenRegistrar;
        if (registrar != null) {
          await registrar();
        } else {
          await _registerCurrentToken();
        }
      } else {
        debugPrint(
          '⚠️ [FCM REGISTER SKIPPED] Notification permission not granted (${status.name})',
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

  Future<String?> _waitForApnsToken({
    int maxAttempts = 5,
    Duration delay = const Duration(milliseconds: 500),
  }) async {
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final apnsToken = await _fcm.getAPNSToken();
        if (apnsToken != null && apnsToken.isNotEmpty) {
          return apnsToken;
        }
      } catch (error) {
        log('APNs token check failed (attempt $attempt/$maxAttempts): $error');
      }
      if (attempt < maxAttempts) {
        await Future<void>.delayed(delay);
      }
    }
    return null;
  }

  Future<String?> _getTokenWithRetry({
    Duration initialDelay = const Duration(seconds: 2),
  }) async {
    if (_isIOS) {
      final apnsToken = await _waitForApnsToken();
      if (apnsToken == null) {
        log('APNs token not yet available on iOS; deferring FCM token fetch.');
        return null;
      }
    }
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

  Future<void> _registerTokenInternal(
    String token, {
    String? appVersion,
  }) async {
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
        if (data is Map) {
          await const SoundPreferences().acceptServerPreferences(
            Map<String, dynamic>.from(data),
          );
          if (data['fcm_enabled'] == false) return false;
        }
      }
    } catch (error) {
      debugPrint('⚠️ [FCM BACKEND STATUS ERROR]: $error');
      log('Push status check unavailable: $error');
    }
    return true;
  }

  Future<void> _refreshSoundPreferences() async {
    if (!AppPreferences().isLoggedIn) return;
    try {
      await NotificationApi(apiClient: _apiClient).getPreferences();
    } catch (error) {
      log('Sound preference sync unavailable; keeping local value: $error');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    if (!_deliveries.accept(message.messageId)) return;
    _foregroundMessages.add(Map<String, dynamic>.from(message.data));
    if (PushNotificationPolicy.isChat(message.data)) {
      unawaited(ChatBadgeCoordinator.instance.refresh());
    } else {
      unawaited(NotificationBadgeCoordinator.instance.refresh());
    }
    if (message.notification != null || message.data.isNotEmpty) {
      await _pushPresenter.show(
        message,
        activeConversation: isNotificationForActiveConversation(message.data),
      );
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

  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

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
      await PushNotificationChannels.create(_localNotificationsPlugin);
    }
  }

  Future<String?> getToken() async {
    try {
      if (_isIOS) {
        final apnsToken = await _waitForApnsToken();
        if (apnsToken == null) return null;
      }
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
        debugPrint(
          '\n======================================================================',
        );
        debugPrint('🔥 [FCM DEVICE TOKEN FOR TESTING]:');
        debugPrint(token);
        debugPrint(
          '======================================================================\n',
        );
      } else {
        debugPrint(
          '\n⚠️ [FCM TOKEN] Token unavailable (check network / Google Play Services)\n',
        );
      }
    } catch (e) {
      debugPrint('\n⚠️ [FCM TOKEN ERROR] Could not get FCM device token: $e\n');
    }
  }

  Stream<String> get onTokenRefresh => _fcm.onTokenRefresh;
}
