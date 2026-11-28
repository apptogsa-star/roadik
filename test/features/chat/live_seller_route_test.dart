import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/injection_container.dart';

void main() {
  testWidgets(
    'live C2C seller route does not invent business services or reviews',
    (tester) async {
      await sl.reset();
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {
                  'seller': {
                    'public_id': 'seller-42',
                    'name': 'Mona',
                    'reels': [],
                    'contact': {'has_phone': false},
                  },
                },
              },
            ),
          ),
        ),
      );
      sl.registerSingleton<ApiClient>(ApiClient(dio: dio));
      addTearDown(sl.reset);

      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            theme: ThemeData(splashFactory: NoSplash.splashFactory),
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.sellerProfile,
                    arguments: {'public_id': 'seller-42', 'name': 'Mona'},
                  ),
                  child: const Text('Open seller'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open seller'));
      await tester.pumpAndSettle();

      expect(find.text('Mona'), findsWidgets);
      expect(find.text(AppStringsCatalog07.availableServices), findsNothing);
      expect(find.text(AppStringsCatalog07.ratingsAndReviews), findsNothing);
      expect(find.text(AppStringsCatalog01.callAction), findsNothing);
      expect(find.text(AppStringsCatalog07.message), findsOneWidget);
    },
  );
}
