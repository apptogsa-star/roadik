import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';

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
}
