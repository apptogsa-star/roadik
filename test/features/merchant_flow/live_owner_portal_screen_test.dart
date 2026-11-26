import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:roadik/features/merchant_flow/presentation/pages/live_owner_portal_screen.dart';

class FakePortalApi extends OwnerPortalApi {
  FakePortalApi(this.reels, {this.leads = const []}) : super(apiClient: ApiClient(dio: Dio()));
  final List<PortalReel> reels;
  final List<PortalLead> leads;
  bool fail = false;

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
}
