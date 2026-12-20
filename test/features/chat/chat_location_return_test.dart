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
import 'package:roadik/features/chat/presentation/pages/chat_screen.dart';
import 'package:roadik/features/chat/presentation/widgets/chat_location_actions.dart';
import 'package:roadik/injection_container.dart';
import 'chat_location_test_helpers.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
    await AppPreferences().setLoggedIn(true);
  });
  tearDown(() async {
    MapShareReadiness.ready.value = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NativeMapShareBridge.channel, null);
    await sl.reset();
  });

  for (final keepDraft in [false, true]) {
    testWidgets('Maps return reuses thread; keep draft=$keepDraft', (
      tester,
    ) async {
      final api = SharingTestApi();
      sl.registerSingleton<LeadChatApi>(api);
      var pending = false, acknowledged = false;
      const link = 'https://maps.app.goo.gl/live-location';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NativeMapShareBridge.channel, (call) async {
            if (call.method == 'getPendingShare' && pending && !acknowledged) {
              return {
                'id': 'warm',
                'text': link,
                'preferredReference': 'chat-1',
              };
            }
            if (call.method == 'ackShare') acknowledged = true;
            return null;
          });
      MapShareReadiness.ready.value = true;
      await tester.pumpWidget(
        chatLocationTestApp(
          const ChatScreen(reference: 'chat-1'),
          navigatorKey: AppNavigator.navigatorKey,
          builder: (_, child) => IncomingMapShareHost(child: child!),
        ),
      );
      await tester.pumpAndSettle();
      final original = tester.state(find.byType(ChatScreen));
      if (keepDraft) {
        await tester.enterText(find.byType(TextField), 'Keep this draft');
      }
      pending = true;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      if (keepDraft) {
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Send location to'), findsNothing);
      expect(tester.state(find.byType(ChatScreen)), same(original));
      expect(
        find.widgetWithText(TextField, keepDraft ? 'Keep this draft' : link),
        findsOneWidget,
      );
      expect(api.sent, isEmpty);
      expect(acknowledged, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets(
    'live action opens the official sharing shortcut after confirmation',
    (tester) async {
      Uri? opened;
      String? preferred;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NativeMapShareBridge.channel, (call) async {
            if (call.method == 'preferChat') {
              preferred = call.arguments['reference'] as String?;
            }
            return null;
          });
      await tester.pumpWidget(
        chatLocationTestApp(
          ChatLocationActions(
            reference: 'chat-1',
            onLocation: (_) {},
            openMaps: (uri) async {
              opened = uri;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Location'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('chat-share-location')));
      await tester.pumpAndSettle();
      expect(find.text('Live location via Google Maps'), findsOneWidget);
      await tester.tap(find.text('Live location via Google Maps'));
      await tester.pumpAndSettle();
      expect(opened, isNull);
      await tester.tap(find.text('Open Google Maps'));
      await tester.pumpAndSettle();
      expect(opened.toString(), 'https://g.co/sharelocation');
      expect(preferred, 'chat-1');
    },
  );
}
