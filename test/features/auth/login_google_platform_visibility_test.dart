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
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/auth/data/models/auth_challenge.dart';
import 'package:roadik/features/auth/data/models/login_success.dart';
import 'package:roadik/features/auth/data/models/user_model.dart';
import 'package:roadik/features/auth/domain/repositories/auth_repository.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/auth/presentation/pages/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAuthRepository implements AuthRepository {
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
  Future<Either<Failure, LoginResult>> signInWithApple() =>
      throw UnimplementedError();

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

  setUp(() {
    AppBootstrapService.instance.settings = const AppSettings(
      appName: 'Roadik',
      allowGuest: true,
      featureFlags: {'auth_google': true},
      raw: {},
      integrations: IntegrationsSettings(),
    );
  });

  testWidgets('hides Google Sign-In on iOS when iosClientId is empty', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    AppBootstrapService.instance.settings = const AppSettings(
      appName: 'Roadik',
      allowGuest: true,
      featureFlags: {'auth_google': true},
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
        authRepository: _StubAuthRepository(),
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
      expect(find.text(AppStringsCatalog05.loginWithGoogle), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('shows Google Sign-In on iOS when iosClientId is configured', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cubit = AuthCubit(
        authRepository: _StubAuthRepository(),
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
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('keeps Google Sign-In visible on Android when auth_google flag is true', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cubit = AuthCubit(
        authRepository: _StubAuthRepository(),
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
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
