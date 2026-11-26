import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';
import 'package:roadik/features/explore/presentation/pages/live_business_profile_screen.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBusinessApi extends BusinessDetailApi {
  _FakeBusinessApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<BusinessDetail> getBusiness(
    String slug, {
    required String locale,
  }) async => const BusinessDetail(
    slug: 'live-care',
    name: 'Live Auto Care',
    verified: false,
    showFollow: false,
    canFollow: false,
    isFollowing: false,
    canReview: false,
    hasReview: false,
    requiresLead: true,
    hasQualifyingLead: false,
    reels: [],
    reviews: [],
    branches: [],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });
  testWidgets(
    'live business does not show a demo call, follow or review form',
    (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            home: LiveBusinessProfileScreen(
              slug: 'live-care',
              businessApi: _FakeBusinessApi(),
              feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Live Auto Care'), findsWidgets);
      expect(find.byKey(const ValueKey('live-business-phone')), findsNothing);
      expect(find.text('كتابة تقييم'), findsNothing);
    },
  );
}
