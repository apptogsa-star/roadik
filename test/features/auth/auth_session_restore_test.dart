import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/app_config/models/app_settings.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/auth/data/models/auth_challenge.dart';
import 'package:roadik/features/auth/data/models/login_success.dart';
import 'package:roadik/features/auth/data/models/user_model.dart';
import 'package:roadik/features/auth/domain/repositories/auth_repository.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_state.dart';
import 'package:roadik/features/auth/presentation/pages/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  setUp(() async {
    AppBootstrapService.instance.settings = const AppSettings(
      appName: 'Roadik',
      allowGuest: true,
      featureFlags: {},
      raw: {},
      integrations: IntegrationsSettings(),
    );
    await AppPreferences().clearAuthSession();
    await AppPreferences().saveToken('saved-token');
    await AppPreferences().setLoggedIn(false);
  });

  test(
    'saved token is sent to auth/me before the login flag is restored',
    () async {
      final dio = Dio();
      final client = ApiClient(dio: dio);
      String? authorization;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            authorization = options.headers['Authorization']?.toString();
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': true,
                  'message': '',
                  'data': <String, dynamic>{},
                },
              ),
            );
          },
        ),
      );

      await client.get(AppEndPoints.meEndPoint);

      expect(authorization, 'Bearer saved-token');
    },
  );

  test('API diagnostics do not print the bearer token', () async {
    final dio = Dio();
    final client = ApiClient(dio: dio);
    final logs = <String>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response(requestOptions: options, statusCode: 200, data: {}),
        ),
      ),
    );

    await runZoned(
      () => client.get(AppEndPoints.meEndPoint),
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) => logs.add(line),
      ),
    );

    expect(logs.join('\n'), isNot(contains('saved-token')));
  });

  test(
    'a saved token restores the user even when the login flag is false',
    () async {
      final repository = _CurrentUserRepository();
      final cubit = AuthCubit(
        authRepository: repository,
        fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
      );

      final restored = await cubit.restoreSession();

      expect(restored, isTrue);
      expect(repository.currentUserCalls, 1);
      expect(AppPreferences().isLoggedIn, isTrue);
      await cubit.close();
    },
  );

  testWidgets('LoginScreen presents Email OTP and Google Sign-In options', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _CurrentUserRepository();
    final cubit = AuthCubit(
      authRepository: repository,
      fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => BlocProvider.value(
          value: cubit,
          child: const MaterialApp(home: LoginScreen()),
        ),
      ),
    );
    await tester.pump();
    expect(find.text(AppStringsCatalog01.email), findsWidgets);
    expect(find.text(AppStringsCatalog05.loginWithGoogle), findsOneWidget);
    expect(find.text(AppStringsCatalog09.whatsapp), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('email OTP option disappears after the server returns 403', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _CurrentUserRepository()
      ..otpFailure = const AuthFailure('Unavailable', statusCode: 403);
    final cubit = AuthCubit(
      authRepository: repository,
      fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => BlocProvider.value(
          value: cubit,
          child: const MaterialApp(home: LoginScreen()),
        ),
      ),
    );
    await tester.pump();

    await cubit.requestOtp(const AuthChallenge.email('demo@example.com'));
    await tester.pump();

    expect(find.text(AppStringsCatalog05.loginWithGoogle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    '429 starts an OTP cooldown and prevents an immediate second request',
    () async {
      final repository = _CurrentUserRepository()
        ..otpFailure = const AuthFailure(
          'Wait',
          statusCode: 429,
          retryAfterSeconds: 45,
        );
      final cubit = AuthCubit(
        authRepository: repository,
        fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
      );
      addTearDown(cubit.close);
      const challenge = AuthChallenge.email('demo@example.com');
      await cubit.requestOtp(challenge);
      expect((cubit.state as AuthError).retryAfterSeconds, 45);
      await cubit.requestOtp(challenge);
      expect(repository.otpRequests, 1);
    },
  );

  test(
    'restoreSession syncs hasBusinessProfile from auth/me into preferences',
    () async {
      final repository = _CurrentUserRepository()..hasBusinessProfile = true;
      final cubit = AuthCubit(
        authRepository: repository,
        fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
      );

      final restored = await cubit.restoreSession();

      expect(restored, isTrue);
      expect(AppPreferences().hasBusinessProfile, isTrue);
      await cubit.close();
    },
  );

  test(
    'restoreSession preserves cached Google avatar when auth/me returns empty image',
    () async {
      const googlePhoto =
          'https://lh3.googleusercontent.com/a/restored-photo=s96-c';
      await AppPreferences().saveImage(googlePhoto);

      final repository = _CurrentUserRepository();
      final cubit = AuthCubit(
        authRepository: repository,
        fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
      );

      final restored = await cubit.restoreSession();

      expect(restored, isTrue);
      expect(AppPreferences().image, googlePhoto);
      expect(cubit.state, isA<Authenticated>());
      expect((cubit.state as Authenticated).user.image, googlePhoto);
      await cubit.close();
    },
  );

  test('Google 403 is exposed as an unavailable login method', () async {
    final repository = _CurrentUserRepository()
      ..googleFailure = const AuthFailure('Disabled', statusCode: 403);
    final cubit = AuthCubit(
      authRepository: repository,
      fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
    );
    addTearDown(cubit.close);
    await cubit.signInWithGoogle();
    expect((cubit.state as AuthError).unavailableGoogle, isTrue);
  });
}

class _CurrentUserRepository implements AuthRepository {
  int currentUserCalls = 0;
  Failure? otpFailure;
  Failure? googleFailure;
  int otpRequests = 0;
  bool hasBusinessProfile = false;

  @override
  Future<Either<Failure, UserModel>> getCurrentUser() async {
    currentUserCalls++;
    return Right(
      UserModel(
        email: 'demo@example.com',
        name: 'Demo',
        phone: '',
        role: 'client',
        token: 'saved-token',
        hasBusinessProfile: hasBusinessProfile,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> requestOtp(AuthChallenge challenge) async {
    otpRequests++;
    return Left(otpFailure ?? const AuthFailure('Unexpected OTP request'));
  }

  @override
  Future<Either<Failure, LoginResult>> verifyOtp(
    AuthChallenge challenge,
    String otp,
  ) => throw UnimplementedError();

  @override
  Future<Either<Failure, LoginResult>> signInWithGoogle() async =>
      Left(googleFailure ?? const AuthFailure('Unexpected Google request'));

  @override
  Future<Either<Failure, LoginResult>> signInWithApple() async =>
      Left(const AuthFailure('Unexpected Apple request'));

  @override
  Future<Either<Failure, void>> logout() => throw UnimplementedError();
}
