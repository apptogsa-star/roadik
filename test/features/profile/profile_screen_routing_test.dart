import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';
import 'package:roadik/features/profile/presentation/pages/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfileCubit extends Cubit<ProfileState> implements ProfileCubit {
  _FakeProfileCubit() : super(ProfileInitial());

  @override
  Future<void> loadProfile() async {}

  @override
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    Map<String, dynamic>? preferences,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildProfileApp() {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) {
      return BlocProvider<ProfileCubit>(
        create: (_) => _FakeProfileCubit(),
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          locale: const Locale('ar'),
          home: const ProfileScreen(),
          routes: {
            AppRoutes.reelPublish: (_) => const Scaffold(body: Text('LiveReelPublishMock')),
            AppRoutes.plansAndPricing: (_) => const Scaffold(body: Text('LiveBillingMock')),
            AppRoutes.planAndLimits: (_) => const Scaffold(body: Text('LiveBillingMock')),
            AppRoutes.createBusinessProfile: (_) => const Scaffold(body: Text('BusinessWriteMock')),
            AppRoutes.businessVerification: (_) => const Scaffold(body: Text('BusinessWriteMock')),
            AppRoutes.chatsList: (_) => const Scaffold(body: Text('ChatsListMock')),
            AppRoutes.businessManagement: (_) => const Scaffold(body: Text('BusinessManagementMock')),
            AppRoutes.leads: (_) => const Scaffold(body: Text('OwnerPortalLeadsMock')),
            AppRoutes.myReels: (_) => const Scaffold(body: Text('OwnerPortalReelsMock')),
            AppRoutes.merchantReports: (_) => const Scaffold(body: Text('OwnerPortalReportsMock')),
            AppRoutes.myServiceRequests: (_) => const Scaffold(body: Text('MyServiceRequestsMock')),
          },
        ),
      );
    },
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
    await AppPreferences().clearAuthSession();
    await AppPreferences().setLoggedIn(true);
    await AppPreferences().saveRole('merchant');
    await AppPreferences().saveHasBusinessProfile(true);
  });

  testWidgets('ProfileScreen exposes production actions and navigates to live routes', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildProfileApp());
    await tester.pumpAndSettle();

    // Verify Business Management Section & tile exist for merchants
    expect(find.text('إدارة النشاط التجاري'), findsNWidgets(2));

    // Verify Dashboard tile is present
    expect(find.text('لوحة التحكم'), findsOneWidget);

    // Verify redundant tiles are removed from profile screen
    expect(find.text('العملاء المحتملون'), findsNothing);
    expect(find.text('ريلاتي'), findsNothing);
    expect(find.text('الخطط'), findsNothing);

    // Verify that tapping Business Management routes to business management screen
    await tester.tap(find.text('إدارة النشاط التجاري').last);
    await tester.pumpAndSettle();
    expect(find.text('BusinessManagementMock'), findsOneWidget);
  });

  testWidgets('ProfileScreen displays individual start business banner and my reels for individual users', (
    WidgetTester tester,
  ) async {
    await AppPreferences().clearAuthSession();
    await AppPreferences().setLoggedIn(true);
    await AppPreferences().saveRole('client');
    await AppPreferences().saveHasBusinessProfile(false);

    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildProfileApp());
    await tester.pumpAndSettle();

    // Verify Start Business Banner exists for individual
    expect(find.text('ابدأ نشاطك التجاري على روديك'), findsOneWidget);
    expect(find.text('إنشاء الملف التجاري'), findsOneWidget);

    // Verify My Reels and Inquiries tiles exist for individual
    expect(find.text('ريلاتي'), findsOneWidget);
    expect(find.text('استفساراتي وطلباتي'), findsOneWidget);

    // Verify merchant dashboard tile is NOT shown for individual
    expect(find.text('لوحة التحكم'), findsNothing);

    // Verify clicking Start Business navigates to createBusinessProfile
    await tester.tap(find.text('إنشاء الملف التجاري'));
    await tester.pumpAndSettle();
    expect(find.text('BusinessWriteMock'), findsOneWidget);
  });
}
