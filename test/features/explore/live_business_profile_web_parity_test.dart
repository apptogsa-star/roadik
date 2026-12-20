import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';
import 'package:roadik/features/explore/presentation/pages/live_business_profile_screen.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Fake API with no-call, no-follow, no-review (original baseline) ───────
class _FakeMinimalApi extends BusinessDetailApi {
  _FakeMinimalApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<BusinessDetail> getBusiness(String slug,
          {required String locale}) async =>
      const BusinessDetail(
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

// ─── Fake API with full data (web parity) ──────────────────────────────────
class _FakeFullApi extends BusinessDetailApi {
  _FakeFullApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<BusinessDetail> getBusiness(String slug,
          {required String locale}) async =>
      BusinessDetail(
        slug: 'cairo-workshop',
        name: 'ورشة القاهرة للسيارات',
        verified: true,
        showFollow: true,
        canFollow: true,
        isFollowing: false,
        canReview: true,
        hasReview: false,
        requiresLead: false,
        hasQualifyingLead: true,
        phoneUrl: 'tel:+201000000000',
        tagline: 'ميكانيكا موثوقة وصيانة دورية في القاهرة الكبرى',
        city: 'القاهرة',
        businessType: 'ورشة صيانة',
        reviewsAverage: 5.0,
        reviewsCount: 1,
        followersCount: 130,
        description: 'ورشة متخصصة في ميكانيكا السيارات وصيانتها.',
        reels: [
          const FeedReel(
            slug: 'cairo-reel-1',
            caption: 'تغيير زيت وفلاتر',
            sellerName: 'ورشة القاهرة',
            isGeneral: false,
            isSold: false,
            isOwnReel: false,
            isContactable: true,
            hasContactOptions: true,
            offersInquiry: true,
            overlayCtaMode: 'chat',
            likesCount: 29,
            commentsCount: 0,
            isLiked: false,
            isSaved: false,
            showFollowProvider: false,
            canFollowProvider: false,
            isFollowingProvider: false,
            posterUrl: 'https://example.com/poster.jpg',
            videoUrl: 'https://example.com/video.mp4',
            viewsCount: 29,
          ),
        ],
        reviews: [
          const BusinessReview(
            id: 1,
            rating: 5,
            authorName: 'Sara Al-Mutairi',
            comment: 'خدمة ممتازة وسريعة.',
            createdAt: '2026-08-02T09:33:00Z',
          ),
        ],
        branches: [
          const BusinessBranch(
            name: 'Heliopolis Express',
            city: 'مصر الجديدة',
            address: 'El Merghany Street',
            latitude: 30.101631,
            longitude: 31.331734,
          ),
        ],
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  // ─── Original baseline test ─────────────────────────────────────────────
  testWidgets(
    'live business does not show a demo call, follow or review form',
    (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            home: LiveBusinessProfileScreen(
              slug: 'live-care',
              businessApi: _FakeMinimalApi(),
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

  // ─── Web Parity Tests ───────────────────────────────────────────────────
  group('LiveBusinessProfileScreen Web Parity Tests', () {
    Widget buildApp({bool dark = false}) => ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            theme: dark ? ThemeData.dark() : ThemeData.light(),
            home: LiveBusinessProfileScreen(
              slug: 'cairo-workshop',
              businessApi: _FakeFullApi(),
              feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
            ),
          ),
        );

    testWidgets('Light mode — header, action buttons, follow, stats', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Business title & verified badge
      expect(find.text('ورشة القاهرة للسيارات'), findsWidgets);
      expect(find.byType(RoadikVerifiedBadge), findsWidgets);

      // Follow pill (icon + clean label without duplicate '+')
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      expect(find.text('متابعة'), findsOneWidget);
      expect(find.text('+ متابعة'), findsNothing);

      // Stats — rating and followers
      expect(find.textContaining('5.0 (1)'), findsWidgets);
      expect(find.text('130'), findsOneWidget);

      // Action buttons present
      expect(find.byKey(const ValueKey('live-business-chat')), findsOneWidget);
      expect(find.byKey(const ValueKey('live-business-phone')), findsOneWidget);
      expect(find.byKey(const ValueKey('live-business-map')), findsOneWidget);

      // Branch chip tappable -> opens branch details sheet
      expect(
        find.byKey(const ValueKey('business-branch-chip-0')),
        findsOneWidget,
      );
      expect(find.text('مصر الجديدة'), findsOneWidget);

      // Bio
      expect(find.textContaining('ورشة متخصصة'), findsOneWidget);

      // Tap branch chip -> opens branch action sheet with name, address & directions
      await tester.tap(find.byKey(const ValueKey('business-branch-chip-0')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Heliopolis Express'), findsOneWidget);
      expect(find.textContaining('El Merghany Street'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('branch-sheet-directions')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('branch-sheet-call')), findsNothing);
    });

    testWidgets('Light mode — reels & reviews section visible after scroll',
        (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Scroll down in multiple passes to reach Reels + Reviews
      for (int i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('الريلات'), findsOneWidget);
      expect(find.text('فتح في الخلاصة'), findsOneWidget);

      // Scroll further to reveal individual review cards
      for (int i = 0; i < 4; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Sara Al-Mutairi'), findsOneWidget);
      expect(find.text('خدمة ممتازة وسريعة.'), findsOneWidget);
    });

    testWidgets('Dark mode — header elements render correctly', (tester) async {
      await tester.pumpWidget(buildApp(dark: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('ورشة القاهرة للسيارات'), findsWidgets);
      expect(find.byType(RoadikVerifiedBadge), findsWidgets);
      expect(find.byKey(const ValueKey('live-business-chat')), findsOneWidget);
      expect(find.byKey(const ValueKey('live-business-phone')), findsOneWidget);
      expect(find.byKey(const ValueKey('live-business-map')), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      expect(find.text('متابعة'), findsOneWidget);
      expect(find.text('+ متابعة'), findsNothing);
    });

    testWidgets(
      'Short business name places Follow inline; long name wraps Follow below',
      (tester) async {
        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => MaterialApp(
              theme: ThemeData.dark(),
              home: LiveBusinessProfileScreen(
                slug: 'roadik',
                businessApi: _NamedBusinessApi('Roadik'),
                feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        final shortNameRect = tester.getRect(
          find.descendant(
            of: find.byType(Wrap),
            matching: find.text('Roadik'),
          ),
        );
        final shortFollowRect = tester.getRect(find.text('متابعة'));
        expect(
          (shortFollowRect.center.dy - shortNameRect.center.dy).abs(),
          lessThan(8),
        );

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => MaterialApp(
              theme: ThemeData.dark(),
              home: LiveBusinessProfileScreen(
                key: const ValueKey('long-name'),
                slug: 'long-name',
                businessApi: _NamedBusinessApi(
                  'مركز تلميع وحماية وصيانة السيارات المتكامل بالقاهرة الجديدة',
                ),
                feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        final longNameRect = tester.getRect(
          find.descendant(
            of: find.byType(Wrap),
            matching: find.text(
              'مركز تلميع وحماية وصيانة السيارات المتكامل بالقاهرة الجديدة',
            ),
          ),
        );
        final longFollowRect = tester.getRect(find.text('متابعة'));
        expect(longFollowRect.top, greaterThanOrEqualTo(longNameRect.bottom));
      },
    );

    testWidgets('Multi-branch and long description expand toggle', (tester) async {
      final multiBranchApi = _FakeMultiBranchApi();
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            home: LiveBusinessProfileScreen(
              slug: 'multi-branch',
              businessApi: multiBranchApi,
              feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Concise location shows combined branch cities/names
      expect(find.textContaining('مصر الجديدة'), findsWidgets);
      expect(find.textContaining('مدينة نصر'), findsWidgets);

      // Long description has expand button
      final toggleFinder = find.byKey(const ValueKey('business-bio-expand-toggle'));
      expect(toggleFinder, findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      expect(find.text('عرض أقل'), findsOneWidget);
    });

    testWidgets(
      'renders multiple branch chips in Wrap on 360x690 Arabic RTL without overflow and opens branch sheet with directions and call',
      (tester) async {
        tester.view.physicalSize = const Size(360, 690);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(360, 690),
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
                slug: 'multi-branch-full',
                businessApi: _FakeMultiBranchFullApi(),
                feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Multiple chips rendered side-by-side in a Wrap with locationDot icons
        final chip0 = find.byKey(const ValueKey('business-branch-chip-0'));
        final chip1 = find.byKey(const ValueKey('business-branch-chip-1'));
        final chip2 = find.byKey(const ValueKey('business-branch-chip-2'));
        final chip3 = find.byKey(const ValueKey('business-branch-chip-3'));
        expect(chip0, findsOneWidget);
        expect(chip1, findsOneWidget);
        expect(chip2, findsOneWidget);
        expect(chip3, findsOneWidget);
        expect(
          find.descendant(
            of: chip0,
            matching: find.byType(FaIcon),
          ),
          findsOneWidget,
        );

        // Wraps cleanly onto multiple lines on 360px width
        final rect0 = tester.getRect(chip0);
        final rect3 = tester.getRect(chip3);
        expect(rect3.top, greaterThanOrEqualTo(rect0.bottom));

        // Tap branch with phone -> opens branch sheet with name, address, phone, directions, and call
        await tester.tap(chip1);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('فرع مكرم عبيد'), findsOneWidget);
        expect(find.text('مدينة نصر · شارع مكرم عبيد'), findsOneWidget);
        expect(find.text('01099887766'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('branch-sheet-directions')),
          findsOneWidget,
        );
        expect(find.text('الحصول على الاتجاهات'), findsOneWidget);
        expect(find.byKey(const ValueKey('branch-sheet-call')), findsOneWidget);
        expect(find.text('اتصال'), findsWidgets);

        // Dismiss branch sheet, then tap branch without phone -> call button hidden
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        await tester.tap(chip0);
        await tester.pumpAndSettle();
        expect(find.text('فرع الميرغني'), findsOneWidget);
        expect(find.text('مصر الجديدة · شارع الميرغني 12'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('branch-sheet-directions')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('branch-sheet-call')), findsNothing);
      },
    );

    testWidgets(
      'general map button opens localized branches list in English LTR and opens branch actions sheet',
      (tester) async {
        tester.view.physicalSize = const Size(360, 690);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(360, 690),
            builder: (_, __) => MaterialApp(
              locale: const Locale('en'),
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: LiveBusinessProfileScreen(
                slug: 'multi-branch-full',
                businessApi: _FakeMultiBranchFullApi(),
                feedApi: FeedApi(apiClient: ApiClient(dio: Dio())),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey('live-business-map')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Business Branches'), findsOneWidget);
        expect(find.text('مدينة نصر · شارع مكرم عبيد'), findsOneWidget);
        expect(find.byKey(const ValueKey('branches-sheet-call-1')), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('branches-sheet-item-1')));
        await tester.pumpAndSettle();
        expect(find.text('Get Directions'), findsOneWidget);
        expect(find.text('Call'), findsWidgets);
      },
    );
  });
}

class _FakeMultiBranchApi extends BusinessDetailApi {
  _FakeMultiBranchApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<BusinessDetail> getBusiness(String slug, {required String locale}) async =>
      const BusinessDetail(
        slug: 'multi-branch',
        name: 'مجموعة النصر لخدمات السيارات',
        verified: true,
        showFollow: true,
        canFollow: true,
        isFollowing: false,
        canReview: false,
        hasReview: false,
        requiresLead: false,
        hasQualifyingLead: false,
        tagline: 'فروع متعددة لخدمتكم',
        city: 'القاهرة',
        businessType: 'مراكز صيانة',
        reviewsAverage: 4.8,
        reviewsCount: 12,
        followersCount: 50,
        description:
            'مركز متكامل لخدمات وصيانة السيارات بكافة أنواعها مع ضمان معتمد على قطع الغيار الأصلية وفريق فنيين محترفين ومعدات فحص إلكترونية حديثة تغطي جميع محافظات القاهرة الكبرى.',
        reels: [],
        reviews: [],
        branches: [
          BusinessBranch(name: 'فرع الميرغني', city: 'مصر الجديدة'),
          BusinessBranch(name: 'فرع مكرم عبيد', city: 'مدينة نصر'),
        ],
      );
}

class _FakeMultiBranchFullApi extends BusinessDetailApi {
  _FakeMultiBranchFullApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<BusinessDetail> getBusiness(String slug, {required String locale}) async =>
      const BusinessDetail(
        slug: 'multi-branch-full',
        name: 'مركز النصر لصيانة السيارات',
        verified: true,
        showFollow: true,
        canFollow: true,
        isFollowing: false,
        canReview: false,
        hasReview: false,
        requiresLead: false,
        hasQualifyingLead: false,
        phoneUrl: 'tel:+201099887766',
        tagline: 'خدمة متكاملة في كل الفروع',
        city: 'القاهرة',
        businessType: 'مراكز صيانة',
        reviewsAverage: 4.9,
        reviewsCount: 24,
        followersCount: 120,
        description: 'مراكز صيانة معتمدة في القاهرة والجيزة.',
        reels: [],
        reviews: [],
        branches: [
          BusinessBranch(
            id: 1,
            name: 'فرع الميرغني',
            city: 'مصر الجديدة',
            address: 'شارع الميرغني 12',
            latitude: 30.088,
            longitude: 31.329,
          ),
          BusinessBranch(
            id: 2,
            name: 'فرع مكرم عبيد',
            city: 'مدينة نصر',
            address: 'شارع مكرم عبيد',
            latitude: 30.056,
            longitude: 31.345,
            phone: '01099887766',
          ),
          BusinessBranch(
            id: 3,
            name: 'فرع الهرم',
            city: 'الشيخ زايد',
            address: 'المحور المركزي',
            latitude: 30.015,
            longitude: 30.985,
            phone: '01122334455',
          ),
          BusinessBranch(
            id: 4,
            name: 'فرع التجمع الخامس',
            city: 'القاهرة الجديدة',
            address: 'شارع التسعين الشمالي',
            latitude: 30.029,
            longitude: 31.463,
          ),
        ],
      );
}

class _NamedBusinessApi extends BusinessDetailApi {
  _NamedBusinessApi(this.name) : super(apiClient: ApiClient(dio: Dio()));

  final String name;

  @override
  Future<BusinessDetail> getBusiness(String slug, {required String locale}) async =>
      BusinessDetail(
        slug: slug,
        name: name,
        verified: true,
        showFollow: true,
        canFollow: true,
        isFollowing: false,
        canReview: false,
        hasReview: false,
        requiresLead: false,
        hasQualifyingLead: false,
        reels: const [],
        reviews: const [],
        branches: const [],
      );
}
