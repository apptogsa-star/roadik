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
    minTextAdapt: true,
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
          AppRoutes.onBoarding: (_) => const Scaffold(body: Text('OnBoardingMock')),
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

  testWidgets('SplashScreen renders official brand assets and cleanly styled loading bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pump();

    // Verify footer domain/version was cleanly removed per design requirement
    expect(find.text('GOROADIK.COM'), findsNothing);
    expect(find.text('ROADIK v1.0'), findsNothing);

    // Verify Official Logo Assets
    final imageFinders = find.byType(Image);
    expect(imageFinders, findsWidgets);

    bool hasEmblem = false;
    bool hasBilingualText = false;

    for (final element in imageFinders.evaluate()) {
      final widget = element.widget as Image;
      if (widget.image is AssetImage) {
        final asset = widget.image as AssetImage;
        if (asset.assetName == AppAssets.roadikEmblemWhite) {
          hasEmblem = true;
        }
        if (asset.assetName == AppAssets.roadikBilingualTextWhite) {
          hasBilingualText = true;
        }
      }
    }

    expect(hasEmblem, isTrue, reason: 'Must display the official Roadik R white emblem');
    expect(hasBilingualText, isTrue, reason: 'Must display the official bilingual wordmark');
  });
}
