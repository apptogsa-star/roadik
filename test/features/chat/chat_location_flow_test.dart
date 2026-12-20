import 'chat_location_test_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/sharing/presentation/map_share_readiness.dart';
import 'package:roadik/core/sharing/data/native_map_share_bridge.dart';
import 'package:roadik/core/sharing/presentation/incoming_map_share_host.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/features/chat/domain/entities/shared_map_link.dart';
import 'package:roadik/features/chat/presentation/pages/chat_screen.dart';
import 'package:roadik/features/chat/presentation/widgets/chat_location_actions.dart';
import 'package:roadik/features/chat/presentation/widgets/chat_location_card.dart';
import 'package:roadik/injection_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });
  tearDown(() async => sl.reset());

  testWidgets('current location requests a fresh fix and produces a draft', (
    tester,
  ) async {
    final source = LocationTestRepository();
    String? draft;
    await tester.pumpWidget(
      chatLocationTestApp(
        ChatLocationActions(
          reference: 'chat-1',
          repository: source,
          onLocation: (value) => draft = value,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chat-share-location')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send my current location'));
    await tester.pumpAndSettle();
    expect(source.requested, LocationRequest.userRefresh);
    expect(
      SharedMapLink.parse(draft!)!.uri.queryParameters['query'],
      '30.1,31.2',
    );
  });
  testWidgets('denied location does not produce a fake point', (tester) async {
    final source = LocationTestRepository()
      ..result = const LocationAccess(LocationAccessStatus.denied);
    String? draft;
    await tester.pumpWidget(
      chatLocationTestApp(
        ChatLocationActions(
          reference: 'chat-1',
          repository: source,
          onLocation: (value) => draft = value,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chat-share-location')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send my current location'));
    await tester.pumpAndSettle();
    expect(draft, isNull);
  });
  testWidgets('incoming link waits for Send and uses the existing text API', (
    tester,
  ) async {
    final api = SharingTestApi();
    sl.registerSingleton<LeadChatApi>(api);
    final link = SharedMapLink.current(30.1, 31.2).message;
    await tester.pumpWidget(
      chatLocationTestApp(
        ChatScreen(reference: 'chat-1', initialSharedLocation: link),
      ),
    );
    await tester.pumpAndSettle();
    expect(api.sent, isEmpty);
    expect(find.text('Recipient'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(api.sent, [link]);
    expect(find.byType(ChatLocationCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('location card launches the original shared URI externally', (
    tester,
  ) async {
    Uri? opened;
    final link = SharedMapLink.parse('https://maps.app.goo.gl/live-token')!;
    await tester.pumpWidget(
      chatLocationTestApp(
        ChatLocationCard(
          link: link,
          onOpen: (uri) async {
            opened = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open location'));
    await tester.pump();
    expect(opened, link.uri);
  });

  testWidgets('closed conversation cannot send an incoming location', (
    tester,
  ) async {
    final api = SharingTestApi()..open = false;
    sl.registerSingleton<LeadChatApi>(api);
    await tester.pumpWidget(
      chatLocationTestApp(
        ChatScreen(
          reference: 'chat-1',
          initialSharedLocation: SharedMapLink.current(30, 31).message,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.send_rounded), findsNothing);
    expect(find.byKey(const ValueKey('chat-share-location')), findsNothing);
    expect(api.sent, isEmpty);
  });

  testWidgets(
    'cold share waits for app readiness, selects a chat and stages a draft',
    (tester) async {
      final api = SharingTestApi();
      sl.registerSingleton<LeadChatApi>(api);
      await AppPreferences().setLoggedIn(true);
      MapShareReadiness.ready.value = false;
      final acknowledged = <String>[];
      final link = SharedMapLink.current(30, 31).message;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NativeMapShareBridge.channel, (call) async {
            if (call.method == 'getPendingShare') {
              return acknowledged.isEmpty
                  ? {'id': 'share-1', 'text': link}
                  : null;
            }
            if (call.method == 'ackShare') {
              acknowledged.add(call.arguments['id'] as String);
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(NativeMapShareBridge.channel, null);
        MapShareReadiness.ready.value = false;
      });
      await tester.pumpWidget(
        chatLocationTestApp(
          const SizedBox(),
          navigatorKey: AppNavigator.navigatorKey,
          builder: (_, child) => IncomingMapShareHost(child: child!),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Send location to'), findsNothing);
      MapShareReadiness.ready.value = true;
      await tester.pumpAndSettle();
      expect(find.text('Send location to'), findsOneWidget);
      await tester.tap(find.text('Recipient'));
      await tester.pumpAndSettle();
      expect(acknowledged, ['share-1']);
      expect(api.sent, isEmpty);
      expect(find.byType(ChatScreen), findsOneWidget);
      expect(find.widgetWithText(TextField, link), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
