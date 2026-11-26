import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/map/data/map_branches_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test(
    'GeoJSON uses longitude before latitude and keeps business slug',
    () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, 'map/branches');
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'type': 'FeatureCollection',
                  'features': [
                    {
                      'type': 'Feature',
                      'geometry': {
                        'type': 'Point',
                        'coordinates': [31.2, 30.3],
                      },
                      'properties': {
                        'branch_id': 9,
                        'branch_name': 'Downtown',
                        'business_name': 'Roadik Care',
                        'business_slug': 'roadik-care',
                        'category': 'Care',
                        'city': 'Cairo',
                        'has_phone': true,
                        'phone': null,
                      },
                    },
                  ],
                },
              ),
            );
          },
        ),
      );
      final branches = await MapBranchesApi(
        apiClient: ApiClient(dio: dio),
      ).getBranches(locale: 'ar');
      expect(branches.single.latitude, 30.3);
      expect(branches.single.longitude, 31.2);
      expect(branches.single.businessSlug, 'roadik-care');
      expect(branches.single.phone, isNull);
    },
  );
}
