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

  testWidgets('shows Shimmer loading state and no CircularProgressIndicator', (tester) async {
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

    // Complete response to let pending timers drain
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

  testWidgets('create form presents server types and cities', (tester) async {
    final api = _api({
      'profile': null,
      'can_create': true,
      'create_options': {
        'business_types': [
          {'id': 4, 'name': 'Workshop'},
        ],
        'cities': [
          {'id': 8, 'name': 'Cairo'},
        ],
      },
    });
    await tester.pumpWidget(_localizedApp(BusinessWriteScreen(api: api)));
    await tester.pumpAndSettle();
    expect(find.text('Create Business Profile'), findsNWidgets(2));
    final optionFields = find.byType(DropdownButtonFormField<String>);
    expect(optionFields, findsNWidgets(2));
    await tester.tap(optionFields.at(0));
    await tester.pumpAndSettle();
    expect(find.text('Workshop'), findsOneWidget);
    await tester.tap(find.text('Workshop'));
    await tester.pumpAndSettle();
    await tester.tap(optionFields.at(1));
    await tester.pumpAndSettle();
    expect(find.text('Cairo'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('business-create-submit')),
      findsOneWidget,
    );
  });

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
    expect(find.text('Branches'), findsOneWidget);
    expect(find.text('Business Verification'), findsOneWidget);
  });

  testWidgets('web parity tabs switch smoothly between profile, branches, and verification', (tester) async {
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
    expect(find.text('Business Details'), findsNWidgets(2));
    expect(find.text('Branches'), findsOneWidget);
    expect(find.text('Business Verification'), findsOneWidget);

    // 2. Switch to Branches Tab
    await tester.tap(find.text('Branches'));
    await tester.pumpAndSettle();
    expect(find.text('Main Cairo Branch'), findsOneWidget);
    expect(find.text('Primary Branch'), findsOneWidget);
    expect(find.text('Add Branch'), findsOneWidget);

    // 3. Switch to Verification Tab
    await tester.tap(find.text('Business Verification'));
    await tester.pumpAndSettle();
    expect(find.text('Commercial Register'), findsOneWidget);
    expect(find.text('حالة توثيق النشاط التجاري'), findsOneWidget);
  });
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
