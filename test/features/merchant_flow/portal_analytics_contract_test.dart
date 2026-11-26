import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:roadik/features/merchant_flow/presentation/pages/live_owner_portal_screen.dart';

class _AnalyticsApi extends OwnerPortalApi {
  _AnalyticsApi(this.analytics) : super(apiClient: ApiClient(dio: Dio()));

  final PortalAnalytics analytics;

  @override
  Future<Map<String, dynamic>> getDashboard() async => const {};

  @override
  Future<PortalAnalytics?> getAnalytics() async => analytics;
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
}
