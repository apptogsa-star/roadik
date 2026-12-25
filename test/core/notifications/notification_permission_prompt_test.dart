import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/core/notifications/presentation/notification_permission_prompt.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePermissionGateway implements NotificationPermissionGateway {
  _FakePermissionGateway({
    this.status = AuthorizationStatus.notDetermined,
    this.requestResult = AuthorizationStatus.authorized,
  });

  AuthorizationStatus status;
  AuthorizationStatus requestResult;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<AuthorizationStatus> getAuthorizationStatus() async => status;

  @override
  Future<AuthorizationStatus> requestPermissionAndRegister() async {
    requestCalls++;
    status = requestResult;
    return requestResult;
  }

  @override
  Future<bool> openNotificationSettings() async {
    openSettingsCalls++;
    return true;
  }
}

ApiClient _stubPushStatusDio({bool fcmEnabled = true}) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        if (options.path == AppEndPoints.pushStatusEndPoint) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {'fcm_enabled': fcmEnabled},
              },
            ),
          );
          return;
        }
        handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {'status': true, 'data': <String, dynamic>{}},
          ),
        );
      },
    ),
  );
  return ApiClient(dio: dio);
}

Widget _buildTestHost({
  required Widget child,
  Locale locale = const Locale('ar'),
  ThemeMode themeMode = ThemeMode.dark,
}) {
  return MaterialApp(
    themeMode: themeMode,
    theme: ThemeData.light(useMaterial3: false),
    darkTheme: ThemeData.dark(useMaterial3: false),
    locale: locale,
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  setUp(() async {
    NotificationPermissionPrompt.resetForTesting();
    await AppPreferences().clear();
    await AppPreferences().clearAuthSession();
  });

  group('FcmService permission handling', () {
    test(
      'onLoginSuccess does NOT call raw requestPermission when notDetermined',
      () async {
        var permissionRequestCalls = 0;
        var tokenRegisterCalls = 0;
        final service = FcmService(
          apiClient: _stubPushStatusDio(fcmEnabled: true),
          authorizationStatusReader: () async =>
              AuthorizationStatus.notDetermined,
          permissionRequester: () async {
            permissionRequestCalls++;
            return AuthorizationStatus.authorized;
          },
          tokenRegistrar: () async {
            tokenRegisterCalls++;
          },
        )..markReadyForTesting();

        await AppPreferences().saveToken('auth-token');
        await AppPreferences().setLoggedIn(true);

        await service.onLoginSuccess();

        expect(permissionRequestCalls, 0);
        expect(tokenRegisterCalls, 0);
      },
    );

    test(
      'onLoginSuccess registers token immediately when permission is already granted',
      () async {
        var permissionRequestCalls = 0;
        var tokenRegisterCalls = 0;
        final service = FcmService(
          apiClient: _stubPushStatusDio(fcmEnabled: true),
          authorizationStatusReader: () async => AuthorizationStatus.authorized,
          permissionRequester: () async {
            permissionRequestCalls++;
            return AuthorizationStatus.authorized;
          },
          tokenRegistrar: () async {
            tokenRegisterCalls++;
          },
        )..markReadyForTesting();

        await AppPreferences().saveToken('auth-token');
        await AppPreferences().setLoggedIn(true);

        await service.onLoginSuccess();

        expect(permissionRequestCalls, 0);
        expect(tokenRegisterCalls, 1);
      },
    );

    test(
      'requestPermissionAndRegister persists OS prompt flag and registers when granted',
      () async {
        var permissionRequestCalls = 0;
        var tokenRegisterCalls = 0;
        final service = FcmService(
          apiClient: _stubPushStatusDio(fcmEnabled: true),
          permissionRequester: () async {
            permissionRequestCalls++;
            return AuthorizationStatus.authorized;
          },
          tokenRegistrar: () async {
            tokenRegisterCalls++;
          },
        )..markReadyForTesting();

        await AppPreferences().saveToken('auth-token');
        await AppPreferences().setLoggedIn(true);

        final status = await service.requestPermissionAndRegister();

        expect(status, AuthorizationStatus.authorized);
        expect(permissionRequestCalls, 1);
        expect(tokenRegisterCalls, 1);
        expect(
          AppPreferences().getBool(
            AppPreferences.notificationPermissionOsRequestedKey,
          ),
          isTrue,
        );
      },
    );

    test(
      'didChangeAppLifecycleState(resumed) registers token after returning from settings',
      () async {
        var currentStatus = AuthorizationStatus.denied;
        var tokenRegisterCalls = 0;
        final service = FcmService(
          apiClient: _stubPushStatusDio(fcmEnabled: true),
          authorizationStatusReader: () async => currentStatus,
          tokenRegistrar: () async {
            tokenRegisterCalls++;
          },
        )..markReadyForTesting();

        await AppPreferences().saveToken('auth-token');
        await AppPreferences().setLoggedIn(true);

        service.didChangeAppLifecycleState(AppLifecycleState.resumed);
        await Future<void>.delayed(Duration.zero);
        expect(tokenRegisterCalls, 0);

        currentStatus = AuthorizationStatus.authorized;
        service.didChangeAppLifecycleState(AppLifecycleState.resumed);
        await Future<void>.delayed(Duration.zero);
        expect(tokenRegisterCalls, 1);
      },
    );

    test(
      'openNotificationSettings invokes com.goroadik.app/notification_settings channel',
      () async {
        const channel = MethodChannel('com.goroadik.app/notification_settings');
        final calls = <String>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              calls.add(call.method);
              return true;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
        });

        final service = FcmService(apiClient: _stubPushStatusDio());
        final opened = await service.openNotificationSettings();

        expect(opened, isTrue);
        expect(calls, ['openNotificationSettings']);
      },
    );
  });

  group('NotificationPermissionPrompt.resolveAction', () {
    final now = DateTime(2026, 12, 24, 12);

    test('returns none when already authorized or provisional', () {
      for (final status in [
        AuthorizationStatus.authorized,
        AuthorizationStatus.provisional,
      ]) {
        expect(
          NotificationPermissionPrompt.resolveAction(
            status: status,
            osPromptedBefore: false,
            deferredAtMs: null,
            now: now,
            userInitiated: true,
            isIOS: true,
          ),
          NotificationPermissionAction.none,
        );
      }
    });

    test('respects 3-day cooldown for auto pre-permission on iOS', () {
      final twoDaysAgo = now
          .subtract(const Duration(days: 2))
          .millisecondsSinceEpoch;
      final fourDaysAgo = now
          .subtract(const Duration(days: 4))
          .millisecondsSinceEpoch;

      expect(
        NotificationPermissionPrompt.resolveAction(
          status: AuthorizationStatus.notDetermined,
          osPromptedBefore: false,
          deferredAtMs: twoDaysAgo,
          now: now,
          userInitiated: false,
          isIOS: true,
        ),
        NotificationPermissionAction.none,
      );
      expect(
        NotificationPermissionPrompt.resolveAction(
          status: AuthorizationStatus.notDetermined,
          osPromptedBefore: false,
          deferredAtMs: fourDaysAgo,
          now: now,
          userInitiated: false,
          isIOS: true,
        ),
        NotificationPermissionAction.showPrePermission,
      );
      expect(
        NotificationPermissionPrompt.resolveAction(
          status: AuthorizationStatus.notDetermined,
          osPromptedBefore: false,
          deferredAtMs: twoDaysAgo,
          now: now,
          userInitiated: true,
          isIOS: true,
        ),
        NotificationPermissionAction.showPrePermission,
      );
    });

    test('distinguishes Android first-ask denied from post-prompt denied', () {
      // Android reports denied before OS prompt is ever shown -> pre-permission.
      expect(
        NotificationPermissionPrompt.resolveAction(
          status: AuthorizationStatus.denied,
          osPromptedBefore: false,
          deferredAtMs: null,
          now: now,
          userInitiated: false,
          isIOS: false,
        ),
        NotificationPermissionAction.showPrePermission,
      );
      // Android after OS prompt -> silent on auto, Open Settings on user action.
      expect(
        NotificationPermissionPrompt.resolveAction(
          status: AuthorizationStatus.denied,
          osPromptedBefore: true,
          deferredAtMs: null,
          now: now,
          userInitiated: false,
          isIOS: false,
        ),
        NotificationPermissionAction.none,
      );
      expect(
        NotificationPermissionPrompt.resolveAction(
          status: AuthorizationStatus.denied,
          osPromptedBefore: true,
          deferredAtMs: null,
          now: now,
          userInitiated: true,
          isIOS: false,
        ),
        NotificationPermissionAction.showOpenSettings,
      );
    });

    test('iOS denied always maps to Open Settings only when userInitiated', () {
      expect(
        NotificationPermissionPrompt.resolveAction(
          status: AuthorizationStatus.denied,
          osPromptedBefore: false,
          deferredAtMs: null,
          now: now,
          userInitiated: false,
          isIOS: true,
        ),
        NotificationPermissionAction.none,
      );
      expect(
        NotificationPermissionPrompt.resolveAction(
          status: AuthorizationStatus.denied,
          osPromptedBefore: false,
          deferredAtMs: null,
          now: now,
          userInitiated: true,
          isIOS: true,
        ),
        NotificationPermissionAction.showOpenSettings,
      );
    });
  });

  group('NotificationPermissionPrompt dialogs & banner', () {
    testWidgets(
      'tapping Later in pre-permission dialog skips OS prompt and stores cooldown',
      (tester) async {
        final gateway = _FakePermissionGateway(
          status: AuthorizationStatus.notDetermined,
        );
        final now = DateTime(2026, 12, 24, 15);
        await AppPreferences().setLoggedIn(true);

        await tester.pumpWidget(
          _buildTestHost(
            locale: const Locale('ar'),
            themeMode: ThemeMode.dark,
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    NotificationPermissionPrompt.maybePromptOnMainScreen(
                      context,
                      gateway: gateway,
                      now: now,
                      isIOSOverride: true,
                    ),
                child: const Text('Open'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('notification_pre_permission_dialog')),
          findsOneWidget,
        );
        expect(find.text('فعّل الإشعارات لتبقى على اطلاع'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('notification_pre_permission_later_btn')),
        );
        await tester.pumpAndSettle();

        expect(gateway.requestCalls, 0);
        expect(
          AppPreferences().getInt(
            AppPreferences.notificationPermissionDeferredAtMsKey,
          ),
          now.millisecondsSinceEpoch,
        );
        expect(
          AppPreferences().getBool(
            AppPreferences.notificationPermissionOsRequestedKey,
          ),
          isNot(true),
        );
      },
    );

    testWidgets(
      'tapping Enable Notifications in English pre-permission dialog requests permission',
      (tester) async {
        final gateway = _FakePermissionGateway(
          status: AuthorizationStatus.notDetermined,
          requestResult: AuthorizationStatus.authorized,
        );

        await tester.pumpWidget(
          _buildTestHost(
            locale: const Locale('en'),
            themeMode: ThemeMode.light,
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => NotificationPermissionPrompt.ensureOrPrompt(
                  context,
                  gateway: gateway,
                  userInitiated: true,
                  isIOSOverride: true,
                ),
                child: const Text('Trigger'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        await tester.pumpAndSettle();

        expect(
          find.text('Enable Notifications to Stay Updated'),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const Key('notification_pre_permission_enable_btn')),
        );
        await tester.pumpAndSettle();

        expect(gateway.requestCalls, 1);
        expect(
          AppPreferences().getBool(
            AppPreferences.notificationPermissionOsRequestedKey,
          ),
          isTrue,
        );
        expect(
          AppPreferences().getInt(
            AppPreferences.notificationPermissionDeferredAtMsKey,
          ),
          isNull,
        );
      },
    );

    testWidgets(
      'denied user sees Open Settings recovery dialog and tapping opens native settings',
      (tester) async {
        final gateway = _FakePermissionGateway(
          status: AuthorizationStatus.denied,
        );

        await tester.pumpWidget(
          _buildTestHost(
            locale: const Locale('ar'),
            themeMode: ThemeMode.dark,
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => NotificationPermissionPrompt.ensureOrPrompt(
                  context,
                  gateway: gateway,
                  userInitiated: true,
                  isIOSOverride: true,
                ),
                child: const Text('Recover'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Recover'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('notification_settings_recovery_dialog')),
          findsOneWidget,
        );
        expect(find.text('الإشعارات غير مفعّلة'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('notification_settings_open_btn')),
        );
        await tester.pumpAndSettle();

        expect(gateway.openSettingsCalls, 1);
        expect(gateway.requestCalls, 0);
      },
    );

    testWidgets('disabled banner renders cleanly and responds to tap', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _buildTestHost(
          locale: const Locale('ar'),
          themeMode: ThemeMode.light,
          child: NotificationPermissionDisabledBanner(
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('notification_permission_disabled_banner')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('notification_permission_disabled_banner')),
      );
      expect(tapped, isTrue);
    });
  });

  group('AppPreferences.logout preserves notification prompt flags', () {
    test('retains os-requested and deferred timestamps across logout', () async {
      final deferredMs = DateTime(2026, 12, 24).millisecondsSinceEpoch;
      await AppPreferences().setBool(
        AppPreferences.notificationPermissionOsRequestedKey,
        true,
      );
      await AppPreferences().setInt(
        AppPreferences.notificationPermissionDeferredAtMsKey,
        deferredMs,
      );

      await AppPreferences().logout();

      expect(
        AppPreferences().getBool(
          AppPreferences.notificationPermissionOsRequestedKey,
        ),
        isTrue,
      );
      expect(
        AppPreferences().getInt(
          AppPreferences.notificationPermissionDeferredAtMsKey,
        ),
        deferredMs,
      );
    });
  });
}
