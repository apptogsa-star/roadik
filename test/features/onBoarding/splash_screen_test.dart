import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/features/onBoarding/presentation/pages/splash.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildTestApp() {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ar'),
          Locale('en'),
        ],
        locale: const Locale('ar'),
        home: const SplashScreen(),
        routes: {
          AppRoutes.main: (_) => const Scaffold(body: Text('MainScreenMock')),
          AppRoutes.onBoarding: (_) =>
              const Scaffold(body: Text('OnBoardingMock')),
          AppRoutes.login: (_) => const Scaffold(body: Text('LoginMock')),
        },
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  setUp(() async {
    await AppPreferences().clearAuthSession();
  });

  testWidgets(
    'SplashScreen renders tachometer, bilingual logo, slogan, and lights on/off car layers',
    (WidgetTester tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pump();

      final assetNames = find
          .byType(Image)
          .evaluate()
          .map((e) => (e.widget as Image).image)
          .whereType<AssetImage>()
          .map((img) => img.assetName)
          .toSet();

      expect(assetNames, contains(AppAssets.splashCarLightsOff));
      expect(assetNames, contains(AppAssets.splashCarLightsOn));
      expect(assetNames, contains(AppAssets.roadikEmblemWhite));
      expect(assetNames, contains(AppAssets.roadikBilingualTextWhite));
      expect(find.text('طريقك لعالم السيارات ... يبدأ من هنا.'), findsOneWidget);

      // Before gauge finishes, headlights layer starts off (opacity == 0)
      final lightsOnImageFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == AppAssets.splashCarLightsOn,
      );
      final wordmarkFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName ==
                AppAssets.roadikBilingualTextWhite,
      );
      final initialOpacity = tester
          .widget<Opacity>(
            find
                .ancestor(of: lightsOnImageFinder, matching: find.byType(Opacity))
                .first,
          )
          .opacity;
      expect(initialOpacity, equals(0.0));

      // Mid-sweep (~46%): wordmark is present in dim standby before headlight ignition
      await tester.pump(const Duration(milliseconds: 900));
      final standbyWordmarkOpacity = tester
          .widget<Opacity>(
            find.ancestor(of: wordmarkFinder, matching: find.byType(Opacity)).first,
          )
          .opacity;
      expect(standbyWordmarkOpacity, inInclusiveRange(0.25, 0.45));
      expect(find.text('جاري تهيئة الطريق...'), findsNothing);

      // After gauge hits 240 & headlights ignite (~1800ms): car lights & wordmark ignite together
      await tester.pump(const Duration(milliseconds: 900));
      final ignitedOpacity = tester
          .widget<Opacity>(
            find
                .ancestor(of: lightsOnImageFinder, matching: find.byType(Opacity))
                .first,
          )
          .opacity;
      final ignitedWordmarkOpacity = tester
          .widget<Opacity>(
            find.ancestor(of: wordmarkFinder, matching: find.byType(Opacity)).first,
          )
          .opacity;
      expect(ignitedOpacity, greaterThan(0.9));
      expect(ignitedWordmarkOpacity, greaterThan(0.9));

      // Post-ignition loading bar appears cleanly and reaches 100% only at completion (2950ms)
      await tester.pump(const Duration(milliseconds: 550));
      expect(find.text('جاري تهيئة الطريق...'), findsOneWidget);
      expect(find.text('100%'), findsNothing);

      // Right before completion (~2900ms): still at 95..99%, not prematurely stuck on 100%
      await tester.pump(const Duration(milliseconds: 550));
      expect(find.text('100%'), findsNothing);

      // At exact completion (2950ms): hits 100% and finishes without error
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [
    const Size(320, 568),
    const Size(320, 640),
    const Size(360, 640),
    const Size(375, 812),
    const Size(412, 915),
  ]) {
    testWidgets(
      'SplashScreen fits ${size.width.toInt()}x${size.height.toInt()} with single-line slogan and no overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_buildTestApp());
        await tester.pump(const Duration(milliseconds: 2400));

        final sloganText = tester.widget<Text>(
          find.text('طريقك لعالم السيارات ... يبدأ من هنا.'),
        );
        expect(sloganText.maxLines, equals(1));
        expect(sloganText.softWrap, isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
