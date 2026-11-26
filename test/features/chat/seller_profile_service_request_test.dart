import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/features/chat/presentation/pages/seller_profile_screen.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';
import 'package:roadik/features/merchant_flow/domain/entities/public_business_demo.dart';
import 'package:roadik/features/merchant_flow/domain/repositories/merchant_demo_repository.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';

void main() {
  test('mock business catalog changes with the business category', () {
    final showroom = DemoPublicBusinessContent.forCategory(
      categoryId: 'vehicles',
    );
    final roadside = DemoPublicBusinessContent.forCategory(
      categoryId: 'roadside-assistance',
    );
    final products = DemoPublicBusinessContent.forCategory(
      categoryId: 'products',
    );

    expect(showroom.services.map((service) => service.id), [
      'vehicle-availability',
      'vehicle-viewing',
      'vehicle-pricing',
    ]);
    expect(showroom.services[1].requiresAppointment, isTrue);
    expect(
      roadside.services.every(
        (service) => service.requestKind == DemoBusinessRequestKind.roadside,
      ),
      isTrue,
    );
    expect(
      products.services.every(
        (service) => service.requestKind == DemoBusinessRequestKind.product,
      ),
      isTrue,
    );
  });

  testWidgets('vehicle viewing requests show vehicle and appointment fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _RecordingMerchantRepository();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          locale: const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: BlocProvider(
            create: (_) => MerchantDemoCubit(repository: repository),
            child: const SellerProfileScreen(
              publicId: 'showroom-1',
              sellerName: 'Roadik Showroom',
              category: 'معرض سيارات',
              categoryId: 'vehicles',
              city: 'Nasr City',
            ),
          ),
          routes: {
            AppRoutes.myServiceRequests: (_) => const Scaffold(
              body: Center(child: Text('My service requests')),
            ),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('request-service-vehicle-viewing')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vehicle details'), findsOneWidget);
    expect(find.text('Preferred date'), findsOneWidget);
    expect(find.text('Preferred time'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hyundai Elantra 2020');
    await tester.enterText(fields.at(1), 'I would like to view it this week.');
    await tester.tap(find.text('Send sample request'));
    await tester.pumpAndSettle();

    expect(repository.leads, hasLength(1));
    expect(repository.leads.single.contextLabel, contains('Book a viewing'));
    expect(repository.leads.single.message, contains('Hyundai Elantra 2020'));
    expect(repository.leads.single.message, contains('view it this week'));
    expect(find.text('My service requests'), findsOneWidget);
    final ex2 = tester.takeException();
    expect(ex2, isNull);
  });

  testWidgets('roadside requests show vehicle and location fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _RecordingMerchantRepository();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: BlocProvider(
            create: (_) => MerchantDemoCubit(repository: repository),
            child: const SellerProfileScreen(
              publicId: 'roadside-1',
              sellerName: 'Roadside Support',
              categoryId: 'roadside-assistance',
              city: 'Cairo',
            ),
          ),
          routes: {
            AppRoutes.myServiceRequests: (_) => const Scaffold(
              body: Center(child: Text('My service requests')),
            ),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('request-service-roadside-towing')),
    );
    await tester.pumpAndSettle();

    expect(find.text('بيانات السيارة'), findsOneWidget);
    expect(find.text('موقع السيارة'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Toyota Corolla 2020');
    await tester.enterText(fields.at(1), 'Nasr City, Cairo');
    await tester.enterText(fields.at(2), 'Tow to the nearest workshop');
    await tester.tap(find.text('إرسال طلب تجريبي'));
    await tester.pumpAndSettle();

    expect(repository.leads, hasLength(1));
    expect(repository.leads.single.message, contains('Toyota Corolla 2020'));
    expect(repository.leads.single.message, contains('Nasr City, Cairo'));
    expect(
      repository.leads.single.message,
      contains('Tow to the nearest workshop'),
    );
    expect(find.text('My service requests'), findsOneWidget);
    final ex2 = tester.takeException();
    expect(ex2, isNull);
  });
}

class _RecordingMerchantRepository implements MerchantDemoRepository {
  final List<DemoLead> leads = [];

  @override
  Future<void> addLead(DemoLead lead) async => leads.insert(0, lead);

  @override
  Future<void> saveLead(DemoLead lead) async {}

  @override
  Future<List<DemoLead>> getLeads() async => leads;

  @override
  Future<List<DemoReel>> getReels() async => const [];

  @override
  Future<void> deleteReel(String reelId) async {}

  @override
  Future<void> saveReel(DemoReel reel) async {}

  @override
  Future<void> updateLeadStatus(String leadId, DemoLeadStatus status) async {}

  @override
  Future<void> updateReelStatus(String reelId, DemoReelStatus status) async {}
}
