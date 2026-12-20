import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';
import 'package:roadik/features/explore/presentation/pages/live_business_profile_screen.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_api.dart';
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

class _Fake404BusinessApi extends BusinessDetailApi {
  _Fake404BusinessApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<BusinessDetail> getBusiness(
    String slug, {
    required String locale,
  }) async => throw DioException(
    requestOptions: RequestOptions(path: 'businesses/$slug'),
    response: Response(
      requestOptions: RequestOptions(path: 'businesses/$slug'),
      statusCode: 404,
      data: {'status': false, 'message': 'Route not found'},
    ),
  );
}

class _FakeDraftWriteApi extends BusinessWriteApi {
  _FakeDraftWriteApi({this.fieldsOverride})
    : super(apiClient: ApiClient(dio: Dio()));

  final Map<String, dynamic>? fieldsOverride;

  @override
  Future<BusinessProfileState> getProfile() async => BusinessProfileState(
    profile: BusinessProfile(
      id: '25',
      name: 'My Garage',
      status: 'draft',
      fields: fieldsOverride ??
          const {'id': 25, 'name': 'My Garage', 'slug': 'my-garage', 'status': 'draft'},
      actions: const {},
    ),
    canCreate: false,
    businessTypes: const [],
    cities: const [],
    userHasBusinessProfile: true,
    actions: const {},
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

  testWidgets(
    'unpublished own business 404 shows friendly Arabic guidance instead of raw Route not found',
    (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: LiveBusinessProfileScreen(
              businessApi: _Fake404BusinessApi(),
              writeApi: _FakeDraftWriteApi(),
              feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Route not found'), findsNothing);
      expect(
        find.textContaining('ملف النشاط التجاري غير منشور للعامة بعد'),
        findsOneWidget,
      );
      expect(find.text('إعادة المحاولة'), findsNothing);
    },
  );

  testWidgets(
    'unpublished draft needing verification asks to upload verification docs without Retry',
    (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: LiveBusinessProfileScreen(
              businessApi: _Fake404BusinessApi(),
              writeApi: _FakeDraftWriteApi(
                fieldsOverride: const {
                  'id': 35,
                  'name': 'اغ',
                  'slug': 'agh',
                  'status': 'draft',
                  'can_publish_profile': false,
                  'can_upload_verification_documents': true,
                },
              ),
              feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('ارفع مستندات التوثيق المطلوبة أولًا'),
        findsOneWidget,
      );
      expect(find.text('الانتقال إلى التوثيق'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsNothing);
    },
  );

  testWidgets(
    'hides report 3-dot menu when viewing own published business profile, shows for others',
    (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            home: LiveBusinessProfileScreen(
              slug: 'live-care',
              isOwnBusiness: true,
              businessApi: _FakeBusinessApi(),
              feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Live Auto Care'), findsWidgets);
      expect(find.byKey(const ValueKey('business-more-actions')), findsNothing);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            home: LiveBusinessProfileScreen(
              slug: 'live-care',
              isOwnBusiness: false,
              businessApi: _FakeBusinessApi(),
              feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('business-more-actions')), findsOneWidget);
    },
  );
}
