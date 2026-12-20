import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/home/presentation/widgets/home_dynamic_section.dart';

Widget _wrap(
  Widget child, {
  RouteFactory? onGenerateRoute,
}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      theme: ThemeData.dark().copyWith(splashFactory: NoSplash.splashFactory),
      locale: const Locale('en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      onGenerateRoute: onGenerateRoute,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  testWidgets(
    'Slider carousel renders title, subtitle, button_text and handles deep_link vs no-op safely',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final navigatedRoutes = <String?>[];
      final navigatedArgs = <Map<String, dynamic>?>[];

      final section = HomeSection.fromJson({
        'id': 'home_slider_1',
        'type': 'slider',
        'display_mode': 'carousel',
        'title': '',
        'subtitle': '',
        'data': {
          'items': [
            {
              'id': 1,
              'title': 'Find trusted automotive services faster',
              'subtitle': 'Explore workshops and dealers.',
              'button_text': 'Browse businesses',
              'button_url': '/businesses',
              'link': {'type': 'url', 'url': '/businesses'},
              'deep_link': {
                'type': 'screen',
                'screen': 'explore',
                'params': {'focus': 'businesses'},
              },
              'image': '',
              'mobile_image': '',
            },
          ],
        },
      });

      await tester.pumpWidget(
        _wrap(
          HomeDynamicSection(section: section),
          onGenerateRoute: (settings) {
            navigatedRoutes.add(settings.name);
            navigatedArgs.add(settings.arguments as Map<String, dynamic>?);
            return MaterialPageRoute(builder: (_) => const Scaffold());
          },
        ),
      );
      await tester.pump();

      expect(
        find.text('Find trusted automotive services faster'),
        findsOneWidget,
      );
      expect(find.text('Explore workshops and dealers.'), findsOneWidget);
      expect(find.text('Browse businesses'), findsOneWidget);

      await tester.tap(find.text('Browse businesses'));
      await tester.pump();

      expect(navigatedRoutes, [AppRoutes.categoryScreen]);
      expect(navigatedArgs.single?['initialExploreFocus'], 'businesses');
    },
  );
}
