import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/app_config/app_update_service.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';

void main() {
  AppUpdateService buildService({
    required Future<int?> Function() buildNumberProvider,
    required Map<String, int> store,
    required DateTime Function() clock,
  }) {
    return AppUpdateService(
      buildNumberProvider: buildNumberProvider,
      readInt: (key) => store[key],
      writeInt: (key, value) async {
        store[key] = value;
        return true;
      },
      clock: clock,
    );
  }

  group('AppUpdateConfig parsing & platform isolation', () {
    test('HomePayload.fromJson parses app_update including numeric strings', () {
      final payload = HomePayload.fromJson({
        'status': true,
        'data': {
          'schema_version': 2,
          'sections': const [],
          'app_update': {
            'android': {
              'min_supported_build': '2',
              'latest_build': '5',
              'latest_version': '1.2.0',
              'message_ar': 'تحديث مهم',
              'message_en': 'Important update',
            },
            'ios': {
              'min_supported_build': 1,
              'latest_build': 3,
              'latest_version': '1.1.0',
              'store_url': 'https://apps.apple.com/app/id123456',
            },
          },
        },
      });

      final android = payload.appUpdate?.forPlatform(TargetPlatform.android);
      final ios = payload.appUpdate?.forPlatform(TargetPlatform.iOS);

      expect(android?.minSupportedBuild, 2);
      expect(android?.latestBuild, 5);
      expect(android?.latestVersion, '1.2.0');
      expect(
        android?.resolveStoreUri(platform: TargetPlatform.android).toString(),
        AppUpdatePlatformConfig.defaultAndroidStoreUrl,
      );
      expect(android?.localizedMessage('ar'), 'تحديث مهم');
      expect(android?.localizedMessage('en'), 'Important update');

      expect(ios?.minSupportedBuild, 1);
      expect(ios?.latestBuild, 3);
      expect(
        ios?.resolveStoreUri(platform: TargetPlatform.iOS).toString(),
        'https://apps.apple.com/app/id123456',
      );
    });

    test('tryFromJson fails open on null or malformed payloads', () {
      expect(AppUpdateConfig.tryFromJson(null), isNull);
      expect(AppUpdateConfig.tryFromJson('invalid'), isNull);
      expect(AppUpdateConfig.tryFromJson(const []), isNull);
      expect(AppUpdateConfig.tryFromJson({'other': {}}), isNull);
      expect(
        AppUpdateConfig.tryFromJson({'android': 'not-a-map', 'ios': 42}),
        isNull,
      );
    });

    test('isolates Android and iOS configs strictly', () {
      final config = AppUpdateConfig.tryFromJson({
        'android': {'min_supported_build': 10, 'latest_build': 12},
      });

      expect(config?.forPlatform(TargetPlatform.android)?.latestBuild, 12);
      expect(config?.forPlatform(TargetPlatform.iOS), isNull);
    });
  });

  group('AppUpdateService evaluation & 24h dismiss logic', () {
    test('returns forceRequired when currentBuild < minSupportedBuild and ignores 24h dismiss', () async {
      final now = DateTime.utc(2026, 5, 1, 12);
      final store = <String, int>{
        AppUpdateService.dismissedBuildKey: 5,
        AppUpdateService.dismissedAtMsKey: now.millisecondsSinceEpoch,
      };
      final service = buildService(
        buildNumberProvider: () async => 2,
        store: store,
        clock: () => now,
      );

      final config = AppUpdateConfig.tryFromJson({
        'android': {'min_supported_build': 3, 'latest_build': 5},
      });

      final result = await service.evaluate(
        config,
        platform: TargetPlatform.android,
      );

      expect(result.status, AppUpdateStatus.forceRequired);
      expect(result.isForceRequired, isTrue);
      expect(result.currentBuild, 2);
    });

    test('returns optionalAvailable, suppresses for 24h after dismiss, then re-triggers after 24h', () async {
      var now = DateTime.utc(2026, 5, 1, 10);
      final store = <String, int>{};
      final service = buildService(
        buildNumberProvider: () async => 3,
        store: store,
        clock: () => now,
      );

      final config = AppUpdateConfig.tryFromJson({
        'android': {'min_supported_build': 2, 'latest_build': 5},
      });

      final initial = await service.evaluate(
        config,
        platform: TargetPlatform.android,
      );
      expect(initial.status, AppUpdateStatus.optionalAvailable);

      await service.dismissOptionalUpdate(5);

      now = now.add(const Duration(hours: 23, minutes: 59));
      final suppressed = await service.evaluate(
        config,
        platform: TargetPlatform.android,
      );
      expect(suppressed.status, AppUpdateStatus.upToDate);

      now = now.add(const Duration(minutes: 2));
      final expired = await service.evaluate(
        config,
        platform: TargetPlatform.android,
      );
      expect(expired.status, AppUpdateStatus.optionalAvailable);
    });

    test('re-triggers optional update when newer latest_build > dismissed_update_build arrives', () async {
      final now = DateTime.utc(2026, 5, 1, 10);
      final store = <String, int>{};
      final service = buildService(
        buildNumberProvider: () async => 3,
        store: store,
        clock: () => now,
      );

      await service.dismissOptionalUpdate(5);

      final newerConfig = AppUpdateConfig.tryFromJson({
        'android': {'min_supported_build': 2, 'latest_build': 6},
      });

      final result = await service.evaluate(
        newerConfig,
        platform: TargetPlatform.android,
      );
      expect(result.status, AppUpdateStatus.optionalAvailable);
    });

    test('returns upToDate when currentBuild >= latestBuild', () async {
      final service = buildService(
        buildNumberProvider: () async => 5,
        store: <String, int>{},
        clock: () => DateTime.utc(2026, 5, 1, 10),
      );

      final config = AppUpdateConfig.tryFromJson({
        'android': {'min_supported_build': 2, 'latest_build': 5},
      });

      final result = await service.evaluate(
        config,
        platform: TargetPlatform.android,
      );
      expect(result.status, AppUpdateStatus.upToDate);
    });

    test('fails open when config is null, platform block missing, or PackageInfo throws', () async {
      final service = buildService(
        buildNumberProvider: () async => throw Exception('PackageInfo failed'),
        store: <String, int>{},
        clock: () => DateTime.utc(2026, 5, 1, 10),
      );

      final validConfig = AppUpdateConfig.tryFromJson({
        'android': {'min_supported_build': 10, 'latest_build': 12},
      });

      expect(
        (await service.evaluate(null, platform: TargetPlatform.android)).status,
        AppUpdateStatus.upToDate,
      );
      expect(
        (await service.evaluate(validConfig, platform: TargetPlatform.iOS))
            .status,
        AppUpdateStatus.upToDate,
      );
      expect(
        (await service.evaluate(validConfig, platform: TargetPlatform.android))
            .status,
        AppUpdateStatus.upToDate,
      );
    });

    test('enforces Android vs iOS isolation during evaluation', () async {
      final service = buildService(
        buildNumberProvider: () async => 2,
        store: <String, int>{},
        clock: () => DateTime.utc(2026, 5, 1, 10),
      );

      final config = AppUpdateConfig.tryFromJson({
        'android': {'min_supported_build': 5, 'latest_build': 6},
        'ios': {'min_supported_build': 1, 'latest_build': 2},
      });

      expect(
        (await service.evaluate(config, platform: TargetPlatform.android))
            .status,
        AppUpdateStatus.forceRequired,
      );
      expect(
        (await service.evaluate(config, platform: TargetPlatform.iOS)).status,
        AppUpdateStatus.upToDate,
      );
    });

    test('fails open on iOS when store_url is missing even if force update is configured', () async {
      final service = buildService(
        buildNumberProvider: () async => 1,
        store: <String, int>{},
        clock: () => DateTime.utc(2026, 5, 1, 10),
      );

      final configWithoutIosUrl = AppUpdateConfig.tryFromJson({
        'ios': {'min_supported_build': 5, 'latest_build': 6},
      });
      final configWithIosUrl = AppUpdateConfig.tryFromJson({
        'ios': {
          'min_supported_build': 5,
          'latest_build': 6,
          'store_url': 'https://apps.apple.com/app/id123456789',
        },
      });

      expect(
        (await service.evaluate(
          configWithoutIosUrl,
          platform: TargetPlatform.iOS,
        )).status,
        AppUpdateStatus.upToDate,
      );
      expect(
        (await service.evaluate(
          configWithIosUrl,
          platform: TargetPlatform.iOS,
        )).status,
        AppUpdateStatus.forceRequired,
      );
    });
  });
}
