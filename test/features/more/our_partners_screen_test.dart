import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/more/presentation/pages/our_partners_screen.dart';

Widget _buildTestApp({required Widget child, Locale locale = const Locale('ar')}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar'), Locale('en')],
        locale: locale,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: child,
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('OurPartnersScreen renders cleanly without layout overflow in RTL', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp(child: const OurPartnersScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(OurPartnersScreen), findsOneWidget);
    // 6 partner cards
    expect(find.text('3M'), findsOneWidget);
    expect(find.text('بوش'), findsOneWidget);
    expect(find.text('ميشلان'), findsOneWidget);
    expect(find.text('كاسترول'), findsOneWidget);
    expect(find.text('موبيل 1'), findsOneWidget);
    expect(find.text('فارتا'), findsOneWidget);

    // Benefits section
    expect(find.text('جودة معتمدة عالمياً'), findsOneWidget);
    expect(find.text('ضمان شامل'), findsOneWidget);
  });
}
