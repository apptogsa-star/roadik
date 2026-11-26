import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/reels/data/saved_reels_api.dart';
import 'package:roadik/features/reels/presentation/pages/saved_reels_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });
  setUp(() async => AppPreferences().setLoggedIn(true));
  tearDown(() async => AppPreferences().setLoggedIn(false));

  testWidgets('empty and error saved states have different retry behavior', (tester) async {
    final dio = Dio();
    var fail = true;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.resolve(Response(requestOptions: options, data: fail
          ? {'status': false, 'message': 'Server unavailable', 'data': null}
          : {'status': true, 'data': [], 'meta': {'current_page': 1, 'last_page': 1}}));
    }));
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        home: SavedReelsScreen(
          api: SavedReelsApi(apiClient: ApiClient(dio: dio)),
        ),
      ),
    ));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Server unavailable'), findsOneWidget);
    expect(find.byKey(const ValueKey('saved-reels-error')), findsOneWidget);
    expect(find.byKey(const ValueKey('saved-reels-empty')), findsNothing);
    fail = false;
    await tester.tap(find.byKey(const ValueKey('saved-reels-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('saved-reels-empty')), findsOneWidget);
    expect(find.byKey(const ValueKey('saved-reels-error')), findsNothing);
  });

  testWidgets('unsave removes card only when server returns false', (tester) async {
    final dio = Dio();
    var saved = true;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.resolve(Response(requestOptions: options, data: options.method == 'GET'
          ? {'status': true, 'data': [
              {'slug': 'reel-1', 'caption': 'Blue car', 'seller_name': 'Mona', 'is_saved': true},
            ], 'meta': {'current_page': 1, 'last_page': 1}}
          : {'status': true, 'data': {'saved': saved}}));
    }));
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        home: SavedReelsScreen(
          api: SavedReelsApi(apiClient: ApiClient(dio: dio)),
        ),
      ),
    ));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Blue car'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('unsave-reel-1')));
    await tester.pumpAndSettle();
    expect(find.text('Blue car'), findsOneWidget);
    saved = false;
    await tester.tap(find.byKey(const ValueKey('unsave-reel-1')));
    await tester.pumpAndSettle();
    expect(find.text('Blue car'), findsNothing);
    expect(find.byKey(const ValueKey('saved-reels-empty')), findsOneWidget);
  });
}
