import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_api.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  testWidgets('shows Shimmer loading state and no CircularProgressIndicator', (
    tester,
  ) async {
    final completer = Completer<Response>();
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) async {
          final resp = await completer.future;
          handler.resolve(resp);
        },
      ),
    );
    final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
    await tester.pumpWidget(_localizedApp(BusinessWriteScreen(api: api)));
    await tester.pump();
    expect(find.byType(Shimmer), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    completer.complete(
      Response(
        requestOptions: RequestOptions(path: ''),
        statusCode: 200,
        data: {
          'status': true,
          'data': {
            'profile': null,
            'can_create': true,
            'create_options': {'business_types': [], 'cities': []},
          },
        },
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets(
    'create stepper guides through 4 web-parity steps with groups, regions, alerts, and review',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Map<String, dynamic>? submittedPayload;
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            if (request.method == 'POST' && request.path.endsWith('/profile')) {
              submittedPayload = Map<String, dynamic>.from(request.data as Map);
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 201,
                  data: {
                    'status': true,
                    'data': {
                      'profile': {
                        'id': 99,
                        'name': 'Cairo Motors',
                        'status': 'draft',
                      },
                      'user': {'has_business_profile': true},
                    },
                  },
                ),
              );
              return;
            }
            if (request.path.endsWith('/geocode')) {
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {
                    'status': true,
                    'data': {'latitude': 30.06, 'longitude': 31.34},
                  },
                ),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'status': true,
                  'data': {
                    'profile': submittedPayload != null
                        ? {
                            'id': 99,
                            'name': 'Cairo Motors',
                            'status': 'draft',
                          }
                        : null,
                    'can_create': submittedPayload == null,
                    'user': {
                      'has_business_profile': submittedPayload != null,
                      'email': 'merchant@example.com',
                    },
                    'create_options': {
                      'business_type_groups': [
                        {
                          'id': 1,
                          'slug': 'vehicles',
                          'name': 'Dealerships & Cars',
                          'description': 'Showrooms & sales',
                          'children': [
                            {
                              'id': 4,
                              'slug': 'car-dealership',
                              'name': 'Car dealership',
                              'description': 'New and used cars',
                              'type': 'vehicle',
                            },
                          ],
                        },
                      ],
                      'governorates': [
                        {'id': 1, 'name': 'Cairo'},
                      ],
                      'cities': {
                        '1': [
                          {'id': 8, 'slug': 'nasr-city', 'name': 'Nasr City'},
                        ],
                      },
                    },
                  },
                },
              ),
            );
          },
        ),
      );

      final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
      await tester.pumpWidget(_localizedApp(BusinessWriteScreen(api: api)));
      await tester.pumpAndSettle();

      // Step 1: Type
      expect(find.text('1 / 4'), findsOneWidget);
      expect(find.text('Dealerships & Cars'), findsOneWidget);
      expect(find.byKey(const ValueKey('business-tagline-input')), findsNothing);

      // Select group -> reveals sub-type
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-group-1')),
      );
      await tester.tap(find.byKey(const ValueKey('business-group-1')));
      await tester.pumpAndSettle();
      expect(find.text('Car dealership'), findsOneWidget);

      // Select sub-type -> reveals specialty tagline
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-type-child-4')),
      );
      await tester.tap(find.byKey(const ValueKey('business-type-child-4')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-tagline-input')),
      );
      expect(
        find.byKey(const ValueKey('business-tagline-input')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('business-tagline-input')),
        'Automatic sedans',
      );

      // Next -> Step 2
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-stepper-next')),
      );
      await tester.tap(find.byKey(const ValueKey('business-stepper-next')));
      await tester.pumpAndSettle();
      expect(find.text('2 / 4'), findsOneWidget);

      // Enter Business Name -> Next -> Step 3
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-name-input')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('business-name-input')),
        'Cairo Motors',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-stepper-next')),
      );
      await tester.tap(find.byKey(const ValueKey('business-stepper-next')));
      await tester.pumpAndSettle();
      expect(find.text('3 / 4'), findsOneWidget);

      // Select Governorate -> District
      final govDropdown = find.byKey(
        const ValueKey('business-governorate-dropdown'),
      );
      await tester.ensureVisible(govDropdown);
      await tester.tap(govDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(InkWell, 'Cairo'));
      await tester.pumpAndSettle();

      final cityDropdown = find.byKey(const ValueKey('business-city-dropdown'));
      await tester.ensureVisible(cityDropdown);
      await tester.tap(cityDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(InkWell, 'Nasr City'));
      await tester.pumpAndSettle();

      // Address + Geocode
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-address-input')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('business-address-input')),
        'Abbas El Akkad St',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-geocode-address')),
      );
      await tester.tap(find.byKey(const ValueKey('business-geocode-address')));
      await tester.pumpAndSettle();
      expect(find.text('30.06000, 31.34000'), findsOneWidget);

      // Phone + check email alert text & disabled WhatsApp alert
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-phone-input')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('business-phone-input')),
        '01099887766',
      );
      expect(
        find.byKey(const ValueKey('business-platform-contact-phone-input')),
        findsNothing,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-notify-whatsapp-switch')),
      );
      expect(
        find.text('Send a copy to merchant@example.com when something important happens.'),
        findsOneWidget,
      );
      expect(
        find.text('Add a phone number to your account to enable WhatsApp alerts.'),
        findsOneWidget,
      );

      // Next -> Step 4 (Brand & Review)
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-stepper-next')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('business-stepper-next')));
      await tester.pumpAndSettle();
      expect(find.text('4 / 4'), findsOneWidget);
      expect(find.text('Review before creating'), findsOneWidget);
      expect(find.text('Car dealership'), findsOneWidget);
      expect(find.text('Automatic sedans'), findsOneWidget);
      expect(find.text('Cairo Motors'), findsOneWidget);
      expect(find.text('Cairo · Nasr City'), findsOneWidget);

      // Submit (scroll down since transitioning to Step 4 scrolled back to top)
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-create-submit')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('business-create-submit')));
      await tester.pumpAndSettle();

      expect(submittedPayload, isNotNull);
      expect(submittedPayload!['name'], 'Cairo Motors');
      expect(submittedPayload!['tagline'], 'Automatic sedans');
      expect(submittedPayload!['business_type_id'], '4');
      expect(submittedPayload!['branch_city_id'], '8');
      expect(submittedPayload!['branch_phone'], '01099887766');
      expect(submittedPayload!['branch_phone_country_iso2'], 'EG');
      expect(submittedPayload!.containsKey('platform_contact_phone'), isFalse);
      expect(submittedPayload!['branch_latitude'], 30.06);
      expect(submittedPayload!['branch_longitude'], 31.34);
      expect(submittedPayload!['notify_leads_in_app'], isTrue);
      expect(submittedPayload!['notify_leads_email'], isTrue);
      expect(submittedPayload!['notify_leads_whatsapp'], isFalse);
    },
  );

  testWidgets('publish is shown only for server action', (tester) async {
    final api = _api({
      'profile': {
        'id': 9,
        'name': 'Workshop',
        'status': 'draft',
        'actions': {'can_publish': false},
      },
      'actions': {'can_publish': false},
    });
    await tester.pumpWidget(_localizedApp(BusinessWriteScreen(api: api)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('business-publish')), findsNothing);
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Branches'), findsOneWidget);
    expect(find.text('Verification'), findsOneWidget);
  });

  testWidgets(
    'web parity tabs switch smoothly between profile, branches, and verification',
    (tester) async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            final path = request.path;
            if (path.endsWith('branches')) {
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {
                    'status': true,
                    'data': {
                      'branches': [
                        {
                          'id': 'b1',
                          'name': 'Main Cairo Branch',
                          'is_primary': true,
                          'address': 'Nasr City',
                          'phone': '01000000000',
                        },
                      ],
                      'cities': [],
                    },
                  },
                ),
              );
            } else if (path.endsWith('verification')) {
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {
                    'status': true,
                    'data': {
                      'status': 'under_review',
                      'documents': [
                        {
                          'slug': 'cr',
                          'label': 'Commercial Register',
                          'status': 'pending',
                        },
                      ],
                      'can_upload': true,
                      'can_submit': false,
                    },
                  },
                ),
              );
            } else {
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {
                    'status': true,
                    'data': {
                      'profile': {
                        'id': 12,
                        'name': 'Roadik Motors QA',
                        'status': 'published',
                        'slug': 'roadik-motors-qa',
                      },
                      'actions': {'can_publish': false},
                    },
                  },
                ),
              );
            }
          },
        ),
      );
      final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
      await tester.pumpWidget(_localizedApp(BusinessWriteScreen(api: api)));
      await tester.pumpAndSettle();

      // 1. Verify Header & Profile Tab
      expect(find.text('Roadik Motors QA'), findsNWidgets(2));
      expect(find.text('Details'), findsOneWidget);
      expect(find.text('Business Details'), findsOneWidget);
      expect(find.text('Branches'), findsOneWidget);
      expect(find.text('Verification'), findsOneWidget);

      // 2. Switch to Branches Tab
      await tester.tap(find.text('Branches'));
      await tester.pumpAndSettle();
      expect(find.text('Main Cairo Branch'), findsOneWidget);
      expect(find.text('Primary Branch'), findsOneWidget);
      expect(find.text('Add Branch'), findsOneWidget);

      // 3. Switch to Verification Tab
      await tester.tap(find.text('Verification'));
      await tester.pumpAndSettle();
      expect(find.text('Commercial Register'), findsOneWidget);
      expect(find.text('Business Verification Status'), findsOneWidget);
      expect(find.text('Verification Documents'), findsOneWidget);
      expect(find.text('0 / 0'), findsNothing);
    },
  );

  testWidgets(
    'draft profile needing verification displays verification tab badge and next-step banner',
    (tester) async {
      final api = _api({
        'profile': {
          'id': 35,
          'name': 'اغ',
          'status': 'draft',
          'slug': 'agh',
          'verified': false,
          'can_publish_profile': false,
          'can_upload_verification_documents': true,
          'setup_phase': 'رفع مستندات التوثيق',
          'verification': {
            'status': null,
            'progress': {'required_count': 2, 'uploaded_count': 0, 'complete': false},
          },
        },
        'actions': {'can_publish': false},
      });
      await tester.pumpWidget(_localizedApp(BusinessWriteScreen(api: api)));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('tab-badge-2')), findsOneWidget);
      expect(find.text('0/2'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('business-next-setup-banner')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('go-to-verification-tab')), findsOneWidget);
    },
  );

  testWidgets(
    'edit profile hides platform_contact_phone and saves updates cleanly via PUT',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Map<String, dynamic>? updatedPayload;

      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            if (request.method == 'PUT' && request.path.endsWith('/profile')) {
              updatedPayload = Map<String, dynamic>.from(request.data as Map);
            }
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'status': true,
                  'data': {
                    'profile': {
                      'id': 35,
                      'name': 'Roadik Service Center',
                      'business_type': 'Tire & Battery Centers',
                      'description': 'Full service',
                      'platform_contact_phone': '201023817658',
                      'status': 'draft',
                      'slug': 'roadik-service',
                    },
                    'can_create': false,
                  },
                },
              ),
            );
          },
        ),
      );

      final api = BusinessWriteApi(apiClient: ApiClient(dio: dio));
      await tester.pumpWidget(_localizedApp(BusinessWriteScreen(api: api)));
      await tester.pumpAndSettle();

      expect(find.textContaining('Tire & Battery Centers'), findsWidgets);
      expect(find.textContaining('معرض سيارات'), findsNothing);
      expect(
        find.byKey(const ValueKey('business-platform-contact-phone-input')),
        findsNothing,
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-update-submit')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('business-update-submit')));
      await tester.pumpAndSettle();

      expect(updatedPayload, isNotNull);
      expect(updatedPayload!.containsKey('platform_contact_phone'), isFalse);
    },
  );

  testWidgets(
    'create stepper caches draft locally, restores active step on reopen, and clears on reset',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final api = _api({
        'profile': null,
        'can_create': true,
        'user': {
          'has_business_profile': false,
          'email': 'draft-owner@example.com',
        },
        'create_options': {
          'business_type_groups': [
            {
              'id': 1,
              'slug': 'vehicles',
              'name': 'Dealerships & Cars',
              'children': [
                {'id': 4, 'slug': 'car-dealership', 'name': 'Car dealership'},
              ],
            },
          ],
          'governorates': [
            {'id': 1, 'name': 'Cairo'},
          ],
          'cities': {
            '1': [
              {'id': 8, 'slug': 'nasr-city', 'name': 'Nasr City'},
            ],
          },
        },
      });

      await tester.pumpWidget(_localizedApp(BusinessWriteScreen(api: api)));
      await tester.pumpAndSettle();

      // Step 1 -> select group & subtype -> Next
      await tester.tap(find.byKey(const ValueKey('business-group-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-type-child-4')),
      );
      await tester.tap(find.byKey(const ValueKey('business-type-child-4')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-stepper-next')),
      );
      await tester.tap(find.byKey(const ValueKey('business-stepper-next')));
      await tester.pumpAndSettle();

      // Step 2 -> enter business name -> Next
      await tester.enterText(
        find.byKey(const ValueKey('business-name-input')),
        'Delta Auto Care',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-stepper-next')),
      );
      await tester.tap(find.byKey(const ValueKey('business-stepper-next')));
      await tester.pumpAndSettle();
      expect(find.text('3 / 4'), findsOneWidget);

      // Step 3 -> enter phone
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-phone-input')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('business-phone-input')),
        '01055554444',
      );

      // Simulate leaving the screen accidentally
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      // Reopen create business -> restores right on Step 3 with saved inputs
      await tester.pumpWidget(_localizedApp(BusinessWriteScreen(api: api)));
      await tester.pumpAndSettle();

      expect(find.text('3 / 4'), findsOneWidget);
      expect(find.byKey(const ValueKey('business-draft-reset')), findsOneWidget);
      final phoneField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('business-phone-input')),
      );
      expect(phoneField.controller!.text, '01055554444');

      // Tapping Start over resets back to Step 1 and hides banner
      await tester.ensureVisible(
        find.byKey(const ValueKey('business-draft-reset')),
      );
      await tester.tap(find.byKey(const ValueKey('business-draft-reset')));
      await tester.pumpAndSettle();

      expect(find.text('1 / 4'), findsOneWidget);
      expect(find.byKey(const ValueKey('business-draft-reset')), findsNothing);
    },
  );
}

Widget _localizedApp(Widget home) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder: (_, _) => MaterialApp(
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
  ),
);

BusinessWriteApi _api(Map<String, dynamic> response) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (request, handler) {
        handler.resolve(
          Response(
            requestOptions: request,
            statusCode: 200,
            data: {'status': true, 'data': response},
          ),
        );
      },
    ),
  );
  return BusinessWriteApi(apiClient: ApiClient(dio: dio));
}
