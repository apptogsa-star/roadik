import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/merchant_flow/billing/billing_api.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:roadik/features/reels/authoring/live_reel_authoring_screen.dart';
import 'package:roadik/features/reels/authoring/reel_authoring_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBillingApi extends BillingApi {
  _FakeBillingApi({required this.subscription})
      : super(apiClient: ApiClient(dio: Dio()));

  final BillingSubscription subscription;

  @override
  Future<BillingSubscription> getSubscription() async => subscription;
}

class _FakeDiscoveryApi extends DiscoveryApi {
  _FakeDiscoveryApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<List<DiscoveryCategory>> getCategories({String? locale}) async => [];
}

class _FakeReelAuthoringApi extends ReelAuthoringApi {
  _FakeReelAuthoringApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<ManagedReel> getManage(String id) async =>
      ManagedReel.fromData({'id': id, 'caption': 'Existing reel', 'price': '500'});
}

class _FakeOwnerPortalApi extends OwnerPortalApi {
  _FakeOwnerPortalApi() : super(apiClient: ApiClient(dio: Dio()));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'mock-token'});
    SharedPreferences.setMockInitialValues({
      'is_logged_in': true,
      'token': 'mock-token',
    });
    await AppPreferences.init();
  });

  testWidgets(
      'LiveReelAuthoringScreen displays listing usage card matching web parity',
      (tester) async {
    final fakeSubscription = BillingSubscription.fromJson({
      'on_included_plan': true,
      'effective_plan': {
        'name': 'باقة الأعمال المضمّنة',
        'badge': 'مجاني',
      },
      'usage': {
        'listings_used': 1,
        'listings_limit': null,
      },
    });

    final fakeBilling = _FakeBillingApi(subscription: fakeSubscription);
    final fakeDiscovery = _FakeDiscoveryApi();
    final fakeAuthoring = _FakeReelAuthoringApi();
    final fakePortal = _FakeOwnerPortalApi();

    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    bool openedLimits = false;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routes: {
            AppRoutes.planAndLimits: (context) {
              openedLimits = true;
              return const Scaffold(body: Text('Plan & Limits'));
            },
          },
          home: LiveReelAuthoringScreen(
            billingApi: fakeBilling,
            discoveryApi: fakeDiscovery,
            api: fakeAuthoring,
            portalApi: fakePortal,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify card is rendered
    expect(find.byKey(const ValueKey('authoring-listing-usage-card')),
        findsOneWidget);

    // Verify usage text (1 / غير محدود)
    expect(find.text('1 / غير محدود'), findsOneWidget);

    // Verify badge text
    expect(find.text('مجاني · باقة الأعمال المضمّنة'), findsOneWidget);

    // Verify "عرض الحدود" button is present and tap navigates
    final viewLimitsBtn =
        find.byKey(const ValueKey('authoring-view-limits-btn'));
    expect(viewLimitsBtn, findsOneWidget);

    await tester.tap(viewLimitsBtn);
    await tester.pumpAndSettle();

    expect(openedLimits, isTrue);
  });

  testWidgets(
      'LiveReelAuthoringScreen does not display listing usage card when editing an existing reel',
      (tester) async {
    final fakeSubscription = BillingSubscription.fromJson({
      'on_included_plan': true,
      'effective_plan': {
        'name': 'باقة الأعمال المضمّنة',
        'badge': 'مجاني',
      },
      'usage': {
        'listings_used': 1,
        'listings_limit': null,
      },
    });

    final fakeBilling = _FakeBillingApi(subscription: fakeSubscription);
    final fakeDiscovery = _FakeDiscoveryApi();
    final fakeAuthoring = _FakeReelAuthoringApi();
    final fakePortal = _FakeOwnerPortalApi();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: LiveReelAuthoringScreen(
            reelId: 'reel-999',
            billingApi: fakeBilling,
            discoveryApi: fakeDiscovery,
            api: fakeAuthoring,
            portalApi: fakePortal,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify card is NOT rendered when editing
    expect(find.byKey(const ValueKey('authoring-listing-usage-card')),
        findsNothing);
  });
}
