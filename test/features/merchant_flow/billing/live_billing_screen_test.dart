import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/billing/billing_api.dart';
import 'package:roadik/features/merchant_flow/billing/live_billing_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  BillingApi fakeApi(
    Map<String, dynamic> Function(RequestOptions) respond,
    List<String> requests,
  ) {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add('${options.method} ${options.path}');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'status': true, 'data': respond(options)},
            ),
          );
        },
      ),
    );
    return BillingApi(apiClient: ApiClient(dio: dio));
  }

  testWidgets('disabled billing shows unavailable state and no buy action', (
    tester,
  ) async {
    final requests = <String>[];
    final api = fakeApi(
      (_) => {
        'billing': {'enabled': false, 'test_mode': false},
        'sections': [
          {
            'title': 'Plans',
            'product_type': 'subscription',
            'plans': [
              {'slug': 'pro', 'name': 'Pro', 'price_formatted': 'EGP 100'},
            ],
          },
        ],
      },
      requests,
    );
    await tester.pumpWidget(_localizedApp(LiveBillingScreen(api: api)));
    await tester.pumpAndSettle();
    expect(find.text('Billing is coming soon'), findsOneWidget);
    expect(find.text('Pro'), findsNothing);
    expect(find.byKey(const ValueKey('billing-buy-pro')), findsNothing);
    expect(requests, ['GET billing/plans']);
  });

  testWidgets('plans render server features and suppress included plans', (
    tester,
  ) async {
    final api = fakeApi(
      (_) => {
        'billing': {'enabled': true, 'test_mode': false},
        'sections': [
          {
            'title': 'Subscriptions',
            'product_type': 'subscription',
            'plans': [
              {'slug': 'free', 'name': 'Free', 'is_included': true},
              {
                'slug': 'pro',
                'name': 'Pro',
                'price_formatted': 'EGP 100',
                'features': ['More listings', 'Video'],
              },
            ],
          },
        ],
      },
      [],
    );
    await tester.pumpWidget(_localizedApp(LiveBillingScreen(api: api)));
    await tester.pumpAndSettle();
    expect(find.text('Pro'), findsOneWidget);
    expect(find.text('More listings'), findsOneWidget);
    expect(find.text('Video'), findsOneWidget);
    expect(find.text('Free'), findsNothing);
    expect(find.byKey(const ValueKey('billing-buy-pro')), findsOneWidget);
  });

  testWidgets(
    'malformed billing response offers retry instead of empty state',
    (tester) async {
      final api = fakeApi((_) => {'unexpected': 1}, []);
      await tester.pumpWidget(_localizedApp(LiveBillingScreen(api: api)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('billing-retry')), findsOneWidget);
      expect(find.text('Billing is coming soon'), findsNothing);
    },
  );

  testWidgets('subscription and payments tabs show server data', (
    tester,
  ) async {
    final api = fakeApi((options) {
      if (options.path == 'billing/plans') {
        return {
          'billing': {'enabled': true},
          'sections': [],
        };
      }
      if (options.path == 'billing/subscription') {
        return {
          'on_included_plan': true,
          'effective_plan': {'name': 'Starter'},
          'usage': {'active_listings': 2},
          'listing_boosts': {
            'slots': {'used': 0, 'limit': 1},
          },
        };
      }
      return {
        'data': [
          {
            'status': 'paid',
            'purchase_type': 'account_boost',
            'amount_formatted': 'EGP 25',
            'plan': {'name': 'Spotlight'},
          },
        ],
        'current_page': 1,
        'last_page': 1,
      };
    }, []);
    await tester.pumpWidget(_localizedApp(LiveBillingScreen(api: api)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Subscription'));
    await tester.pumpAndSettle();
    expect(find.text('Starter'), findsOneWidget);
    expect(find.text('Included plan'), findsOneWidget);
    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();
    expect(find.text('Spotlight'), findsOneWidget);
    expect(find.text('EGP 25'), findsOneWidget);
  });

  testWidgets('reel boost screen shows server purchase gate', (tester) async {
    final requests = <String>[];
    final api = fakeApi((options) {
      if (options.path == 'billing/reels/3/boost/plans') {
        return {
          'billing': {'enabled': true},
          'can_purchase': false,
          'message': 'No boost slots',
          'slots': {'at_limit': true},
          'plans': [
            {'slug': 'boost', 'name': 'Seven days'},
          ],
        };
      }
      return {
        'billing': {'enabled': true},
        'sections': [],
      };
    }, requests);
    await tester.pumpWidget(
      _localizedApp(LiveBillingScreen(api: api, reelId: '3')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reel boost'));
    await tester.pumpAndSettle();
    expect(find.text('No boost slots'), findsOneWidget);
    expect(find.byKey(const ValueKey('billing-buy-boost')), findsNothing);
    expect(requests, contains('GET billing/reels/3/boost/plans'));
  });
}

Widget _localizedApp(Widget home) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: const [Locale('en'), Locale('ar')],
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  theme: ThemeData(splashFactory: NoSplash.splashFactory),
  home: home,
);
