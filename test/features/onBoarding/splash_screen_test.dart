import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/core/audio/domain/app_sound_player.dart';
import 'package:roadik/features/onBoarding/presentation/pages/splash.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildTestApp({AppSoundPlayer? soundPlayer}) {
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
        supportedLocales: const [Locale('ar'), Locale('en')],
        locale: const Locale('ar'),
        home: SplashScreen(soundPlayer: soundPlayer ?? _SplashTestPlayer()),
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
    await AppPreferences().setOnboardingCompleted(false);
  });

  for (final legacyCompleted in [false, true]) {
    testWidgets(
      'animation navigates with pending audio and legacy flag $legacyCompleted',
      (tester) async {
        await AppPreferences().setBool(
          'splash_sound_completed_v1',
          legacyCompleted,
        );
        final player = _SplashTestPlayer();
        await tester.pumpWidget(_buildTestApp(soundPlayer: player));
        await tester.pump();
        expect(player.played, [AppSound.splash]);
        await _finishSplashAnimation(tester);
        expect(find.text('OnBoardingMock'), findsOneWidget);
        expect(player.disposed, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('audio completion does not advance the animation', (
    tester,
  ) async {
    final player = _SplashTestPlayer();
    await tester.pumpWidget(_buildTestApp(soundPlayer: player));
    await tester.pump();
    expect(player.played, [AppSound.splash]);
    player.completed.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('OnBoardingMock'), findsNothing);
    expect(find.byType(SplashScreen), findsOneWidget);
    await _finishSplashAnimation(tester);
    expect(find.text('OnBoardingMock'), findsOneWidget);
  });

  testWidgets('existing user hears Splash without replaying onboarding', (
    tester,
  ) async {
    await AppPreferences().setOnboardingCompleted(true);
    final player = _SplashTestPlayer();
    await tester.pumpWidget(_buildTestApp(soundPlayer: player));
    await tester.pump();
    expect(player.played, [AppSound.splash]);
    await _finishSplashAnimation(tester);
    expect(find.text('MainScreenMock'), findsOneWidget);
    expect(player.disposed, isTrue);
  });

  testWidgets('playback failure preserves the animation and navigation', (
    tester,
  ) async {
    final player = _SplashTestPlayer();
    await tester.pumpWidget(_buildTestApp(soundPlayer: player));
    await tester.pump();
    expect(player.played, [AppSound.splash]);
    player.completed.completeError(StateError('no audio device'));
    await _finishSplashAnimation(tester);
    expect(find.text('OnBoardingMock'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving Splash disposes pending playback', (tester) async {
    final player = _SplashTestPlayer();
    await tester.pumpWidget(_buildTestApp(soundPlayer: player));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(player.disposed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'SplashScreen renders tachometer, bilingual logo, slogan, and lights on/off car layers',
    (WidgetTester tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pump();
      // Deliver the first ticker frame after SplashScreen's post-frame forward().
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
      expect(
        find.text('طريقك لعالم السيارات ... يبدأ من هنا.'),
        findsOneWidget,
      );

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
          .widget<Image>(lightsOnImageFinder)
          .opacity!
          .value;
      expect(initialOpacity, equals(0.0));

      // Mid-sweep (~750ms): wordmark is present in dim standby before headlight ignition
      await tester.pump(const Duration(milliseconds: 750));
      final standbyWordmarkOpacity = tester
          .widget<Image>(wordmarkFinder)
          .opacity!
          .value;
      expect(standbyWordmarkOpacity, inInclusiveRange(0.25, 0.45));
      expect(find.text('جاري تهيئة الطريق...'), findsNothing);

      // After gauge finishes & headlights ignite (~1525ms): car lights & wordmark ignite together
      await tester.pump(const Duration(milliseconds: 775));
      final ignitedOpacity = tester
          .widget<Image>(lightsOnImageFinder)
          .opacity!
          .value;
      final ignitedWordmarkOpacity = tester
          .widget<Image>(wordmarkFinder)
          .opacity!
          .value;
      expect(ignitedOpacity, greaterThan(0.9));
      expect(ignitedWordmarkOpacity, greaterThan(0.9));

      // Post-ignition bar starts on its own fresh Ticker right after Stage 1 completes
      // (deliver the post-frame callback that starts _barController + first ticker frame).
      await tester.pump();
      await tester.pump();

      // Advance smoothly through intermediate progress checkpoints (never jumps 0 -> 100%)
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('جاري تهيئة الطريق...'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
      expect(find.text('100%'), findsNothing);

      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('60%'), findsOneWidget);
      expect(find.text('100%'), findsNothing);

      // Hits 100% at exact completion (1000ms bar) and navigates immediately on next frame
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('100%'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('OnBoardingMock'), findsOneWidget);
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
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1525));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        final sloganText = tester.widget<Text>(
          find.text('طريقك لعالم السيارات ... يبدأ من هنا.'),
        );
        expect(sloganText.maxLines, equals(1));
        expect(sloganText.softWrap, isFalse);
        expect(find.text('جاري تهيئة الطريق...'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

class _SplashTestPlayer implements AppSoundPlayer {
  final completed = Completer<void>();
  final played = <AppSound>[];
  bool disposed = false;
  @override
  Future<void> playToCompletion(AppSound sound) {
    played.add(sound);
    return completed.future;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    if (!completed.isCompleted) {
      completed.completeError(StateError('Sound playback cancelled'));
    }
  }
}

Future<void> _finishSplashAnimation(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1525));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1100));
  await tester.pumpAndSettle();
}
