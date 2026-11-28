import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test('POST report routes correctly for reel, business, and seller', () async {
    final dio = Dio();
    final api = FeedApi(apiClient: ApiClient(dio: dio));
    String? lastPath;
    dynamic lastData;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          lastPath = options.path;
          lastData = options.data;
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'status': true, 'message': 'تم تسجيل البلاغ'},
            ),
          );
        },
      ),
    );

    // 1. Reel report
    final res1 = await api.submitReport(
      target: ContentReportTarget.reel,
      targetSlugOrId: 'reel-xyz',
      reason: 'offensive',
      note: 'Spam comment',
    );
    expect(lastPath, 'reels/reel-xyz/report');
    expect(lastData, {'reason': 'offensive', 'note': 'Spam comment'});
    expect(res1.success, isTrue);

    // 2. Business report
    final res2 = await api.submitReport(
      target: ContentReportTarget.business,
      targetSlugOrId: 'auto-repair',
      reason: 'fraud',
    );
    expect(lastPath, 'businesses/auto-repair/report');
    expect(lastData, {'reason': 'fraud'});
    expect(res2.success, isTrue);

    // 3. Seller report
    final res3 = await api.submitReport(
      target: ContentReportTarget.seller,
      targetSlugOrId: 'seller-123',
      reason: 'misleading',
    );
    expect(lastPath, 'sellers/seller-123/report');
    expect(lastData, {'reason': 'misleading'});
    expect(res3.success, isTrue);
  });
}
