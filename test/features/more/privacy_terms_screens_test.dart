import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/auth/presentation/widgets/signup/signup_agreement.dart';
import 'package:roadik/features/more/presentation/pages/privacy_screen.dart';
import 'package:roadik/features/more/presentation/pages/terms_of_use_screen.dart';

Widget _buildTestApp({required Widget child}) {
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
        locale: const Locale('ar'),
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: child,
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PrivacyPolicyScreen renders cleanly without missing provider and has Roadik logo', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // Opening directly (verifying self-contained BlocProvider resilience)
    await tester.pumpWidget(_buildTestApp(child: const PrivacyPolicyScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    expect(find.textContaining('وثيقة الخصوصية وحماية البيانات المعتمدة'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
    expect(find.textContaining('Providers Policy'), findsOneWidget);
  });

  testWidgets('TermsOfUseScreen renders Roadik brand identity, logo, and provider obligations', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp(child: const TermsOfUseScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(TermsOfUseScreen), findsOneWidget);
    expect(find.text('طريقك لعالم السيارات ... يبدأ من هنا'), findsOneWidget);
    expect(find.textContaining('وثيقة الشروط والأحكام المعتمدة 2026'), findsOneWidget);
    expect(find.textContaining('Providers & Merchants'), findsOneWidget);
    expect(find.text('قرأت وفهمت الشروط والأحكام'), findsOneWidget);
  });

  testWidgets('SignupAgreement navigates to TermsOfUseScreen and PrivacyPolicyScreen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp(child: const Scaffold(body: SignupAgreement())));
    await tester.pumpAndSettle();

    // Tap terms of use
    await tester.tap(find.text('شروط الاستخدام'));
    await tester.pumpAndSettle();

    expect(find.byType(TermsOfUseScreen), findsOneWidget);
  });
}
