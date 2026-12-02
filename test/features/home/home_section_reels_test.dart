import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_reels.dart';
import 'package:roadik/features/main_screen/presentation/pages/main_screen.dart';

Widget _wrapSection(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      theme: ThemeData.dark().copyWith(splashFactory: NoSplash.splashFactory),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

HomeSection _buildReelsSection({
  required String type,
  required String title,
}) {
  return HomeSection.fromJson({
    'id': 'section-$type',
    'type': type,
    'title': title,
    'subtitle': 'اختر الفئة المناسبة',
    'display_mode': 'carousel',
    'data': {
      'items': [
        {
          'id': 1,
          'slug': 'tucson-2023',
          'caption': 'وصل حديثاً: هيونداي توسان ٢٠٢٣',
          'thumbnail_url': '',
          'seller_name': 'الجيزة موتورز',
          'price_formatted': '65,000.00',
        },
        {
          'id': 80,
          'slug': 'qa-reel',
          'caption': 'إعلان بدون سعر',
          'thumbnail_url': '',
          'seller_name': 'معرض اختبار Roadik QA',
          'price_formatted': null,
        },
      ],
    },
  });
}

void main() {
  testWidgets(
    'Most Popular (sale_reels) hides seller_name while keeping price_formatted',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.88;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final section = _buildReelsSection(
        type: 'sale_reels',
        title: 'الاكثر شيوعا',
      );
      await tester.pumpWidget(
        _wrapSection(HomeSectionReels(section: section, mode: 'carousel')),
      );
      await tester.pumpAndSettle();

      expect(find.text('وصل حديثاً: هيونداي توسان ٢٠٢٣'), findsOneWidget);
      expect(find.text('65,000.00'), findsOneWidget);
      expect(find.textContaining('الجيزة موتورز'), findsNothing);
      expect(find.textContaining('معرض اختبار Roadik QA'), findsNothing);
    },
  );

  testWidgets(
    'reels_rail uses Explore-style reel card and hides seller_name while keeping price_formatted',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.88;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final section = _buildReelsSection(
        type: 'reels_rail',
        title: 'احدث الريلزات',
      );
      await tester.pumpWidget(
        _wrapSection(HomeSectionReels(section: section, mode: 'carousel')),
      );
      await tester.pumpAndSettle();

      expect(find.text('وصل حديثاً: هيونداي توسان ٢٠٢٣'), findsOneWidget);
      expect(find.text('65,000.00'), findsOneWidget);
      expect(find.textContaining('الجيزة موتورز'), findsNothing);
      expect(find.textContaining('معرض اختبار Roadik QA'), findsNothing);
    },
  );

  testWidgets(
    'tapping a home reel opens the Reels tab with that exact reel slug',
    (tester) async {
      int? openedTab;
      String? openedSlug;
      final section = HomeSection.fromJson({
        'id': 'section-reels-nav',
        'type': 'reels_rail',
        'title': 'احدث الريلزات',
        'display_mode': 'carousel',
        'data': {
          'items': [
            {
              'id': 75,
              'slug': 'roadik-exact-reel-75',
              'caption': 'انضم لـ Roadik مجاناً',
              'thumbnail_url': null,
              'deep_link': {
                'type': 'screen',
                'screen': 'feed',
                'params': {'reel': 'roadik-exact-reel-75'},
              },
            },
          ],
        },
      });

      await tester.pumpWidget(
        _wrapSection(
          MainTabSwitcher(
            switchToTab: (
              index, {
              categorySlug,
              focus,
              vehicleMake,
              intent,
              search,
              openFilters,
              reelSlug,
              mapNear,
            }) {
              openedTab = index;
              openedSlug = reelSlug;
            },
            child: HomeSectionReels(section: section, mode: 'carousel'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('انضم لـ Roadik مجاناً'));
      await tester.pump();

      expect(openedTab, 3);
      expect(openedSlug, 'roadik-exact-reel-75');
    },
  );
}
