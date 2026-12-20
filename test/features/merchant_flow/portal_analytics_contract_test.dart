import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:roadik/features/merchant_flow/presentation/pages/live_owner_portal_screen.dart';
import 'package:roadik/features/merchant_flow/presentation/widgets/owner_portal_channels_chart_card.dart';
import 'package:roadik/features/merchant_flow/presentation/widgets/owner_portal_funnel_chart_card.dart';
import 'package:roadik/features/merchant_flow/presentation/widgets/owner_portal_top_listings_card.dart';
import 'package:roadik/features/merchant_flow/presentation/widgets/owner_portal_trend_chart_card.dart';

class _AnalyticsApi extends OwnerPortalApi {
  _AnalyticsApi(this.analytics) : super(apiClient: ApiClient(dio: Dio()));

  final PortalAnalytics analytics;

  @override
  Future<Map<String, dynamic>> getDashboard() async => const {};

  @override
  Future<PortalAnalytics?> getAnalytics() async => analytics;
}

class _AnalyticsFailingApi extends OwnerPortalApi {
  _AnalyticsFailingApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<Map<String, dynamic>> getDashboard() async => const {
    'summary': {'total_views': 42},
  };

  @override
  Future<PortalAnalytics?> getAnalytics() async =>
      throw DioException(
        requestOptions: RequestOptions(path: 'business-portal/analytics'),
        response: Response(
          requestOptions: RequestOptions(path: 'business-portal/analytics'),
          statusCode: 404,
          data: {'status': false, 'message': 'Route not found'},
        ),
      );
}

void main() {
  test('analytics contract preserves gates and usage while hiding unavailable advanced', () {
    final analytics = PortalAnalytics.fromJson({
      'summary': {'total_views': 15},
      'advanced_available': true,
      'advanced': null,
      'gates': {'has_live_presence': true, 'has_advanced_dashboard': false},
      'usage': {'active_listings': 2, 'max_listings': 5},
    });

    expect(analytics.advanced, isNull);
    expect(analytics.gates['has_live_presence'], isTrue);
    expect(analytics.usage['active_listings'], 2);
    expect(analytics.canSuggestUpgrade, isTrue);
  });

  testWidgets('reports render known advanced metrics only when available', (tester) async {
    Future<void> pump(PortalAnalytics analytics) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: ThemeData(splashFactory: NoSplash.splashFactory),
            home: LiveOwnerPortalScreen(
              key: ValueKey(analytics),
              section: OwnerPortalSection.reports,
              portalApi: _AnalyticsApi(analytics),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(PortalAnalytics.fromJson({
      'summary': {'total_views': 15},
      'advanced_available': false,
      'advanced': {'lead_response_rate': 99},
      'gates': {'has_live_presence': true, 'has_advanced_dashboard': false},
      'usage': {'active_listings': 2, 'max_listings': 5},
    }));
    expect(find.byKey(const ValueKey('portal-advanced')), findsNothing);
    expect(find.byKey(const ValueKey('portal-upgrade')), findsOneWidget);

    await pump(PortalAnalytics.fromJson({
      'summary': {'total_views': 15},
      'advanced_available': true,
      'advanced': {'lead_response_rate': 28, 'published_listings': 3},
      'gates': {'has_live_presence': true, 'has_advanced_dashboard': true},
      'usage': {'active_listings': 2, 'max_listings': 5},
    }));
    expect(find.byKey(const ValueKey('portal-advanced')), findsOneWidget);
    expect(find.byKey(const ValueKey('portal-upgrade')), findsNothing);
  });

  testWidgets('reports still render dashboard when analytics endpoint fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          home: LiveOwnerPortalScreen(
            section: OwnerPortalSection.reports,
            portalApi: _AnalyticsFailingApi(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Route not found'), findsNothing);
    expect(find.byKey(const ValueKey('portal-retry')), findsNothing);
  });

  testWidgets(
    'reports render live trend views+leads chart, unlimited usage, rating strip, donut channels, funnel and top listings',
    (tester) async {
      final liveAnalytics = PortalAnalytics.fromJson({
        'summary': {
          'inbox_type': 'business',
          'leads': {'total': 1, 'open': 0, 'unread': 0},
          'reels': {'total': 2, 'published': 2, 'draft': 0, 'sold': 0},
        },
        'advanced_available': true,
        'advanced': {
          'period_days': 30,
          'total_listing_views': 57,
          'views_last_30_days': 14,
          'leads_last_30_days': 1,
          'total_likes': 3,
          'total_saves': 2,
          'lead_response_rate': 0,
          'lead_win_rate': 0,
          'reviews_avg': 5,
          'reviews_count': 1,
          'top_listings': [
            {
              'title': 'اختبار مسار خدمة فقط',
              'views': 38,
              'likes': 3,
              'saves': 2,
              'leads': 1,
            },
          ],
          'charts': {
            'trend': {
              'labels': ['10 نوفمبر', '11 نوفمبر', '12 نوفمبر'],
              'views': [2, 0, 5],
              'leads': [1, 0, 0],
            },
            'funnel': {
              'labels': ['مشاهدات الإعلان', 'الرسائل المستلمة'],
              'values': [14, 1],
            },
            'channels': {
              'labels': ['المحادثة'],
              'values': [1],
            },
            'pipeline': {'labels': [], 'values': []},
          },
        },
        'gates': {'has_live_presence': true, 'has_advanced_dashboard': true},
        'usage': {
          'active_listings': 1,
          'max_listings': null,
          'max_photos_per_listing': 10,
          'can_upload_videos': false,
        },
      });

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
              section: OwnerPortalSection.reports,
              portalApi: _AnalyticsApi(liveAnalytics),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('57'), findsOneWidget);
      expect(find.text('+14 في آخر 30 يوم'), findsOneWidget);
      expect(find.text('5.0'), findsOneWidget);
      expect(find.text('1 / غير محدود'), findsOneWidget);
      expect(find.byType(OwnerPortalTrendChartCard), findsOneWidget);
      expect(find.byType(OwnerPortalFunnelChartCard), findsOneWidget);
      expect(find.byType(OwnerPortalChannelsChartCard), findsOneWidget);
      expect(find.byType(OwnerPortalTopListingsCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
