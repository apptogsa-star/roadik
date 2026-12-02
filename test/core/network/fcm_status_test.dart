import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  setUp(() async {
    await AppPreferences().clearAuthSession();
  });

  test('FCM disabled status prevents push setup', () async {
    final dio = Dio();
    final requests = <RequestOptions>[];
    final service = FcmService(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {'fcm_enabled': false},
              },
            ),
          );
        },
      ),
    );

    await AppPreferences().saveToken('sanctum_token_123');
    await AppPreferences().setLoggedIn(true);

    expect(await service.isPushEnabledOnServer(), isFalse);
    await service.registerDeviceTokenForTesting(
      'fcm_device_token_abcdefghijklmnopqrstuvwxyz_123456',
      appVersion: '1.0.0',
    );
    expect(
      requests.where((r) => r.path == AppEndPoints.pushTokensEndPoint),
      isEmpty,
    );
  });

  test(
    'FCM enabled status posts token with Bearer auth and deduplicates concurrent/repeat calls',
    () async {
      final dio = Dio();
      final requests = <RequestOptions>[];
      final service = FcmService(apiClient: ApiClient(dio: dio));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            requests.add(options);
            if (options.path == AppEndPoints.pushStatusEndPoint) {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'status': true,
                    'data': {'fcm_enabled': true},
                  },
                ),
              );
              return;
            }
            if (options.path == AppEndPoints.pushTokensEndPoint) {
              await Future<void>.delayed(const Duration(milliseconds: 25));
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 201,
                  data: {'status': true, 'message': 'Device registered'},
                ),
              );
              return;
            }
            handler.next(options);
          },
        ),
      );

      const sampleFcmToken = 'fcm_device_token_abcdefghijklmnopqrstuvwxyz_123456';
      await AppPreferences().saveToken('sanctum_token_123');
      await AppPreferences().setLoggedIn(true);

      await Future.wait([
        service.registerDeviceTokenForTesting(
          sampleFcmToken,
          appVersion: '1.0.0',
        ),
        service.registerDeviceTokenForTesting(
          sampleFcmToken,
          appVersion: '1.0.0',
        ),
      ]);
      // Subsequent call in same session with unchanged auth/FCM tokens is deduplicated.
      await service.registerDeviceTokenForTesting(
        sampleFcmToken,
        appVersion: '1.0.0',
      );

      final postRequests = requests
          .where((r) => r.path == AppEndPoints.pushTokensEndPoint)
          .toList();
      expect(postRequests, hasLength(1));
      expect(postRequests.single.headers['Authorization'], 'Bearer sanctum_token_123');
      expect(postRequests.single.data, {
        'token': sampleFcmToken,
        'platform': 'android',
        'app_version': '1.0.0',
      });
    },
  );
}
