import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_grid_card_components.dart';

Widget _wrapCard({
  required Widget child,
  Locale locale = const Locale('ar'),
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    builder: (_, _) => MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.count(
            crossAxisCount: 3,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 0.65,
            shrinkWrap: true,
            children: [child],
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'ExploreStyleReelGridCard renders intent badge and views count on one top row with bottom title',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var tapped = false;
      await tester.pumpWidget(
        _wrapCard(
          child: ExploreStyleReelGridCard(
            posterUrl: '',
            slug: 'reel-sale-1',
            videoUrl: 'https://www.goroadik.com/reels/reel-sale-1/stream',
            title: 'Toyota Camry 2020',
            metricIcon: Icons.play_arrow_rounded,
            metricLabel: '216',
            intent: 'sale',
            categoryText: 'سيارات مستعملة',
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('للبيع'), findsOneWidget);
      expect(find.text('216'), findsOneWidget);
      expect(find.text('Toyota Camry 2020'), findsOneWidget);

      final badgeRect = tester.getRect(find.text('للبيع'));
      final viewsRect = tester.getRect(find.text('216'));
      final titleRect = tester.getRect(find.text('Toyota Camry 2020'));

      // Badge and views count sit on the same top row.
      expect((badgeRect.center.dy - viewsRect.center.dy).abs(), lessThan(4));
      // Title sits below the top row.
      expect(titleRect.top, greaterThan(badgeRect.bottom));

      await tester.tap(find.byType(ExploreStyleReelGridCard));
      await tester.pump();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ExploreStyleReelGridCard prioritizes sold badge and does not overflow on 320px width',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrapCard(
          child: ExploreStyleReelGridCard(
            posterUrl: '',
            slug: 'reel-sold-1',
            title: 'Hyundai Tucson 2021 بحالة ممتازة جدا',
            metricIcon: Icons.play_arrow_rounded,
            metricLabel: '1.2K',
            intent: 'sale',
            isSold: true,
            onTap: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('مُباع'), findsOneWidget);
      expect(find.text('للبيع'), findsNothing);
      expect(find.text('1.2K'), findsOneWidget);
      expect(find.text('Hyundai Tucson 2021 بحالة ممتازة جدا'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('resolveReelIntentBadge maps sale, rental, and service intents', () {
    expect(
      resolveReelIntentBadge(
        intent: 'sale',
        categoryText: '',
        titleText: '',
        isArabic: true,
      )?.label,
      'للبيع',
    );
    expect(
      resolveReelIntentBadge(
        intent: 'rental',
        categoryText: '',
        titleText: '',
        isArabic: true,
      )?.label,
      'للإيجار',
    );
    expect(
      resolveReelIntentBadge(
        intent: 'service',
        categoryText: '',
        titleText: '',
        isArabic: true,
      )?.label,
      'خدمة',
    );
    expect(
      resolveReelIntentBadge(
        intent: 'sale',
        categoryText: '',
        titleText: '',
        isArabic: false,
      )?.label,
      'For sale',
    );
  });
}
