import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:roadik/features/merchant_flow/presentation/pages/live_owner_portal_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakePortalApi extends OwnerPortalApi {
  FakePortalApi(
    this.reels, {
    this.leads = const [],
    this.prefix = 'seller-portal',
    this.dashboard = const {},
  }) : super(apiClient: ApiClient(dio: Dio()));
  final List<PortalReel> reels;
  final List<PortalLead> leads;
  final String prefix;
  final Map<String, dynamic> dashboard;
  bool fail = false;

  @override
  Future<String> get portalPrefix async => prefix;

  @override
  Future<Map<String, dynamic>> getDashboard() async => dashboard;

  @override
  Future<PortalPage<PortalReel>> getReels({
    int page = 1,
    String? status,
    String? type,
  }) async {
    if (fail) throw StateError('Unable to load reels');
    return PortalPage(items: reels, hasMore: false, page: page);
  }

  @override
  Future<PortalPage<PortalLead>> getLeads({
    int page = 1,
    String? status,
    String? source,
    String? channel,
  }) async {
    if (fail) throw StateError('Unable to load leads');
    return PortalPage(items: leads, hasMore: false, page: page);
  }
}

void main() {
  testWidgets('live reel actions follow server flags', (tester) async {
    final api = FakePortalApi(const [
      PortalReel(
        id: 'draft',
        title: 'Draft title',
        status: 'draft',
        canPublish: true,
        canMarkSold: false,
      ),
      PortalReel(
        id: 'published',
        title: 'Published title',
        status: 'published',
        canPublish: false,
        canMarkSold: true,
      ),
      PortalReel(
        id: 'general',
        title: 'General title',
        status: 'published',
        canPublish: false,
        canMarkSold: false,
      ),
    ]);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          home: LiveOwnerPortalScreen(
            section: OwnerPortalSection.reels,
            portalApi: api,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('portal-publish-draft')), findsOneWidget);
    expect(find.byKey(const ValueKey('portal-sold-published')), findsOneWidget);
    expect(find.byKey(const ValueKey('portal-sold-general')), findsNothing);
  });

  testWidgets('live portal shows retry after a failed read', (tester) async {
    final api = FakePortalApi(const [])..fail = true;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          home: LiveOwnerPortalScreen(
            section: OwnerPortalSection.reels,
            portalApi: api,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Unable to load reels'), findsOneWidget);
    api.fail = false;
    await tester.tap(find.byKey(const ValueKey('portal-retry')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unable to load reels'), findsNothing);
  });

  testWidgets('leads section renders customer name, badges and more filters', (tester) async {
    final api = FakePortalApi(const [], leads: [
      PortalLead(
        id: 'LED-001',
        channel: 'chat',
        status: 'won',
        customerName: 'أحمد محمود',
        message: 'هل السيارة ما زالت متاحة؟',
        isVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
      ),
    ]);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: LiveOwnerPortalScreen(
            section: OwnerPortalSection.leads,
            portalApi: api,
            embedded: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('أحمد محمود'), findsOneWidget);
    expect(find.text('هل السيارة ما زالت متاحة؟'), findsOneWidget);
    expect(find.text('تمت الصفقة'), findsNWidgets(2));
    expect(find.text('تمت المصادقة'), findsOneWidget);
    expect(find.text('المحادثة'), findsOneWidget);
    expect(find.text('مزيد من الفلاتر'), findsOneWidget);
    expect(find.text('منذ أسبوعين'), findsOneWidget);
    expect(find.text('الأشخاص الذين تواصلوا بشأن ريلاتك أو ملفك الشخصي.'), findsOneWidget);
  });

  testWidgets(
    'individual account (seller-portal) hides promotions & services filter, localizes general, and shows comments instead of leads',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      await AppPreferences.init();
      // Even if cached prefs had stale business flag, server seller-portal must win
      await AppPreferences().saveHasBusinessProfile(true);
      addTearDown(() => AppPreferences().saveHasBusinessProfile(false));

      final api = FakePortalApi(
        const [
          PortalReel(
            id: 'ind-general',
            slug: 'ind-general-slug',
            title: 'منشور عام فردي',
            status: 'published',
            publishKind: 'general',
            canPublish: false,
            canMarkSold: false,
            views: 35,
            likes: 8,
            comments: 5,
            inquiries: 2,
          ),
          PortalReel(
            id: 'ind-vehicle',
            slug: 'ind-vehicle-slug',
            title: 'سيارة مستعملة للبيع',
            status: 'published',
            publishKind: 'vehicle',
            canPublish: false,
            canMarkSold: true,
            views: null,
            canViewStats: false,
            likes: 12,
            inquiries: 3,
          ),
        ],
        prefix: 'seller-portal',
        dashboard: const {'inbox_type': 'seller'},
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(splashFactory: NoSplash.splashFactory),
            home: LiveOwnerPortalScreen(
              section: OwnerPortalSection.reels,
              portalApi: api,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Business promotions card & Services filter are hidden
      expect(find.byKey(const ValueKey('portal-promotions-card')), findsNothing);
      expect(find.text('الظهور والتعزيزات'), findsNothing);
      expect(find.textContaining('باقة الأعمال المضمّنة'), findsNothing);
      expect(find.text('الخدمات'), findsNothing);
      expect(find.text('أي نوع'), findsOneWidget);
      expect(find.text('المركبات'), findsOneWidget);

      // Publish kind badge is localized (no raw English 'general')
      expect(find.text('general'), findsNothing);
      expect(find.text('عام'), findsNWidgets(2)); // Type filter chip + reel badge
      expect(find.text('مركبات'), findsOneWidget);

      // Boost button is hidden even for vehicle listing on individual account
      expect(find.byKey(const ValueKey('portal-boost-ind-vehicle')), findsNothing);

      // Metrics always show الإعجابات & الرسائل, and locked views show مقفل (never 0)
      expect(find.text('الإعجابات'), findsNWidgets(2));
      expect(find.text('الرسائل'), findsNWidgets(2));
      expect(find.text('تعليق'), findsNothing);
      expect(
        find.byKey(const ValueKey('portal-reel-views-locked-ind-vehicle')),
        findsOneWidget,
      );
      expect(find.text('مقفل'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('portal-reel-leads-ind-vehicle')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'business account (business-portal) keeps promotions card, services filter, and leads metric',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      await AppPreferences.init();
      await AppPreferences().saveHasBusinessProfile(true);
      addTearDown(() => AppPreferences().saveHasBusinessProfile(false));

      final api = FakePortalApi(
        const [
          PortalReel(
            id: 'biz-service',
            slug: 'biz-service-slug',
            title: 'خدمة صيانة شاملة',
            status: 'published',
            publishKind: 'service',
            canPublish: false,
            canMarkSold: false,
            views: 210,
            likes: 19,
            comments: 4,
            inquiries: 6,
          ),
        ],
        prefix: 'business-portal',
        dashboard: const {'inbox_type': 'business'},
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(splashFactory: NoSplash.splashFactory),
            home: LiveOwnerPortalScreen(
              section: OwnerPortalSection.reels,
              portalApi: api,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('portal-promotions-card')),
        findsOneWidget,
      );
      expect(find.text('الظهور والتعزيزات'), findsOneWidget);
      expect(find.text('الخدمات'), findsOneWidget);
      expect(find.text('خدمات'), findsOneWidget);
      expect(find.text('الرسائل'), findsOneWidget);
      expect(find.text('210'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('مقفل'), findsNothing);
      expect(
        find.byKey(const ValueKey('portal-reel-leads-biz-service')),
        findsOneWidget,
      );
    },
  );
}
