import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/explore/presentation/pages/following_businesses_screen.dart';

class FakeFollowingApi extends BusinessDetailApi {
  FakeFollowingApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<FollowingBusinessPage> getFollowing({int page = 1}) async =>
      const FollowingBusinessPage(
        items: [
          BusinessSummary(
            slug: 'auto-care',
            name: 'Auto Care',
            businessType: 'service',
            city: 'Cairo',
            verified: false,
            reviewsAverage: null,
            reviewsCount: 0,
          ),
        ],
        page: 1,
        hasMore: false,
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'is_logged_in': true});
    FlutterSecureStorage.setMockInitialValues({'token': 'test-token'});
    await AppPreferences.init();
  });

  testWidgets('following list shows live business and city', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          home: FollowingBusinessesScreen(api: FakeFollowingApi()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Auto Care'), findsOneWidget);
    expect(find.text('Cairo'), findsOneWidget);
  });
}
