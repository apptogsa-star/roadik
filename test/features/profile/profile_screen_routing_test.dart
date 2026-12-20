import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/auth/data/models/user_model.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer_footer.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';
import 'package:roadik/features/profile/presentation/pages/edit_profile_screen.dart';
import 'package:roadik/features/profile/presentation/pages/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfileCubit extends Cubit<ProfileState> implements ProfileCubit {
  _FakeProfileCubit([ProfileState? initial]) : super(initial ?? ProfileInitial());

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
  void resetSession() => emit(ProfileInitial());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildProfileApp({
  Widget? home,
  Locale locale = const Locale('ar'),
  ProfileState? initialState,
}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) {
      return BlocProvider<ProfileCubit>(
        create: (_) => _FakeProfileCubit(initialState),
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
          locale: locale,
          home: home ?? const ProfileScreen(),
          routes: {
            AppRoutes.login: (_) => const Scaffold(body: Text('LoginMock')),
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

  testWidgets(
    'ProfileScreen shows unclipped edit profile button on narrow screen and supports logout',
    (WidgetTester tester) async {
      await AppPreferences().saveToken('token_abc');
      await AppPreferences().setLoggedIn(true);

      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildProfileApp());
      await tester.pumpAndSettle();

      // Edit Profile button sits on its own full-width row without horizontal squeeze/clipping
      final editFinder = find.text('تعديل الملف الشخصي');
      expect(editFinder, findsOneWidget);
      final editBox = tester.renderObject<RenderBox>(editFinder);
      expect(editBox.size.width, greaterThan(90));
      expect(tester.takeException(), isNull);

      // Logout & Delete My Account tiles are both visible in profile
      final logoutFinder = find.text('تسجيل الخروج');
      final deleteFinder = find.text('حذف حسابي');
      await tester.scrollUntilVisible(deleteFinder, 200);
      expect(logoutFinder, findsOneWidget);
      expect(deleteFinder, findsOneWidget);
      expect(
        tester.getTopLeft(deleteFinder).dy,
        greaterThan(tester.getTopLeft(logoutFinder).dy),
      );

      // Confirm logout clears session and routes to LoginScreen
      await tester.tap(logoutFinder);
      await tester.pumpAndSettle();
      expect(find.text('هل أنت متأكد من تسجيل الخروج؟'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الخروج'));
      await tester.pumpAndSettle();

      expect(find.text('LoginMock'), findsOneWidget);
      expect(AppPreferences().isLoggedIn, isFalse);
      expect(AppPreferences().token, isNull);
    },
  );

  testWidgets(
    'ProfileScreen Delete My Account clears token and caches then routes to LoginScreen',
    (WidgetTester tester) async {
      await AppPreferences().saveToken('token_delete_me');
      await AppPreferences().saveGuestToken('guest_123');
      await AppPreferences().setString('cached_home_payload', '{"sections":[]}');
      await AppPreferences().setString('fcm_device_token', 'fcm_123');
      await AppPreferences().setLoggedIn(true);

      await tester.pumpWidget(_buildProfileApp());
      await tester.pumpAndSettle();

      final deleteFinder = find.text('حذف حسابي');
      await tester.scrollUntilVisible(deleteFinder, 300);
      await tester.ensureVisible(deleteFinder);
      await tester.pumpAndSettle();
      await tester.tap(deleteFinder);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'حذف حسابي'));
      await tester.pumpAndSettle();

      expect(find.text('LoginMock'), findsOneWidget);
      expect(AppPreferences().isLoggedIn, isFalse);
      expect(AppPreferences().token, isNull);
      expect(AppPreferences().guestToken, isNull);
      expect(AppPreferences().getString('cached_home_payload'), isNull);
      expect(AppPreferences().getString('fcm_device_token'), isNull);
    },
  );

  testWidgets(
    'RoadikDrawerFooter logout works cleanly even after closing Drawer',
    (WidgetTester tester) async {
      await AppPreferences().saveToken('token_drawer');
      await AppPreferences().setLoggedIn(true);

      final scaffoldKey = GlobalKey<ScaffoldState>();
      await tester.pumpWidget(
        _buildProfileApp(
          home: Builder(
            builder: (context) => Scaffold(
              key: scaffoldKey,
              drawer: Drawer(
                child: Column(
                  children: [
                    const Spacer(),
                    RoadikDrawerFooter(colors: AppColors.of(context)),
                  ],
                ),
              ),
              body: ElevatedButton(
                onPressed: () => scaffoldKey.currentState?.openDrawer(),
                child: const Text('OpenDrawer'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenDrawer'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('تسجيل الخروج'));
      await tester.pumpAndSettle();
      expect(find.text('هل أنت متأكد من تسجيل الخروج؟'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الخروج'));
      await tester.pumpAndSettle();

      expect(find.text('LoginMock'), findsOneWidget);
      expect(AppPreferences().isLoggedIn, isFalse);
      expect(AppPreferences().token, isNull);
    },
  );

  testWidgets(
    'ProfileScreen renders all sections in English without untranslated Arabic labels',
    (WidgetTester tester) async {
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

      await tester.pumpWidget(_buildProfileApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      expect(find.text('Start Your Business on Roadik'), findsOneWidget);
      expect(find.text('Partner'), findsOneWidget);
      expect(find.text('Create Business Profile'), findsOneWidget);
      expect(find.text('Activity & Content'), findsOneWidget);
      expect(find.text('My Inquiries & Requests'), findsOneWidget);
      expect(find.text('Plan & Limits'), findsOneWidget);
      expect(find.text('Help & Support'), findsOneWidget);

      expect(find.text('النشاط والمحتوى'), findsNothing);
      expect(find.text('استفساراتي وطلباتي'), findsNothing);
      expect(find.text('الخطة والحدود'), findsNothing);
      expect(find.text('ابدأ نشاطك التجاري على روديك'), findsNothing);
    },
  );

  testWidgets(
    'ProfileScreen renders Business Account badge and merchant menu in English',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildProfileApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      expect(find.text('Business Account'), findsOneWidget);
      expect(find.text('Business Management'), findsNWidgets(2));
      expect(find.text('Dashboard'), findsOneWidget);
      final deleteAcc = find.text('Delete My Account');
      await tester.scrollUntilVisible(deleteAcc, 200);
      expect(deleteAcc, findsOneWidget);
      expect(find.text('حساب نشاط تجاري'), findsNothing);
      expect(find.text('نشاط تجاري موثق'), findsNothing);
    },
  );

  testWidgets(
    'EditProfileScreen translates card labels, validator, hints, dropdowns, and interest chips in English',
    (WidgetTester tester) async {
      await AppPreferences().setLoggedIn(true);
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final loaded = ProfileLoaded(
        user: UserModel(
          name: '',
          email: 'user@example.com',
          phone: '01000000000',
          role: 'client',
          preferences: const {
            'city': 'القاهرة',
            'vehicle_make': 'تويوتا',
            'vehicle_model': 'كورولا',
            'interests': ['صيانة دورية'],
          },
        ),
      );

      await tester.pumpWidget(
        _buildProfileApp(
          locale: const Locale('en'),
          initialState: loaded,
          home: const EditProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Personal Account'), findsOneWidget);
      expect(find.text('Cairo'), findsOneWidget);
      expect(find.text('Toyota'), findsOneWidget);
      expect(find.text('Corolla'), findsOneWidget);
      expect(find.text('Periodic Maintenance'), findsOneWidget);

      expect(find.text('حساب أفراد'), findsNothing);
      expect(find.text('القاهرة'), findsNothing);
      expect(find.text('تويوتا'), findsNothing);
      expect(find.text('كورولا'), findsNothing);
      expect(find.text('صيانة دورية'), findsNothing);

      final saveButton = find.text('Save Changes');
      await tester.scrollUntilVisible(
        saveButton,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Personal Account'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('This field is required'), findsOneWidget);
      expect(find.text('هذا الحقل مطلوب'), findsNothing);
    },
  );
}
