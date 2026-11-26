import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/presentation/business_follow_coordinator.dart';
import 'package:roadik/features/reels/data/feed_api.dart';

class _FakeFollowApi extends FeedApi {
  _FakeFollowApi() : super(apiClient: ApiClient(dio: Dio()));
  final calls = <String>[];

  @override
  Future<FeedToggleResult> setFollowing({
    required String businessSlug,
    required bool follow,
  }) async {
    calls.add('$businessSlug:$follow');
    return const FeedToggleResult(active: true);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test('guest follow is sent once after login', () async {
    final coordinator = BusinessFollowCoordinator();
    final api = _FakeFollowApi();
    coordinator.defer('auto-care');
    expect(coordinator.pendingBusinessSlug, 'auto-care');
    expect(await coordinator.resume('auto-care', api), isTrue);
    expect(await coordinator.resume('auto-care', api), isFalse);
    expect(api.calls, ['auto-care:true']);
  });
}
