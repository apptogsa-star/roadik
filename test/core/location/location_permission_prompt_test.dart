import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/location/presentation/location_permission_prompt.dart';
import '../../features/map/map_filter_test_app.dart';
import 'location_test_fakes.dart';

void main() {
  late FakeLocationRepository repository;
  LocationAccess? result;

  Future<void> mount(WidgetTester tester, {String locale = 'ar'}) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      mapTestApp(
        Builder(
          builder: (context) => TextButton(
            key: const Key('request-location'),
            onPressed: () async {
              result = await LocationPermissionPrompt.request(
                context,
                repository: repository,
              );
            },
            child: const Text('Nearby'),
          ),
        ),
        locale: Locale(locale),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('request-location')));
    await tester.pumpAndSettle();
  }

  setUp(() {
    repository = FakeLocationRepository()
      ..result = const LocationAccess(LocationAccessStatus.settingsRequired);
    result = null;
  });

  testWidgets('ordinary denial continues without a settings dialog', (
    tester,
  ) async {
    repository.result = const LocationAccess(LocationAccessStatus.denied);
    await mount(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(result?.status, LocationAccessStatus.denied);
    expect(repository.appSettings, 0);
  });

  for (final locale in ['ar', 'en']) {
    testWidgets(
      '$locale settings are optional, with no never-ask-again option',
      (tester) async {
        await mount(tester, locale: locale);
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(
          find.text(
            locale == 'ar' ? 'فتح إعدادات التطبيق' : 'Open app settings',
          ),
          findsOneWidget,
        );
        expect(find.byType(Checkbox), findsNothing);
        expect(repository.appSettings, 0);
        expect(repository.requests, [LocationRequest.userAction]);
        await tester.tap(find.byKey(const Key('location-settings-cancel')));
        await tester.pumpAndSettle();
        expect(result?.status, LocationAccessStatus.settingsRequired);
        expect(repository.appSettings, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'returning from app settings rechecks and completes the original action',
    (tester) async {
      await mount(tester);
      await tester.tap(find.byKey(const Key('location-settings-open')));
      await tester.pump();
      expect(repository.appSettings, 1);
      expect(repository.requests.length, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      repository.result = LocationAccess.available(locationFix());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(result?.location?.latitude, 30.0444);
      expect(repository.requests, [
        LocationRequest.userAction,
        LocationRequest.passive,
      ]);
    },
  );

  testWidgets(
    'GPS off opens service settings and can request permission after return',
    (tester) async {
      repository.result = const LocationAccess(
        LocationAccessStatus.serviceDisabled,
      );
      await mount(tester, locale: 'en');
      expect(find.text('Open location settings'), findsOneWidget);
      await tester.tap(find.byKey(const Key('location-settings-open')));
      await tester.pump();
      expect(repository.locationSettings, 1);
      expect(repository.appSettings, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      repository.result = LocationAccess.available(locationFix());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(repository.requests.last, LocationRequest.userAction);
      expect(result?.location, isNotNull);
    },
  );

  testWidgets(
    'failed settings launch leaves cancel available and permits retry',
    (tester) async {
      repository.opensSettings = false;
      await mount(tester, locale: 'en');
      await tester.tap(find.byKey(const Key('location-settings-open')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Could not open settings. You can open them in phone settings.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextButton>(find.byKey(const Key('location-settings-open')))
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.byKey(const Key('location-settings-cancel')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    },
  );
}
