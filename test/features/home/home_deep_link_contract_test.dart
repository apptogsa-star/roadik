import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/home/presentation/utils/home_banner_navigation.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/home_dynamic_section.dart';
import 'package:roadik/features/main_screen/presentation/pages/main_screen.dart';

void main() {
  testWidgets('Home feed link opens the live Feed tab and reel slug', (
    tester,
  ) async {
    String? routeName;
    Map<String, dynamic>? arguments;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        onGenerateRoute: (settings) {
          routeName = settings.name;
          arguments = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(builder: (_) => const Scaffold());
        },
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => handleHomeDeepLink(context, {
              'type': 'screen',
              'screen': 'feed',
              'params': {'reel': 'first-reel'},
            }),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    expect(routeName, AppRoutes.main);
    expect(arguments?['initialIndex'], 3);
    expect(arguments?['initialReelSlug'], 'first-reel');
  });

  testWidgets('Home map and business links resolve to their live routes', (
    tester,
  ) async {
    final routes = <String?>[];
    final args = <Map<String, dynamic>?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        onGenerateRoute: (settings) {
          routes.add(settings.name);
          args.add(settings.arguments as Map<String, dynamic>?);
          return MaterialPageRoute(builder: (_) => const Scaffold());
        },
        home: Builder(
          builder: (context) => Column(
            children: [
              TextButton(
                onPressed: () => handleHomeDeepLink(context, {
                  'type': 'screen',
                  'screen': 'map',
                }),
                child: const Text('Map'),
              ),
              TextButton(
                onPressed: () => handleHomeDeepLink(context, {
                  'type': 'screen',
                  'screen': 'business',
                  'params': {'slug': 'auto-care'},
                }),
                child: const Text('Business'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Map'));
    expect(routes.last, AppRoutes.main);
    expect(args.last?['initialIndex'], 4);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Business'));
    expect(routes.last, AppRoutes.sellerProfile);
    expect(args.last?['business_slug'], 'auto-care');
  });

  testWidgets(
    'Explore, Map near, Feed, and Home links forward all spec params via MainTabSwitcher and routes',
    (tester) async {
      final switcherCalls = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          home: MainTabSwitcher(
            switchToTab: (
              index, {
              categorySlug,
              focus,
              vehicleMake,
              intent,
              search,
              openFilters,
              reelSlug,
              mapNear,
            }) {
              switcherCalls.add({
                'index': index,
                'category': categorySlug,
                'focus': focus,
                'make': vehicleMake,
                'intent': intent,
                'search': search,
                'reelSlug': reelSlug,
                'mapNear': mapNear,
              });
            },
            child: Builder(
              builder: (context) => Column(
                children: [
                  TextButton(
                    onPressed: () => handleHomeDeepLink(context, {
                      'type': 'screen',
                      'screen': 'explore',
                      'params': {
                        'focus': 'reels',
                        'intent': 'sale',
                        'search': 'tucson',
                      },
                    }),
                    child: const Text('ExploreSearch'),
                  ),
                  TextButton(
                    onPressed: () => handleHomeDeepLink(context, {
                      'type': 'screen',
                      'screen': 'map',
                      'params': {'near': 1},
                    }),
                    child: const Text('MapNear'),
                  ),
                  TextButton(
                    onPressed: () => handleHomeDeepLink(context, {
                      'type': 'screen',
                      'screen': 'feed',
                      'params': {'reel': 'summer-sale'},
                    }),
                    child: const Text('FeedReel'),
                  ),
                  TextButton(
                    onPressed: () => handleHomeDeepLink(context, {
                      'type': 'screen',
                      'screen': 'home',
                      'params': {},
                    }),
                    child: const Text('HomeTab'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('ExploreSearch'));
      expect(switcherCalls.last, {
        'index': 1,
        'category': null,
        'focus': 'reels',
        'make': null,
        'intent': 'sale',
        'search': 'tucson',
        'reelSlug': null,
        'mapNear': null,
      });

      await tester.tap(find.text('MapNear'));
      expect(switcherCalls.last['index'], 4);
      expect(switcherCalls.last['mapNear'], true);

      await tester.tap(find.text('FeedReel'));
      expect(switcherCalls.last['index'], 3);
      expect(switcherCalls.last['reelSlug'], 'summer-sale');

      await tester.tap(find.text('HomeTab'));
      expect(switcherCalls.last['index'], 0);
    },
  );

  testWidgets(
    'Slider tap follows §5b strictly: deep_link -> http(s) link -> safe no-op',
    (tester) async {
      final routes = <String?>[];
      final externalUris = <Uri>[];
      HomeBannerNavigation.externalUrlLauncher = (uri) async {
        externalUris.add(uri);
        return true;
      };
      addTearDown(() => HomeBannerNavigation.externalUrlLauncher = null);

      final relativeSlide = BannerModel.fromJson({
        'id': 1,
        'button_url': '/businesses',
        'link': {'type': 'url', 'url': '/businesses'},
        'deep_link': null,
      });
      final noLinkSlide = BannerModel.fromJson({
        'id': 2,
        'button_url': '',
        'link': {'type': 'none', 'url': null},
        'deep_link': null,
      });
      final badDeepLinkType = BannerModel.fromJson({
        'id': 3,
        'button_url': '/businesses',
        'link': {'type': 'url', 'url': 'https://partner.example/ignored'},
        'deep_link': {'type': 'external', 'screen': 'explore'},
      });
      final externalSlide = BannerModel.fromJson({
        'id': 4,
        'button_url': 'https://partner.example/offer',
        'link': {'type': 'url', 'url': 'https://partner.example/offer'},
        'deep_link': null,
      });
      final validSlide = BannerModel.fromJson({
        'id': 5,
        'button_url': '/businesses',
        'link': {'type': 'url', 'url': '/businesses'},
        'deep_link': {
          'type': 'screen',
          'screen': 'explore',
          'params': {'focus': 'businesses'},
        },
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          onGenerateRoute: (settings) {
            routes.add(settings.name);
            return MaterialPageRoute(builder: (_) => const Scaffold());
          },
          home: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () =>
                      HomeBannerNavigation.handleTap(context, relativeSlide),
                  child: const Text('Relative'),
                ),
                TextButton(
                  onPressed: () =>
                      HomeBannerNavigation.handleTap(context, noLinkSlide),
                  child: const Text('NoLink'),
                ),
                TextButton(
                  onPressed: () =>
                      HomeBannerNavigation.handleTap(context, badDeepLinkType),
                  child: const Text('BadDeepLink'),
                ),
                TextButton(
                  onPressed: () =>
                      HomeBannerNavigation.handleTap(context, externalSlide),
                  child: const Text('External'),
                ),
                TextButton(
                  onPressed: () =>
                      HomeBannerNavigation.handleTap(context, validSlide),
                  child: const Text('ValidSlide'),
                ),
              ],
            ),
          ),
        ),
      );

      // Relative URL without deep_link -> strict no-op
      await tester.tap(find.text('Relative'));
      await tester.pumpAndSettle();
      expect(routes, isEmpty);
      expect(externalUris, isEmpty);

      // type: none -> strict no-op
      await tester.tap(find.text('NoLink'));
      await tester.pumpAndSettle();
      expect(routes, isEmpty);
      expect(externalUris, isEmpty);

      // Malformed deep_link -> strict no-op
      await tester.tap(find.text('BadDeepLink'));
      await tester.pumpAndSettle();
      expect(routes, isEmpty);
      expect(externalUris, isEmpty);

      // External https link with deep_link == null -> launches browser
      await tester.tap(find.text('External'));
      await tester.pumpAndSettle();
      expect(routes, isEmpty);
      expect(externalUris, [Uri.parse('https://partner.example/offer')]);

      // Valid in-app deep_link -> navigates in-app
      await tester.tap(find.text('ValidSlide'));
      await tester.pumpAndSettle();
      expect(routes, [AppRoutes.categoryScreen]);
    },
  );

  testWidgets(
    'AppNavigator.openDeepLink routes all §5c/§6 account, portal, billing, support, legal, and content screens',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      await AppPreferences.init();
      await AppPreferences().setLoggedIn(true);
      final routes = <String?>[];
      final args = <Object?>[];
      final externalUris = <Uri>[];
      AppNavigator.externalUrlLauncher = (uri) async {
        externalUris.add(uri);
        return true;
      };
      addTearDown(() async {
        AppNavigator.externalUrlLauncher = null;
        AppNavigator.clearPendingDeepLinkAfterLogin();
        await AppPreferences().setLoggedIn(false);
      });

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.navigatorKey,
          onGenerateRoute: (settings) {
            routes.add(settings.name);
            args.add(settings.arguments);
            return MaterialPageRoute(builder: (_) => const Scaffold());
          },
          home: const Scaffold(),
        ),
      );

      bool open(String screen, [Map<String, dynamic> params = const {}]) =>
          AppNavigator.openDeepLink(
            {'type': 'screen', 'screen': screen, 'params': params},
            replaceRoot: false,
          );

      expect(open('workspace'), isTrue);
      expect(routes.last, AppRoutes.profile);

      expect(open('settings'), isTrue);
      expect(routes.last, AppRoutes.editProfile);

      expect(open('notification_preferences'), isTrue);
      expect(routes.last, AppRoutes.notifications);
      expect((args.last as Map)['open_preferences'], isTrue);

      expect(open('saved_reels'), isTrue);
      expect(routes.last, AppRoutes.savedReels);

      expect(open('following'), isTrue);
      expect(routes.last, AppRoutes.followingBusinesses);

      expect(open('portal_reels'), isTrue);
      expect(routes.last, AppRoutes.myReels);

      expect(
        open('reel_create', {
          'intent': 'sale',
          'category': 'vehicles',
          'make': 'toyota',
        }),
        isTrue,
      );
      expect(routes.last, AppRoutes.reelPublish);
      expect((args.last as Map)['intent'], 'sale');
      expect((args.last as Map)['category'], 'vehicles');
      expect((args.last as Map)['make'], 'toyota');

      expect(open('reel_edit', {'slug': 'my-reel'}), isTrue);
      expect(routes.last, AppRoutes.reelPublish);
      expect((args.last as Map)['reel_id'], 'my-reel');
      expect(open('reel_edit'), isFalse);

      expect(open('business_portal_profile', {'mode': 'edit'}), isTrue);
      expect(routes.last, AppRoutes.businessManagement);
      expect((args.last as Map)['tab'], 0);
      expect((args.last as Map)['mode'], 'edit');

      expect(open('business_portal_create'), isTrue);
      expect(routes.last, AppRoutes.createBusinessProfile);

      expect(open('business_publish'), isTrue);
      expect(routes.last, AppRoutes.businessManagement);
      expect((args.last as Map)['action'], 'publish');

      expect(open('business_branches'), isTrue);
      expect(routes.last, AppRoutes.businessManagement);
      expect((args.last as Map)['tab'], 1);

      expect(open('business_verification'), isTrue);
      expect(routes.last, AppRoutes.businessVerification);

      expect(open('business_portal_leads'), isTrue);
      expect(routes.last, AppRoutes.leads);

      expect(open('seller_portal_leads'), isTrue);
      expect(routes.last, AppRoutes.leads);

      expect(open('support_create'), isTrue);
      expect(routes.last, AppRoutes.newSupportRequest);

      expect(open('billing_checkout', {'plan': 'pro-monthly'}), isTrue);
      expect(routes.last, AppRoutes.plansAndPricing);
      expect((args.last as Map)['plan'], 'pro-monthly');

      expect(open('billing_manual_pay', {'payment_id': 42}), isTrue);
      expect(routes.last, AppRoutes.billingManualPay);
      expect((args.last as Map)['payment_id'], 42);

      expect(open('legal', {'page': 'privacy'}), isTrue);
      expect(routes.last, AppRoutes.privacyPolicy);

      expect(open('legal', {'page': 'terms'}), isTrue);
      expect(routes.last, AppRoutes.termsOfUse);

      expect(open('contact'), isTrue);
      expect(routes.last, AppRoutes.contactUs);

      expect(open('seller', {'public_id': 'u_abc123'}), isTrue);
      expect(routes.last, AppRoutes.sellerProfile);
      expect((args.last as Map)['public_id'], 'u_abc123');

      expect(open('blog'), isTrue);
      expect(externalUris.last.path, '/blogs');

      expect(open('blog_post', {'slug': 'oil-guide'}), isTrue);
      expect(externalUris.last.path, '/blogs/oil-guide');
      expect(open('blog_post'), isFalse);

      expect(open('cms_page', {'slug': 'about-roadik'}), isTrue);
      expect(externalUris.last.path, '/page/about-roadik');
      expect(open('cms_page'), isFalse);

      expect(open('unknown_future_screen'), isFalse);
    },
  );

  testWidgets('HomeDynamicSection skips unknown section types cleanly', (
    tester,
  ) async {
    final unknownSection = HomeSection.fromJson({
      'id': 'future_1',
      'type': 'future_unknown_block',
      'display_mode': 'grid',
      'title': 'Future',
      'data': {'items': [{'id': 1}]},
    });
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: HomeDynamicSection(section: unknownSection))),
    );
    expect(find.byType(Padding), findsNothing);
    expect(find.byType(Container), findsNothing);
  });

  testWidgets(
    'AppNavigator.openDeepLink redirects auth-required screens to login when logged out and resumes after login',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      await AppPreferences.init();
      await AppPreferences().setLoggedIn(false);
      AppNavigator.clearPendingDeepLinkAfterLogin();
      addTearDown(() async {
        AppNavigator.clearPendingDeepLinkAfterLogin();
        await AppPreferences().setLoggedIn(false);
      });

      final routes = <String?>[];
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.navigatorKey,
          onGenerateRoute: (settings) {
            routes.add(settings.name);
            return MaterialPageRoute(builder: (_) => const Scaffold());
          },
          home: const Scaffold(),
        ),
      );

      final handled = AppNavigator.openDeepLink({
        'type': 'screen',
        'screen': 'chat',
        'params': {'reference': 'LED-LOGIN-1'},
      });

      expect(handled, isTrue);
      expect(routes, [AppRoutes.login]);
      expect(AppNavigator.hasPendingDeepLinkAfterLogin, isTrue);

      await AppPreferences().setLoggedIn(true);
      expect(AppNavigator.consumePendingDeepLinkAfterLogin(), isTrue);
      expect(routes.last, AppRoutes.chatDetail);
      expect(AppNavigator.hasPendingDeepLinkAfterLogin, isFalse);
    },
  );
}
