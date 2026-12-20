import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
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

  setUp(() {
    AppBootstrapService.instance.billingCheckoutEnabledOverride = true;
  });

  tearDown(() {
    AppBootstrapService.instance.billingCheckoutEnabledOverride = null;
    AppBootstrapService.instance.homePayload = null;
    AppBootstrapService.instance.clearLiveBillingConfig();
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
    await tester.pumpWidget(
      _localizedApp(
        LiveBillingScreen(api: api, initialTab: LiveBillingTab.plans),
      ),
    );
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
        'billing': {
          'enabled': true,
          'test_mode': false,
          'pay_in_app_android': true,
          'pay_in_app_ios': true,
        },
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
    await tester.pumpWidget(
      _localizedApp(
        LiveBillingScreen(api: api, initialTab: LiveBillingTab.plans),
      ),
    );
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
      await tester.pumpWidget(
      _localizedApp(
        LiveBillingScreen(api: api, initialTab: LiveBillingTab.plans),
      ),
    );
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
    await tester.pumpWidget(
      _localizedApp(
        LiveBillingScreen(api: api, initialTab: LiveBillingTab.plans),
      ),
    );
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

  testWidgets(
    'reel boost empty plans shows context card and switches to plans tab',
    (tester) async {
      final requests = <String>[];
      final api = fakeApi((options) {
        if (options.path == 'billing/reels/81/boost/plans') {
          return {
            'billing': {
          'enabled': true,
          'test_mode': false,
          'pay_in_app_android': true,
          'pay_in_app_ios': true,
        },
            'reel': {'id': 81, 'title': 'Service listing test'},
            'can_purchase': true,
            'slots': {'active': 0, 'max': 3, 'remaining': 3, 'at_limit': false},
            'active_boost': null,
            'plans': [],
          };
        }
        return {
          'billing': {
          'enabled': true,
          'test_mode': false,
          'pay_in_app_android': true,
          'pay_in_app_ios': true,
        },
          'account_context': {
            'headline': 'Plans for your service center',
            'subline': 'Subscription packages for service listings.',
            'account_label': 'Roadik QA Center',
            'is_commercial': true,
          },
          'sections': [],
        };
      }, requests);

      await tester.pumpWidget(
        _localizedApp(
          LiveBillingScreen(
            api: api,
            initialTab: LiveBillingTab.reelBoost,
            reelId: '81',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Service listing test'), findsOneWidget);
      expect(find.text('Available boost slots: 3 of 3'), findsOneWidget);
      expect(find.text('No boost plans for this listing'), findsOneWidget);
      expect(find.text('View Plans & Pricing'), findsOneWidget);

      await tester.tap(find.text('View Plans & Pricing'));
      await tester.pumpAndSettle();

      expect(requests, contains('GET billing/plans'));
      expect(find.text('Plans for your service center'), findsOneWidget);
      expect(find.text('Roadik QA Center'), findsOneWidget);
      expect(find.text('View Current Subscription'), findsOneWidget);
    },
  );

  test('home feature_flags.in_app_billing_checkout defaults to false and honors backend flag', () {
    AppBootstrapService.instance.billingCheckoutEnabledOverride = null;
    AppBootstrapService.instance.homePayload = null;
    expect(AppBootstrapService.instance.isInAppBillingCheckoutEnabled, isFalse);

    AppBootstrapService.instance.homePayload = HomePayload.fromJson({
      'data': {
        'schema_version': 1,
        'feature_flags': {'in_app_billing_checkout': true},
        'sections': const [],
      },
    });
    expect(AppBootstrapService.instance.isInAppBillingCheckoutEnabled, isTrue);

    AppBootstrapService.instance.homePayload = HomePayload.fromJson({
      'data': {
        'schema_version': 1,
        'feature_flags': {'in_app_billing_checkout': false},
        'sections': const [],
      },
    });
    expect(AppBootstrapService.instance.isInAppBillingCheckoutEnabled, isFalse);
  });

  testWidgets(
    'when in_app_billing_checkout is false, hides plans/boost tabs and manual pay actions',
    (tester) async {
      AppBootstrapService.instance.billingCheckoutEnabledOverride = null;
      AppBootstrapService.instance.homePayload = HomePayload.fromJson({
        'data': {
          'schema_version': 1,
          'feature_flags': {'in_app_billing_checkout': false},
          'sections': const [],
        },
      });
      final requests = <String>[];
      final api = fakeApi((options) {
        if (options.path == 'billing/subscription') {
          return {
            'on_included_plan': true,
            'effective_plan': {'name': 'Included Plan', 'badge': 'Included'},
            'usage': {'listings_used': 0, 'listings_limit': null},
          };
        }
        return {
          'items': [
            {
              'id': 55,
              'amount_formatted': '500 EGP',
              'status': 'pending',
              'payment_flow': 'manual',
              'review_status': 'awaiting_receipt',
            },
          ],
          'pagination': {'current_page': 1, 'last_page': 1},
        };
      }, requests);

      await tester.pumpWidget(
        _localizedApp(
          LiveBillingScreen(
            api: api,
            initialTab: LiveBillingTab.plans,
            reelId: '81',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Redirected from plans to subscription; never fetches billing/plans.
      expect(requests, ['GET billing/subscription']);
      expect(find.text('Plans'), findsNothing);
      expect(find.text('View Plans'), findsNothing);
      expect(find.text('Payment History'), findsOneWidget);

      // Payments tab stays read-only with no "Continue payment" manual-pay trigger.
      await tester.tap(find.text('Payments'));
      await tester.pumpAndSettle();
      expect(requests, contains('GET billing/payments'));
      expect(find.text('500 EGP'), findsOneWidget);
      expect(find.byKey(const ValueKey('billing-resume-manual-55')), findsNothing);
    },
  );

  test('home data.billing requires enabled == true AND pay_in_app_<platform> == true', () {
    AppBootstrapService.instance.billingCheckoutEnabledOverride = null;
    AppBootstrapService.instance.clearLiveBillingConfig();

    // Live payload shape: enabled=true, pay_in_app_ios=false, pay_in_app_android=false -> HIDDEN on both!
    final liveHidden = HomePayload.fromJson({
      'data': {
        'schema_version': 3,
        'billing': {
          'enabled': true,
          'test_mode': false,
          'currency': 'EGP',
          'pay_in_app_ios': false,
          'pay_in_app_android': false,
          'pay_web_url': 'https://www.goroadik.com/dashboard/billing/plans',
        },
        'sections': const [],
      },
    });
    AppBootstrapService.instance.homePayload = liveHidden;
    expect(liveHidden.billing?.enabled, isTrue);
    expect(liveHidden.billing?.currency, 'EGP');
    expect(liveHidden.billing?.isAppMode(platform: TargetPlatform.android), isFalse);
    expect(liveHidden.billing?.isAppMode(platform: TargetPlatform.iOS), isFalse);
    expect(AppBootstrapService.instance.isInAppBillingCheckoutEnabled, isFalse);

    // enabled=false even if pay_in_app_android=true -> still HIDDEN!
    final disabledMaster = HomePayload.fromJson({
      'data': {
        'schema_version': 3,
        'billing': {
          'enabled': false,
          'test_mode': false,
          'currency': 'EGP',
          'pay_in_app_ios': true,
          'pay_in_app_android': true,
        },
        'sections': const [],
      },
    });
    AppBootstrapService.instance.homePayload = disabledMaster;
    expect(disabledMaster.billing?.isAppMode(platform: TargetPlatform.android), isFalse);
    expect(disabledMaster.billing?.isAppMode(platform: TargetPlatform.iOS), isFalse);
    expect(AppBootstrapService.instance.isInAppBillingCheckoutEnabled, isFalse);

    // enabled=true + pay_in_app_android=true + pay_in_app_ios=false -> Android ON, iOS OFF!
    final androidOnly = HomePayload.fromJson({
      'data': {
        'schema_version': 3,
        'billing': {
          'enabled': true,
          'test_mode': false,
          'currency': 'EGP',
          'pay_in_app_ios': false,
          'pay_in_app_android': true,
          'pay_web_url': 'https://www.goroadik.com/dashboard/billing/plans',
        },
        'sections': const [],
      },
    });
    AppBootstrapService.instance.homePayload = androidOnly;
    expect(androidOnly.billing?.isAppMode(platform: TargetPlatform.android), isTrue);
    expect(androidOnly.billing?.isAppMode(platform: TargetPlatform.iOS), isFalse);
    expect(AppBootstrapService.instance.isInAppBillingCheckoutEnabled, isTrue);
  });

  testWidgets(
    'when enabled is true but pay_in_app_android is false, billing checkout stays hidden',
    (tester) async {
      AppBootstrapService.instance.billingCheckoutEnabledOverride = null;
      AppBootstrapService.instance.clearLiveBillingConfig();
      AppBootstrapService.instance.homePayload = HomePayload.fromJson({
        'data': {
          'schema_version': 3,
          'billing': {
            'enabled': true,
            'test_mode': false,
            'currency': 'EGP',
            'pay_in_app_ios': false,
            'pay_in_app_android': false,
            'pay_web_url': 'https://www.goroadik.com/dashboard/billing/plans',
          },
          'sections': const [],
        },
      });

      final requests = <String>[];
      final api = fakeApi(
        (_) => {
          'on_included_plan': true,
          'effective_plan': {'name': 'Included Plan', 'badge': 'Included'},
          'usage': {'listings_used': 0, 'listings_limit': null},
        },
        requests,
      );

      await tester.pumpWidget(
        _localizedApp(
          LiveBillingScreen(
            api: api,
            initialTab: LiveBillingTab.plans,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(requests, ['GET billing/subscription']);
      expect(find.text('Plans'), findsNothing);
      expect(find.text('View Plans'), findsNothing);
    },
  );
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
