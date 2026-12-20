import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/audio/data/sound_preferences.dart';
import 'package:roadik/core/audio/domain/app_sound_player.dart';
import 'package:roadik/core/notifications/data/fcm_notification_presenter.dart';
import 'package:roadik/core/notifications/data/push_notification_channels.dart';
import 'package:roadik/core/notifications/domain/push_notification_policy.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Plugin implements FlutterLocalNotificationsPlugin {
  final displayed = <NotificationDetails>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) async {
    displayed.add(notificationDetails!);
  }
}

class _Player implements AppSoundPlayer {
  final played = <AppSound>[];
  @override
  Future<void> playToCompletion(AppSound sound) async => played.add(sound);
  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const preferences = SoundPreferences();
  late _Plugin plugin;
  late _Player player;
  late FcmNotificationPresenter presenter;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    plugin = _Plugin();
    player = _Player();
    presenter = FcmNotificationPresenter(plugin: plugin, player: player);
  });
  tearDown(() => presenter.dispose());

  test('normal FCM uses the supplied custom sound by default', () async {
    await presenter.show(const RemoteMessage(data: {'type': 'reel_liked'}));
    final details = plugin.displayed.single;
    expect(details.android!.channelId, PushNotificationChannels.general.id);
    expect(
      details.android!.sound,
      const RawResourceAndroidNotificationSound('roadik_notification'),
    );
    expect(details.iOS!.sound, 'roadik_notification.wav');
    expect(details.iOS!.presentSound, isTrue);
    expect(player.played, isEmpty); // Native notification owns this sound.
  });

  test('normal FCM remains visible but silent when switched off', () async {
    await preferences.setGeneralSoundEnabled(false);
    await presenter.show(const RemoteMessage(data: {'type': 'reel_liked'}));
    final details = plugin.displayed.single;
    expect(
      details.android!.channelId,
      PushNotificationChannels.generalSilent.id,
    );
    expect(details.android!.playSound, isFalse);
    expect(details.iOS!.presentSound, isFalse);
    expect(details.iOS!.sound, isNull);
    expect(player.played, isEmpty);
  });

  test(
    'new chat FCM ignores the general sound switch and plays once natively',
    () async {
      await preferences.setGeneralSoundEnabled(false);
      await presenter.show(
        const RemoteMessage(
          data: {'type': 'lead_message_received', 'lead_reference': 'L1'},
        ),
      );
      final details = plugin.displayed.single;
      expect(details.android!.channelId, PushNotificationChannels.chat.id);
      expect(details.android!.playSound, isTrue);
      expect(details.iOS!.sound, 'roadik_chat.wav');
      expect(player.played, isEmpty);
    },
  );

  test(
    'FCM in the open conversation plays chat without a duplicate banner',
    () async {
      await preferences.setGeneralSoundEnabled(false);
      await presenter.show(
        const RemoteMessage(
          data: {'type': 'lead_message_received', 'lead_reference': 'L1'},
        ),
        activeConversation: true,
      );
      expect(plugin.displayed, isEmpty);
      expect(player.played, [AppSound.chat]);
    },
  );

  test('first chat lead uses message sound; phone leads remain general', () async {
    await preferences.setGeneralSoundEnabled(false);
    await presenter.show(const RemoteMessage(data: {
      'type': 'lead_received', 'channel': 'chat', 'lead_reference': 'L1',
    }));
    expect(plugin.displayed.single.android!.channelId,
        PushNotificationChannels.chat.id);
    expect(plugin.displayed.single.iOS!.sound, 'roadik_chat.wav');
  });

  test(
    'phone/status lead is general, even with reference of the open chat',
    () async {
      await preferences.setGeneralSoundEnabled(false);
      await presenter.show(
        const RemoteMessage(
          data: {
            'type': 'lead_received',
            'channel': 'phone',
            'lead_reference': 'L1',
          },
        ),
        activeConversation: true,
      );
      expect(
        plugin.displayed.single.android!.channelId,
        PushNotificationChannels.generalSilent.id,
      );
      expect(player.played, isEmpty);
    },
  );

  test(
    'duplicate FCM message ID is accepted only once',
    () {
      final deliveries = PushDeliveryTracker();
      expect(deliveries.accept('fcm-1'), isTrue);
      expect(deliveries.accept('fcm-1'), isFalse);
      expect(deliveries.accept('fcm-2'), isTrue);
      expect(deliveries.accept(null), isTrue);
    },
  );
}
