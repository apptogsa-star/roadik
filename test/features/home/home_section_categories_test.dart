import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/features/home/presentation/widgets/home_category_section_cards.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_categories.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_vehicle_makes.dart';
import 'package:roadik/features/notifications/presentation/widgets/notifications_page_content.dart';
import 'package:shared_preferences/shared_preferences.dart';

HomeSection _buildBackendCategorySection({
  required String mode,
  String type = 'category_chips',
}) {
  return HomeSection.fromJson({
    'id': 'eadbba16-26b8-4eb8-862d-b2155ce0f05e',
    'type': type,
    'title': 'تصفح حسب الفئة',
    'subtitle': 'اختر الفئة المناسبة',
    'view_all_label': '',
    'display_mode': mode,
    'data': {
      'items': [
        {
          'id': 2,
          'slug': 'buy-new-vehicle',
          'name': 'سيارات جديدة',
          'image_url': 'https://www.goroadik.com/images/placeholder.png',
          'deep_link': {
            'type': 'screen',
            'screen': 'explore',
            'params': {'category': 'buy-new-vehicle'},
          },
        },
        {
          'id': 3,
          'slug': 'buy-used-vehicle',
          'name': 'سيارات مستعملة',
          'image_url': 'https://www.goroadik.com/images/placeholder.png',
          'deep_link': {
            'type': 'screen',
            'screen': 'explore',
            'params': {'category': 'buy-used-vehicle'},
          },
        },
        {
          'id': 4,
          'slug': 'rent-vehicle',
          'name': 'تأجير سيارات',
          'image_url': 'https://www.goroadik.com/images/placeholder.png',
          'deep_link': {
            'type': 'screen',
            'screen': 'explore',
            'params': {'category': 'rent-vehicle'},
          },
        },
        {
          'id': 31,
          'slug': 'التكييف',
          'name': 'التكييف',
          'image_url': 'https://www.goroadik.com/images/placeholder.png',
          'deep_link': {
            'type': 'screen',
            'screen': 'explore',
            'params': {'category': 'التكييف'},
          },
        },
        {
          'id': 32,
          'slug': 'mechanics',
          'name': 'ميكانيكا',
          'image_url': 'https://www.goroadik.com/images/placeholder.png',
        },
        {
          'id': 33,
          'slug': 'electrical',
          'name': 'كهرباء',
          'image_url': 'https://www.goroadik.com/images/placeholder.png',
        },
      ],
    },
  });
}

Widget _wrapSection({
  required Widget child,
  Locale locale = const Locale('ar'),
  Brightness brightness = Brightness.dark,
  RouteFactory? onGenerateRoute,
  double textScale = 1.0,
}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      theme: ThemeData(brightness: brightness, useMaterial3: true),
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: widget!,
      ),
      onGenerateRoute: onGenerateRoute,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  testWidgets(
    'category_chips grid mode renders 2-column Roadik photo cards, RTL chevron_right_rounded, and deep_link tap',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? navigatedRoute;
      Map<String, dynamic>? navigatedArgs;

      final section = _buildBackendCategorySection(mode: 'grid');
      await tester.pumpWidget(
        _wrapSection(
          child: HomeSectionCategories(section: section, mode: 'grid'),
          onGenerateRoute: (settings) {
            navigatedRoute = settings.name;
            navigatedArgs = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(builder: (_) => const Scaffold());
          },
        ),
      );
      await tester.pump();

      expect(find.byType(HomeCategoryPhotoCard), findsNWidgets(6));
      expect(find.byType(ActionChip), findsNothing);
      expect(find.text('تصفح حسب الفئة'), findsOneWidget);
      expect(find.text('سيارات جديدة'), findsOneWidget);

      // Verify SectionHeader uses Icons.chevron_right_rounded (which has matchTextDirection: true)
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(2));
      expect(delegate.childAspectRatio, equals(1.05));

      await tester.tap(find.text('سيارات جديدة'));
      await tester.pump();

      expect(navigatedRoute, equals(AppRoutes.categoryScreen));
      expect(navigatedArgs?['category_slug'], equals('buy-new-vehicle'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'category_chips chips mode renders luxury HomeCategoryChipPill bar without overflow on compact 320px phone',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final section = _buildBackendCategorySection(mode: 'chips');
      await tester.pumpWidget(
        _wrapSection(
          textScale: 1.4,
          child: HomeSectionCategories(section: section, mode: 'chips'),
        ),
      );
      await tester.pump();

      expect(find.byType(HomeCategoryChipPill), findsWidgets);
      expect(find.byType(ActionChip), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'English category card reduces font size by 2pt and trims bottom text padding',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrapSection(
          locale: const Locale('en'),
          child: SizedBox(
            height: 200,
            width: 180,
            child: HomeCategoryPhotoCard(
              name: 'Maintenance & Repair',
              slug: 'maintenance-repair',
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      final titleText = tester.widget<Text>(find.text('Maintenance & Repair'));
      expect(titleText.style?.fontSize, closeTo(11.5, 0.05));

      final positioned = tester.widget<Positioned>(
        find.ancestor(
          of: find.text('Maintenance & Repair'),
          matching: find.byType(Positioned),
        ).first,
      );
      expect(positioned.bottom, closeTo(7.0, 0.05));
    },
  );

  testWidgets(
    'vehicle_makes section always displays See All / عرض الكل instead of See More',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vehicleSection = HomeSection.fromJson({
        'id': 'makes-1',
        'type': 'vehicle_makes',
        'title': 'Explore your car',
        'view_all_label': 'See More',
        'display_mode': 'carousel',
        'data': {
          'items': [
            {'name': 'Toyota', 'slug': 'toyota'},
          ],
        },
      });

      await tester.pumpWidget(
        _wrapSection(
          locale: const Locale('en'),
          child: HomeSectionVehicleMakes(
            section: vehicleSection,
            mode: 'carousel',
          ),
        ),
      );
      await tester.pump();

      expect(find.text('See All'), findsOneWidget);
      expect(find.text('See More'), findsNothing);
    },
  );

  testWidgets(
    'NotificationsPageContent uses settings gear icon instead of filter tune icon',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: NotificationsPageContent(
              isGuest: false,
              unreadCount: 0,
              filters: const ['all'],
              selectedFilter: 'all',
              isAvailable: true,
              isLoading: false,
              notifications: const [],
              filterTitle: (f) => f,
              timeLabel: (_) => '',
              onFilterChanged: (_) {},
              onPreferences: () {},
              onMarkAllRead: () {},
              onRefresh: () async {},
              onNotificationTap: (_) {},
              onNotificationLongPress: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
      expect(find.byIcon(Icons.tune_rounded), findsNothing);
    },
  );

  test('LocalizationCubit.changeLanguage updates locale_code and clears cached homePayload', () async {
    SharedPreferences.setMockInitialValues({'locale_code': 'ar'});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();

    AppBootstrapService.instance.homePayload = HomePayload.fromJson({
      'sections': [],
    });
    expect(AppBootstrapService.instance.homePayload, isNotNull);

    final cubit = LocalizationCubit();
    await cubit.changeLanguage('en');

    expect(cubit.state.languageCode, equals('en'));
    expect(AppPreferences().getString('locale_code'), equals('en'));
    expect(AppBootstrapService.instance.homePayload, isNull);
    await cubit.close();
  });
}
