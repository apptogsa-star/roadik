import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/auth/data/account_deletion_api.dart';
import 'package:roadik/features/auth/presentation/widgets/account_session_actions.dart';
import 'package:roadik/features/profile/presentation/pages/delete_account_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _StubResponder =
    void Function(RequestOptions options, RequestInterceptorHandler handler);

AccountDeletionApi _makeApi(
  _StubResponder respond,
  List<RequestOptions> captured,
) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        captured.add(options);
        respond(options, handler);
      },
    ),
  );
  return AccountDeletionApi(apiClient: ApiClient(dio: dio));
}

Future<void> _setPhoneViewport(WidgetTester tester) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _tapInScroll(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

Widget _wrapScreen(Widget home, {Locale locale = const Locale('en')}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(splashFactory: NoSplash.splashFactory),
      home: home,
      routes: {
        AppRoutes.main: (_) => const Scaffold(body: Text('GUEST_HOME_SHELL')),
        AppRoutes.login: (_) => const Scaffold(body: Text('LOGIN_SCREEN')),
      },
    ),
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
    await AppPreferences().clearLocalAccountAndCaches();
    await AppPreferences().setGuestMode(false);
  });

  test('canDeleteCurrentAccount allows only logged-in client accounts', () async {
    expect(AccountSessionActions.canDeleteCurrentAccount(), isFalse);

    await AppPreferences().saveUserData(
      role: 'client',
      token: 'tok-client',
    );
    await AppPreferences().setLoggedIn(true);
    expect(AccountSessionActions.canDeleteCurrentAccount(), isTrue);

    await AppPreferences().saveRole('admin');
    expect(AccountSessionActions.canDeleteCurrentAccount(), isFalse);
    expect(
      AccountSessionActions.canDeleteCurrentAccount(userType: 'staff'),
      isFalse,
    );
    expect(
      AccountSessionActions.canDeleteCurrentAccount(userType: 'client'),
      isTrue,
    );
  });

  testWidgets(
    'two-step flow requests OTP without body, enforces 6 digits + DELETE, and confirms deletion',
    (tester) async {
      await _setPhoneViewport(tester);
      final requests = <RequestOptions>[];
      String? deletedMessage;

      final api = _makeApi((options, handler) {
        if (options.method == 'POST' &&
            options.path == 'account/deletion/request-otp') {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'message': 'Code sent.',
                'data': {
                  'channel': 'email',
                  'masked_destination': 'u***@example.com',
                },
              },
            ),
          );
          return;
        }
        if (options.method == 'DELETE' && options.path == 'account') {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'message': 'Your account has been deleted.',
                'data': {'deleted': true},
              },
            ),
          );
          return;
        }
        handler.reject(DioException(requestOptions: options));
      }, requests);

      await tester.pumpWidget(
        _wrapScreen(
          DeleteAccountScreen(
            api: api,
            onAccountDeleted: (_, message) async {
              deletedMessage = message;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Warning & summary visible
      expect(find.text('What will be removed'), findsOneWidget);
      expect(find.text('What may be retained internally'), findsOneWidget);
      await _tapInScroll(
        tester,
        find.byKey(const ValueKey('delete-account-request-otp-btn')),
      );
      await tester.pumpAndSettle();

      expect(requests, hasLength(1));
      expect(requests.first.method, 'POST');
      expect(requests.first.path, 'account/deletion/request-otp');
      expect(requests.first.data, isNull);
      expect(find.text('u***@example.com'), findsOneWidget);

      // Final button stays disabled until BOTH 6-digit OTP and literal DELETE
      ElevatedButton submitButton() => tester.widget<ElevatedButton>(
        find.byKey(const ValueKey('delete-account-submit-btn')),
      );

      expect(submitButton().onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('delete-account-otp-field')),
        '12345',
      );
      await tester.enterText(
        find.byKey(const ValueKey('delete-account-confirm-field')),
        'DELETE',
      );
      await tester.pump();
      expect(submitButton().onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('delete-account-otp-field')),
        '123456',
      );
      await tester.enterText(
        find.byKey(const ValueKey('delete-account-confirm-field')),
        'delete',
      );
      await tester.pump();
      expect(submitButton().onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('delete-account-confirm-field')),
        'DELETE',
      );
      await tester.pump();
      expect(submitButton().onPressed, isNotNull);

      await _tapInScroll(
        tester,
        find.byKey(const ValueKey('delete-account-submit-btn')),
      );
      await tester.pumpAndSettle();

      expect(requests, hasLength(2));
      expect(requests.last.method, 'DELETE');
      expect(requests.last.path, 'account');
      expect(requests.last.data, {'otp': '123456', 'confirmation': 'DELETE'});
      expect(deletedMessage, 'Your account has been deleted.');
    },
  );

  testWidgets(
    '422 otp error keeps screen open and surfaces inline otp error without clearing session',
    (tester) async {
      await _setPhoneViewport(tester);
      await AppPreferences().saveUserData(
        role: 'client',
        token: 'live-token',
      );
      await AppPreferences().setLoggedIn(true);

      final requests = <RequestOptions>[];
      final api = _makeApi((options, handler) {
        if (options.path == 'account/deletion/request-otp') {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {
                  'channel': 'phone',
                  'masked_destination': '+2010***7658',
                },
              },
            ),
          );
          return;
        }
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: options,
              statusCode: 422,
              data: {
                'status': false,
                'message': 'Validation failed.',
                'errors': {
                  'otp': ['The verification code is invalid or expired.'],
                },
              },
            ),
          ),
        );
      }, requests);

      await tester.pumpWidget(_wrapScreen(DeleteAccountScreen(api: api)));
      await tester.pumpAndSettle();

      await _tapInScroll(
        tester,
        find.byKey(const ValueKey('delete-account-request-otp-btn')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('delete-account-otp-field')),
        '000000',
      );
      await tester.enterText(
        find.byKey(const ValueKey('delete-account-confirm-field')),
        'DELETE',
      );
      await tester.pump();

      await _tapInScroll(
        tester,
        find.byKey(const ValueKey('delete-account-submit-btn')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('The verification code is invalid or expired.'),
        findsOneWidget,
      );
      expect(AppPreferences().isLoggedIn, isTrue);
      expect(AppPreferences().token, 'live-token');
    },
  );

  testWidgets('429 throttles without auto-retry and disables button temporarily', (
    tester,
  ) async {
    await _setPhoneViewport(tester);
    final requests = <RequestOptions>[];
    final api = _makeApi((options, handler) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 429,
            data: {
              'status': false,
              'message': 'Too many attempts. Please wait.',
            },
          ),
        ),
      );
    }, requests);

    await tester.pumpWidget(
      _wrapScreen(
        DeleteAccountScreen(
          api: api,
          rateLimitCooldown: const Duration(seconds: 5),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _tapInScroll(
      tester,
      find.byKey(const ValueKey('delete-account-request-otp-btn')),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(requests, hasLength(1));
    await tester.scrollUntilVisible(
      find.text('Too many attempts. Please wait.'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Too many attempts. Please wait.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('delete-account-request-otp-btn')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final btn = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey('delete-account-request-otp-btn')),
    );
    expect(btn.onPressed, isNull);

    // Wait past cooldown — still only 1 request (no automatic retries)
    await tester.pump(const Duration(seconds: 6));
    expect(requests, hasLength(1));
  });

  testWidgets('401 invokes unauthorized handler', (tester) async {
    await _setPhoneViewport(tester);
    var unauthorizedCalled = false;
    final api = _makeApi((options, handler) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 401,
            data: {'status': false, 'message': 'Unauthenticated.'},
          ),
        ),
      );
    }, []);

    await tester.pumpWidget(
      _wrapScreen(
        DeleteAccountScreen(
          api: api,
          onUnauthorized: (_) async => unauthorizedCalled = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _tapInScroll(
      tester,
      find.byKey(const ValueKey('delete-account-request-otp-btn')),
    );
    await tester.pumpAndSettle();

    expect(unauthorizedCalled, isTrue);
  });

  testWidgets(
    'completeAccountDeletionExit wipes local session/caches and opens Guest Shell (Home)',
    (tester) async {
      await _setPhoneViewport(tester);
      await AppPreferences().saveUserData(
        name: 'Client User',
        email: 'client@example.com',
        role: 'client',
        token: 'secret-token',
      );
      await AppPreferences().setLoggedIn(true);
      await AppPreferences().setString('business_create_draft_v1', '{"draft":1}');
      AppBootstrapService.instance.homePayload = const HomePayload(
        schemaVersion: 1,
        sections: [],
        contract: null,
      );

      final api = _makeApi((options, handler) {
        if (options.path == 'account/deletion/request-otp') {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {
                  'channel': 'email',
                  'masked_destination': 'c***@example.com',
                },
              },
            ),
          );
          return;
        }
        handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'status': true,
              'message': 'Your account has been deleted.',
              'data': {'deleted': true},
            },
          ),
        );
      }, []);

      await tester.pumpWidget(_wrapScreen(DeleteAccountScreen(api: api)));
      await tester.pumpAndSettle();

      await _tapInScroll(
        tester,
        find.byKey(const ValueKey('delete-account-request-otp-btn')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('delete-account-otp-field')),
        '654321',
      );
      await tester.enterText(
        find.byKey(const ValueKey('delete-account-confirm-field')),
        'DELETE',
      );
      await tester.pump();

      await _tapInScroll(
        tester,
        find.byKey(const ValueKey('delete-account-submit-btn')),
      );
      await tester.pumpAndSettle();

      expect(find.text('GUEST_HOME_SHELL'), findsOneWidget);
      expect(AppPreferences().isLoggedIn, isFalse);
      expect(AppPreferences().token, isNull);
      expect(AppPreferences().isGuest, isTrue);
      expect(AppPreferences().getString('business_create_draft_v1'), isNull);
      expect(AppBootstrapService.instance.homePayload, isNull);
    },
  );
}
