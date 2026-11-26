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

  test('FCM disabled status prevents push setup', () async {
    final dio = Dio();
    final service = FcmService(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, AppEndPoints.pushStatusEndPoint);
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

    expect(await service.isPushEnabledOnServer(), isFalse);
  });
}
