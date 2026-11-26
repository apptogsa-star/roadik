import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/chat/data/seller_api.dart';
import 'package:roadik/features/chat/presentation/pages/live_seller_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  testWidgets('seller screen shows live identity, phone and reel', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.resolve(Response(requestOptions: options, data: {
        'status': true,
        'data': {'seller': {
          'public_id': 'seller-42', 'name': 'Mona from server', 'city': 'Cairo',
          'contact': {'has_phone': true, 'phone_url': 'tel:+201234567890'},
          'reels': [{'slug': 'reel-1', 'caption': 'Blue car'}],
        }},
      }));
    }));
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(home: LiveSellerProfileScreen(
        publicId: 'seller-42', name: 'Old reel name',
        sellerApi: SellerApi(apiClient: ApiClient(dio: dio)),
      )),
    ));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Mona from server'), findsWidgets);
    expect(find.text('Blue car'), findsOneWidget);
    expect(find.byKey(const ValueKey('live-seller-phone')), findsOneWidget);
    expect(find.byKey(const ValueKey('live-seller-chat')), findsOneWidget);
  });

  testWidgets('business redirect replaces seller route before contact', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.resolve(Response(requestOptions: options, data: {
        'status': true,
        'data': {'redirect': {'type': 'business', 'slug': 'auto-care'}},
      }));
    }));
    String? destination;
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(
        home: LiveSellerProfileScreen(
          publicId: 'seller-42', name: 'Mona',
          sellerApi: SellerApi(apiClient: ApiClient(dio: dio)),
        ),
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.sellerProfile) {
            destination = (settings.arguments as Map)['business_slug'] as String?;
            return MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Business route')));
          }
          return null;
        },
      ),
    ));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(destination, 'auto-care');
    expect(find.text('Business route'), findsOneWidget);
    expect(find.byKey(const ValueKey('live-seller-chat')), findsNothing);
  });
}
