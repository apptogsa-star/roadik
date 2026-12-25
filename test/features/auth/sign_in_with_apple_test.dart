import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/app_config/models/app_settings.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:roadik/features/auth/domain/entities/auth_challenge.dart';
import 'package:roadik/features/auth/domain/entities/login_result.dart';
import 'package:roadik/features/auth/domain/entities/user.dart';
import 'package:roadik/features/auth/domain/repositories/auth_repository.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_state.dart';
import 'package:roadik/features/auth/presentation/pages/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class _FakeAuthRepository implements AuthRepository {
  Either<Failure, LoginResult> appleResult = Right(LoginCancelled());

  @override
  Future<Either<Failure, UserModel>> getCurrentUser() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> requestOtp(AuthChallenge challenge) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, LoginResult>> verifyOtp(
    AuthChallenge challenge,
    String otp,
  ) => throw UnimplementedError();

  @override
  Future<Either<Failure, LoginResult>> signInWithGoogle() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, LoginResult>> signInWithApple() async => appleResult;

  @override
  Future<Either<Failure, void>> logout() => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  setUp(() async {
    await AppPreferences().clearAuthSession();
    AppBootstrapService.instance.settings = const AppSettings(
      appName: 'Roadik',
      allowGuest: true,
      featureFlags: {'auth_google': true, 'auth_apple': true},
      raw: {},
      integrations: IntegrationsSettings(),
    );
  });

  Widget buildLoginApp(AuthCubit cubit) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => BlocProvider.value(
        value: cubit,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
  }

  testWidgets(
    'shows Sign in with Apple on iOS and hides Google while iosClientId is empty',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      AppBootstrapService.instance.settings = const AppSettings(
        appName: 'Roadik',
        allowGuest: true,
        featureFlags: {'auth_google': true, 'auth_apple': true},
        raw: {},
        integrations: IntegrationsSettings(
          googleSignIn: GoogleSignInIntegrationSettings(iosClientId: ''),
        ),
      );
      try {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final cubit = AuthCubit(
          authRepository: _FakeAuthRepository(),
          fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(buildLoginApp(cubit));
        await tester.pump();

        expect(
          find.text(AppStringsCatalog11.continueWithApple),
          findsOneWidget,
        );
        expect(find.text(AppStringsCatalog05.loginWithGoogle), findsNothing);
        expect(tester.takeException(), isNull);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets(
    'shows both Apple and Google on iOS once iosClientId is configured',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      AppBootstrapService.instance.settings = const AppSettings(
        appName: 'Roadik',
        allowGuest: true,
        featureFlags: {'auth_google': true, 'auth_apple': true},
        raw: {},
        integrations: IntegrationsSettings(
          googleSignIn: GoogleSignInIntegrationSettings(
            iosClientId: '12345-ios.apps.googleusercontent.com',
          ),
        ),
      );
      try {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final cubit = AuthCubit(
          authRepository: _FakeAuthRepository(),
          fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(buildLoginApp(cubit));
        await tester.pump();

        expect(
          find.text(AppStringsCatalog11.continueWithApple),
          findsOneWidget,
        );
        expect(find.text(AppStringsCatalog05.loginWithGoogle), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets('hides Sign in with Apple on Android and keeps Google visible', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cubit = AuthCubit(
        authRepository: _FakeAuthRepository(),
        fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(buildLoginApp(cubit));
      await tester.pump();

      expect(find.text(AppStringsCatalog11.continueWithApple), findsNothing);
      expect(find.text(AppStringsCatalog05.loginWithGoogle), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('signInWithApple posts standard payload to auth/apple and saves token', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final dio = Dio();
      final client = ApiClient(dio: dio);
      String? capturedPath;
      dynamic capturedData;
      String? capturedGuestToken;
      await AppPreferences().saveGuestToken('guest-12345678');

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            capturedData = options.data;
            capturedGuestToken = options.headers['X-Guest-Token']?.toString();
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': true,
                  'message': 'OK',
                  'data': {
                    'access_token': 'apple-access-token',
                    'user': {
                      'id': 42,
                      'name': 'Youssef Roadik',
                      'email': 'youssef@privaterelay.appleid.com',
                      'phone': '',
                      'role': 'client',
                    },
                  },
                },
              ),
            );
          },
        ),
      );

      final dataSource = AuthRemoteDataSourceImpl(
        apiClient: client,
        appleCredentialProvider: () async => const AuthorizationCredentialAppleID(
          userIdentifier: 'apple-user-1',
          givenName: 'Youssef',
          familyName: 'Roadik',
          authorizationCode: 'auth-code-xyz',
          email: 'youssef@privaterelay.appleid.com',
          identityToken: 'id-token-jwt',
          state: null,
        ),
      );

      final result = await dataSource.signInWithApple();

      expect(capturedPath, AppEndPoints.appleLoginEndPoint);
      expect(capturedGuestToken, 'guest-12345678');
      expect(capturedData, {
        'identity_token': 'id-token-jwt',
        'authorization_code': 'auth-code-xyz',
        'device_name': 'flutter-ios',
        'given_name': 'Youssef',
        'family_name': 'Roadik',
        'email': 'youssef@privaterelay.appleid.com',
      });
      expect(result, isA<LoginSuccess>());
      expect((result as LoginSuccess).user.token, 'apple-access-token');
      expect(AppPreferences().token, 'apple-access-token');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('signInWithApple omits empty optional name and email fields', () async {
    final dio = Dio();
    dynamic capturedData;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedData = options.data;
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'message': 'OK',
                'data': {
                  'access_token': 'apple-token-2',
                  'user': {
                    'id': 7,
                    'name': 'Returning User',
                    'email': 'user@example.com',
                    'phone': '',
                    'role': 'client',
                  },
                },
              },
            ),
          );
        },
      ),
    );

    final dataSource = AuthRemoteDataSourceImpl(
      apiClient: ApiClient(dio: dio),
      appleCredentialProvider: () async => const AuthorizationCredentialAppleID(
        userIdentifier: 'apple-user-2',
        givenName: '  ',
        familyName: null,
        authorizationCode: 'auth-code-2',
        email: '',
        identityToken: 'id-token-2',
        state: null,
      ),
    );

    await dataSource.signInWithApple();

    expect(capturedData is Map, isTrue);
    final payload = Map<String, dynamic>.from(capturedData as Map);
    expect(payload['identity_token'], 'id-token-2');
    expect(payload['authorization_code'], 'auth-code-2');
    expect(payload.containsKey('given_name'), isFalse);
    expect(payload.containsKey('family_name'), isFalse);
    expect(payload.containsKey('email'), isFalse);
  });

  test('signInWithApple returns LoginCancelled when user cancels Apple sheet', () async {
    final dataSource = AuthRemoteDataSourceImpl(
      apiClient: ApiClient(dio: Dio()),
      appleCredentialProvider: () async =>
          throw const SignInWithAppleAuthorizationException(
            code: AuthorizationErrorCode.canceled,
            message: 'The user canceled the authorization attempt.',
          ),
    );

    final result = await dataSource.signInWithApple();
    expect(result, isA<LoginCancelled>());
  });

  test('signInWithApple throws clear AuthFailure when identityToken is missing', () async {
    final dio = Dio();
    var networkCalled = false;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          networkCalled = true;
          handler.next(options);
        },
      ),
    );

    final dataSource = AuthRemoteDataSourceImpl(
      apiClient: ApiClient(dio: dio),
      appleCredentialProvider: () async => const AuthorizationCredentialAppleID(
        userIdentifier: 'apple-user-3',
        givenName: null,
        familyName: null,
        authorizationCode: 'auth-code-3',
        email: null,
        identityToken: null,
        state: null,
      ),
    );

    await expectLater(
      dataSource.signInWithApple(),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          AppStringsCatalog11.failedToGetAppleIdentityToken,
        ),
      ),
    );
    expect(networkCalled, isFalse);
  });

  for (final code in [404, 503]) {
    test('signInWithApple handles backend $code safely as unavailable', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.reject(
            DioException(
              requestOptions: options,
              response: Response(
                requestOptions: options,
                statusCode: code,
                data: {'status': false, 'message': 'Endpoint disabled'},
              ),
              type: DioExceptionType.badResponse,
            ),
          ),
        ),
      );

      final dataSource = AuthRemoteDataSourceImpl(
        apiClient: ApiClient(dio: dio),
        appleCredentialProvider: () async => const AuthorizationCredentialAppleID(
          userIdentifier: 'apple-user-err',
          givenName: null,
          familyName: null,
          authorizationCode: 'auth-code-err',
          email: null,
          identityToken: 'id-token-err',
          state: null,
        ),
      );

      await expectLater(
        dataSource.signInWithApple(),
        throwsA(
          isA<AuthFailure>()
              .having((f) => f.statusCode, 'statusCode', code)
              .having(
                (f) => f.message,
                'message',
                AppStringsCatalog11.loginWithAppleUnavailable,
              ),
        ),
      );
    });
  }

  test('AuthCubit cancellation does not emit AuthError or stay on AuthLoading', () async {
    final repo = _FakeAuthRepository()..appleResult = Right(LoginCancelled());
    final cubit = AuthCubit(
      authRepository: repo,
      fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
    );
    addTearDown(cubit.close);

    final emitted = <AuthState>[];
    final sub = cubit.stream.listen(emitted.add);
    addTearDown(sub.cancel);

    await cubit.signInWithApple();
    await Future<void>.delayed(Duration.zero);

    expect(emitted, [AuthLoading(), AuthInitial()]);
    expect(cubit.state, isNot(isA<AuthLoading>()));
    expect(cubit.state, isNot(isA<AuthError>()));
  });

  test('AuthCubit exposes 404/503/403 as unavailableApple', () async {
    for (final code in [403, 404, 503]) {
      final repo = _FakeAuthRepository()
        ..appleResult = Left(
          AuthFailure(
            AppStringsCatalog11.loginWithAppleUnavailable,
            statusCode: code,
          ),
        );
      final cubit = AuthCubit(
        authRepository: repo,
        fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
      );
      addTearDown(cubit.close);

      await cubit.signInWithApple();

      expect(cubit.state, isA<AuthError>());
      expect((cubit.state as AuthError).unavailableApple, isTrue);
    }
  });

  testWidgets('hides Sign in with Apple on iOS when integrations.apple_sign_in is disabled', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    AppBootstrapService.instance.settings = const AppSettings(
      appName: 'Roadik',
      allowGuest: true,
      featureFlags: {'auth_google': true, 'auth_apple': true},
      raw: {},
      integrations: IntegrationsSettings(
        appleSignIn: AppleSignInIntegrationSettings(enabled: false),
      ),
    );
    try {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cubit = AuthCubit(
        authRepository: _FakeAuthRepository(),
        fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(buildLoginApp(cubit));
      await tester.pump();

      expect(find.text(AppStringsCatalog11.continueWithApple), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('HomePayload parses data.integrations including apple_sign_in and google_sign_in', () {
    final home = HomePayload.fromJson({
      'status': true,
      'data': {
        'schema_version': 2,
        'sections': [],
        'integrations': {
          'google_sign_in': {
            'enabled': true,
            'client_id': 'web-client.apps.googleusercontent.com',
            'ios_client_id': 'ios-client.apps.googleusercontent.com',
          },
          'apple_sign_in': {
            'enabled': false,
            'bundle_id': 'com.goroadik.app',
            'services_id': 'com.goroadik.web',
            'redirect_uri': 'https://www.goroadik.com/auth/apple/callback',
          },
        },
      },
    });

    expect(home.integrations, isNotNull);
    expect(home.integrations!.googleSignIn.iosClientId, 'ios-client.apps.googleusercontent.com');
    expect(home.integrations!.appleSignIn.enabled, isFalse);
    expect(home.integrations!.appleSignIn.clientId, 'com.goroadik.web');
    expect(
      home.integrations!.appleSignIn.redirectUri,
      'https://www.goroadik.com/auth/apple/callback',
    );
  });

  testWidgets('shows both Google and Apple on Android once apple_sign_in Services ID and callback are configured', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AppBootstrapService.instance.settings = AppSettings(
      appName: 'Roadik',
      allowGuest: true,
      featureFlags: const {'auth_google': true, 'auth_apple': true},
      raw: const {},
      integrations: IntegrationsSettings.fromJson(const {
        'apple_sign_in': {
          'enabled': true,
          'client_id': 'com.goroadik.web',
          'redirect_uri': 'https://www.goroadik.com/auth/apple/callback',
        },
      }),
    );
    try {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cubit = AuthCubit(
        authRepository: _FakeAuthRepository(),
        fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(buildLoginApp(cubit));
      await tester.pump();

      expect(find.text(AppStringsCatalog11.continueWithApple), findsOneWidget);
      expect(find.text(AppStringsCatalog05.loginWithGoogle), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
