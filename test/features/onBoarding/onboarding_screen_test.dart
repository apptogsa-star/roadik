import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/features/onBoarding/presentation/pages/on_boarding.dart';
import 'package:roadik/features/onBoarding/presentation/widgets/onboarding_hero_carousel.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildOnboardingTestApp({
  required LocalizationCubit localizationCubit,
  Locale locale = const Locale('ar'),
  double textScale = 1.0,
}) {
  return BlocProvider<LocalizationCubit>.value(
    value: localizationCubit,
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) {
        return MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
          ),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('ar'), Locale('en')],
          locale: locale,
          builder: (context, widget) {
            final data = MediaQuery.of(context);
            return MediaQuery(
              data: data.copyWith(textScaler: TextScaler.linear(textScale)),
              child: widget!,
            );
          },
          home: const OnBoardingScreen(),
          routes: {
            AppRoutes.login: (_) => const Scaffold(body: Text('LoginScreenMock')),
          },
        );
      },
    ),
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
    await AppPreferences().setOnboardingCompleted(false);
    await AppPreferences().setString('locale_code', 'ar');
  });

  testWidgets(
    'Single-page onboarding renders 6 hero assets, wordmark, bilingual copy, and crossfades on timer',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cubit = LocalizationCubit();
      addTearDown(cubit.close);

      await tester.pumpWidget(_buildOnboardingTestApp(localizationCubit: cubit));
      await tester.pump();

      expect(OnboardingHeroCarousel.heroAssets, hasLength(6));

      final renderedAssets = find
          .byType(Image)
          .evaluate()
          .map((e) => (e.widget as Image).image)
          .whereType<AssetImage>()
          .map((img) => img.assetName)
          .toSet();

      expect(renderedAssets, containsAll(OnboardingHeroCarousel.heroAssets));
      expect(renderedAssets, contains(AppAssets.roadikBilingualTextWhite));

      // Initially slide 0 is opaque and slide 1 is hidden.
      final slideOpacitiesInitial = tester
          .widgetList<AnimatedOpacity>(
            find.descendant(
              of: find.byType(OnboardingHeroCarousel),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .map((w) => w.opacity)
          .toList();
      expect(slideOpacitiesInitial[0], equals(1.0));
      expect(slideOpacitiesInitial[1], equals(0.0));

      // Advance past carousel slideDuration (2800ms) -> slide 1 becomes active.
      await tester.pump(const Duration(milliseconds: 2900));
      await tester.pump(const Duration(milliseconds: 50));

      final slideOpacitiesNext = tester
          .widgetList<AnimatedOpacity>(
            find.descendant(
              of: find.byType(OnboardingHeroCarousel),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .map((w) => w.opacity)
          .toList();
      expect(slideOpacitiesNext[0], equals(0.0));
      expect(slideOpacitiesNext[1], equals(1.0));

      // Verify Arabic locale copy with calmer title & without redundant English subtitle.
      expect(find.text('أهلاً بك في روديك'), findsOneWidget);
      expect(find.text('هلا بك في روديك'), findsNothing);
      expect(find.text('Welcome to Roadik'), findsNothing);
      final titleWidget = tester.widget<Text>(find.text('أهلاً بك في روديك'));
      expect(titleWidget.style?.fontWeight, FontWeight.w600);
      expect(
        find.textContaining('معارض وشراء وتأجير السيارات'),
        findsOneWidget,
      );
      expect(
        find.textContaining('ورش الميكانيكا والكهرباء والعفشة'),
        findsOneWidget,
      );
      expect(find.textContaining('الحماية والنانو سيراميك'), findsOneWidget);
      expect(find.textContaining('قطع الغيار'), findsOneWidget);
      expect(
        find.textContaining('خدمات الإنقاذ على الطريق'),
        findsOneWidget,
      );

      expect(
        find.descendant(
          of: find.byType(OnboardingHeroCarousel),
          matching: find.byType(ClipRect),
        ),
        findsOneWidget,
      );

      final heroRect = tester.getRect(find.byType(OnboardingHeroCarousel));
      final wordmarkRect = tester.getRect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  AppAssets.roadikBilingualTextWhite,
        ),
      );
      expect(heroRect.bottom, greaterThan(wordmarkRect.top));

      expect(
        find.byKey(const Key('onboarding_continue_ar_btn')),
        findsOneWidget,
      );
      expect(find.text('استمرار باللغة العربية'), findsOneWidget);
      expect(
        find.byKey(const Key('onboarding_continue_en_btn')),
        findsOneWidget,
      );
      expect(find.text('Continue in English'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Tapping Arabic button persists onboarding completion, sets ar locale, and navigates to Login',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cubit = LocalizationCubit();
      addTearDown(cubit.close);

      await tester.pumpWidget(_buildOnboardingTestApp(localizationCubit: cubit));
      await tester.pump();

      await tester.tap(find.byKey(const Key('onboarding_continue_ar_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(cubit.state.languageCode, equals('ar'));
      expect(AppPreferences().isOnboardingCompleted, isTrue);
      expect(find.text('LoginScreenMock'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Tapping English button persists onboarding completion, sets en locale, and navigates to Login',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cubit = LocalizationCubit();
      addTearDown(cubit.close);

      await tester.pumpWidget(_buildOnboardingTestApp(localizationCubit: cubit));
      await tester.pump();

      await tester.tap(find.byKey(const Key('onboarding_continue_en_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(cubit.state.languageCode, equals('en'));
      expect(AppPreferences().isOnboardingCompleted, isTrue);
      expect(find.text('LoginScreenMock'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [
    const Size(320, 568), // iPhone SE (1st gen)
    const Size(320, 640), // Compact Android
    const Size(375, 667), // iPhone SE (2nd/3rd gen) / iPhone 8
    const Size(375, 812), // iPhone X / 13 mini
    const Size(412, 915), // Large Android
    const Size(667, 375), // Compact landscape height
  ]) {
    testWidgets(
      'Fits ${size.width.toInt()}x${size.height.toInt()} cleanly with zero overflow and both buttons reachable',
      (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final cubit = LocalizationCubit();
        addTearDown(cubit.close);

        await tester.pumpWidget(_buildOnboardingTestApp(localizationCubit: cubit));
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
        expect(find.byType(OnboardingHeroCarousel), findsOneWidget);
        expect(
          find.byKey(const Key('onboarding_continue_ar_btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('onboarding_continue_en_btn')),
          findsOneWidget,
        );

        await tester.ensureVisible(
          find.byKey(const Key('onboarding_continue_en_btn')),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Compact iPhone SE (375x667) with 1.5x text scale scrolls cleanly with zero overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cubit = LocalizationCubit();
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _buildOnboardingTestApp(
          localizationCubit: cubit,
          textScale: 1.5,
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      await tester.ensureVisible(
        find.byKey(const Key('onboarding_continue_en_btn')),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'English device locale renders English welcome copy while keeping both language buttons',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cubit = LocalizationCubit();
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _buildOnboardingTestApp(
          localizationCubit: cubit,
          locale: const Locale('en'),
        ),
      );
      await tester.pump();

      expect(find.text('Welcome to Roadik'), findsOneWidget);
      expect(find.text('أهلاً بك في روديك'), findsNothing);
      expect(
        find.textContaining('car showrooms, buying & rentals'),
        findsOneWidget,
      );
      expect(find.text('استمرار باللغة العربية'), findsOneWidget);
      expect(find.text('Continue in English'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
