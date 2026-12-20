import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/sharing/data/native_map_share_bridge.dart';
import 'package:roadik/core/sharing/presentation/incoming_map_share_host.dart';
import 'package:roadik/core/sharing/presentation/map_share_readiness.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/injection_container.dart';
import 'chat_location_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });
  testWidgets('session expiry keeps the native link until login returns', (
    tester,
  ) async {
    sl.registerSingleton<LeadChatApi>(SharingTestApi());
    await AppPreferences().setLoggedIn(true);
    MapShareReadiness.ready.value = false;
    var acknowledged = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NativeMapShareBridge.channel, (call) async {
          if (call.method == 'getPendingShare') {
            return acknowledged
                ? null
                : {
                    'id': 'share-expired',
                    'text': 'https://maps.app.goo.gl/live-token',
                  };
          }
          if (call.method == 'ackShare') {
            acknowledged = true;
          }
          return null;
        });
    addTearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NativeMapShareBridge.channel, null);
      MapShareReadiness.ready.value = false;
      await sl.reset();
    });
    await tester.pumpWidget(
      chatLocationTestApp(
        const SizedBox(),
        navigatorKey: AppNavigator.navigatorKey,
        builder: (_, child) => IncomingMapShareHost(child: child!),
      ),
    );
    MapShareReadiness.ready.value = true;
    await tester.pumpAndSettle();
    expect(find.text('Send location to'), findsOneWidget);
    await AppPreferences().setLoggedIn(false);
    AppNavigator.navigatorKey.currentState!.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Login')),
      ),
      (_) => false,
    );
    await tester.pumpAndSettle();
    expect(acknowledged, isFalse);
    await AppPreferences().setLoggedIn(true);
    MapShareReadiness.ready.value = false;
    MapShareReadiness.ready.value = true;
    await tester.pumpAndSettle();
    expect(find.text('Send location to'), findsOneWidget);
    AppNavigator.navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(acknowledged, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
