import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/merchant_flow/data/repositories/mock_merchant_demo_repository.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'package:roadik/features/merchant_flow/presentation/pages/my_reels_screen.dart';

void main() {
  testWidgets('vehicle reel edit exposes and saves vehicle details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = MerchantDemoCubit(repository: MockMerchantDemoRepository());
    await cubit.load();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          locale: const Locale('en'),
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: BlocProvider.value(value: cubit, child: const MyReelsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('reel-actions-demo-reel-vehicle-01')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit reel'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('edit-reel-vehicle-brand')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('edit-reel-generation')), findsOneWidget);
    expect(find.byKey(const ValueKey('edit-reel-price')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('edit-reel-vehicle-model')),
      'Sonata',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final updated = cubit.state.reels.firstWhere(
      (item) => item.id == 'demo-reel-vehicle-01',
    );
    expect(updated.vehicleModel, 'Sonata');

    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
  });
}
