import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/billing/billing_api.dart';
import 'package:roadik/features/merchant_flow/billing/billing_checkout_flow.dart';
import 'package:roadik/features/merchant_flow/billing/billing_manual_pay_screen.dart';
import 'package:roadik/features/merchant_flow/billing/billing_manual_pay_views.dart';
import 'package:roadik/features/merchant_flow/billing/live_billing_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home, {Locale locale = const Locale('ar'), bool dark = false}) {
  return MaterialApp(
    locale: locale,
    theme: dark ? ThemeData.dark() : ThemeData.light(),
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  );
}

BillingApi _fakeApi(
  Map<String, dynamic> Function(RequestOptions options) respond,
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  testWidgets(
    'BillingManualPayScreen walks Method -> Pay -> Review -> Approved and refreshes subscription',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final requests = <String>[];
      var stage = 'method';
      var pollHits = 0;

      final api = _fakeApi((options) {
        if (options.path == 'billing/manual/methods') {
          return {
            'gateway': 'manual',
            'methods': [
              {
                'type': 'vodafone_cash',
                'label': 'Vodafone Cash',
                'accounts': [
                  {
                    'id': 11,
                    'display_name': 'GoRoadik Vodafone',
                    'primary_value': '01001234567',
                    'secondary_value': null,
                    'deep_link': null,
                    'instructions': null,
                  },
                ],
              },
            ],
          };
        }
        if (options.path == 'billing/payments/123/manual/select-account') {
          stage = 'pay';
        }
        if (options.path == 'billing/payments/123/manual/receipt') {
          stage = 'review';
        }
        if (options.path == 'billing/payments/123/manual/status' &&
            stage == 'review') {
          pollHits++;
          if (pollHits >= 1) stage = 'approved';
        }
        if (options.path == 'billing/subscription') {
          return {
            'on_included_plan': false,
            'effective_plan': {'name': 'Pro plan'},
            'usage': {'active_listings': 1},
          };
        }
        return {
          'payment_id': 123,
          'flow': 'manual',
          'status': stage == 'approved' ? 'paid' : 'pending',
          'review_status': switch (stage) {
            'method' => 'awaiting_receipt',
            'pay' => 'awaiting_receipt',
            'review' => 'under_review',
            _ => 'approved',
          },
          'review_status_label': stage,
          'amount': {'cents': 50000, 'formatted': 'EGP 500.00'},
          'currency': 'EGP',
          'purchase_summary': 'Pro plan',
          'account': stage == 'method'
              ? null
              : {
                  'account_id': 11,
                  'type': 'vodafone_cash',
                  'display_name': 'GoRoadik Vodafone',
                  'primary_value': '01001234567',
                },
          'receipt_uploaded': stage == 'review' || stage == 'approved',
          'receipt_attempts_remaining': 2,
          'can_select_account': stage == 'method' || stage == 'pay',
          'can_upload_receipt': stage == 'pay',
        };
      }, requests);

      BillingCheckoutOutcome? poppedOutcome;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                poppedOutcome = await Navigator.of(context)
                    .push<BillingCheckoutOutcome>(
                      MaterialPageRoute(
                        builder: (_) => BillingManualPayScreen(
                          paymentId: 123,
                          api: api,
                          pollInterval: const Duration(milliseconds: 120),
                          pickReceiptImage: () async => PickedReceiptImage(
                            name: 'receipt.jpg',
                            bytes: Uint8List.fromList([1, 2, 3, 4]),
                            sizeBytes: 4,
                          ),
                        ),
                      ),
                    );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Stage 1: Method selection
      expect(find.text('EGP 500.00'), findsOneWidget);
      expect(find.byKey(const ValueKey('manual-method-vodafone_cash')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('manual-method-vodafone_cash')));
      await tester.pumpAndSettle();

      // Stage 2: Pay (copyable details + image-only receipt picker, no text fields)
      expect(find.text('01001234567'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const ValueKey('manual-copy-primary')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('manual-pick-receipt')));
      await tester.pumpAndSettle();
      expect(find.text('receipt.jpg'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('manual-submit-receipt')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      // Stage 3: Under review — strictly one progress indicator
      expect(find.byKey(const ValueKey('manual-under-review')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Polling transitions to Approved and refreshes GET /billing/subscription
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('manual-outcome-success')), findsOneWidget);
      expect(requests, contains('GET billing/subscription'));

      await tester.tap(find.byKey(const ValueKey('manual-done-cta')));
      await tester.pumpAndSettle();
      expect(poppedOutcome?.activated, isTrue);
      expect(poppedOutcome?.subscription?.effectivePlan?['name'], 'Pro plan');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'BillingManualPayScreen shows admin reject_reason and handles exhausted attempts cleanly on 320px dark screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final api = _fakeApi((_) => {
        'payment_id': 77,
        'flow': 'manual',
        'status': 'pending',
        'review_status': 'rejected',
        'review_status_label': 'Rejected',
        'amount': {'cents': 50000, 'formatted': 'EGP 500.00'},
        'currency': 'EGP',
        'purchase_summary': 'Pro plan',
        'reject_reason': 'الإيصال غير واضح',
        'account': {
          'account_id': 22,
          'type': 'bank_transfer',
          'display_name': 'GoRoadik Bank',
          'primary_value': '1234567890',
          'secondary_value': 'CIB',
        },
        'receipt_uploaded': true,
        'receipt_attempts_remaining': 0,
        'can_select_account': false,
        'can_upload_receipt': false,
      }, []);

      await tester.pumpWidget(
        _app(
          BillingManualPayScreen(paymentId: 77, api: api),
          dark: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('manual-reject-banner')), findsOneWidget);
      expect(find.text('الإيصال غير واضح'), findsOneWidget);
      expect(find.byKey(const ValueKey('manual-pick-receipt')), findsNothing);
      expect(find.byKey(const ValueKey('manual-new-checkout')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'LiveBillingScreen opens BillingManualPayScreen for flow=manual checkout and pending payment resume',
    (tester) async {
      final requests = <String>[];
      final api = _fakeApi((options) {
        if (options.path == 'billing/plans') {
          return {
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
                  {
                    'slug': 'pro',
                    'name': 'Pro',
                    'price_formatted': 'EGP 500.00',
                    'features': ['Unlimited listings'],
                  },
                ],
              },
            ],
          };
        }
        if (options.path == 'billing/checkout/plans/pro') {
          return {
            'payment_id': 99,
            'status': 'pending',
            'flow': 'manual',
            'review_status': 'awaiting_receipt',
            'amount': {'cents': 50000, 'formatted': 'EGP 500.00'},
            'currency': 'EGP',
            'checkout_url': null,
          };
        }
        if (options.path == 'billing/payments/99/manual/status') {
          return {
            'payment_id': 99,
            'flow': 'manual',
            'status': 'pending',
            'review_status': 'awaiting_receipt',
            'review_status_label': 'Awaiting receipt',
            'amount': {'cents': 50000, 'formatted': 'EGP 500.00'},
            'currency': 'EGP',
            'purchase_summary': 'Pro',
            'account': null,
            'receipt_uploaded': false,
            'can_select_account': true,
            'can_upload_receipt': false,
          };
        }
        if (options.path == 'billing/manual/methods') {
          return {'gateway': 'manual', 'methods': []};
        }
        return {
          'data': [
            {
              'id': 99,
              'status': 'pending',
              'flow': 'manual',
              'review_status': 'awaiting_receipt',
              'review_status_label': 'Awaiting receipt',
              'purchase_type': 'subscription',
              'amount_formatted': 'EGP 500.00',
              'plan': {'name': 'Pro'},
            },
          ],
          'current_page': 1,
          'last_page': 1,
        };
      }, requests);

      AppBootstrapService.instance.syncBillingConfig(
        const BillingPlatformConfig(
          enabled: true,
          payInAppAndroid: true,
          payInAppIos: true,
        ),
      );
      addTearDown(AppBootstrapService.instance.clearLiveBillingConfig);

      await tester.pumpWidget(
        _app(
          LiveBillingScreen(api: api, initialTab: LiveBillingTab.plans),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('billing-buy-pro')));
      await tester.pumpAndSettle();

      expect(find.byType(BillingManualPayScreen), findsOneWidget);
      expect(requests, contains('POST billing/checkout/plans/pro'));
      expect(requests, contains('GET billing/payments/99/manual/status'));
    },
  );
}
