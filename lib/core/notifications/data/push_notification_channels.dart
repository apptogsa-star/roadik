import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../domain/push_notification_policy.dart';

class PushNotificationChannels {
  const PushNotificationChannels._();

  static const general = AndroidNotificationChannel(
    'roadik_general_v1',
    'App notifications',
    description: 'General Roadik updates',
    importance: Importance.max,
    sound: RawResourceAndroidNotificationSound('roadik_notification'),
    enableVibration: true,
    enableLights: true,
  );
  static const chat = AndroidNotificationChannel(
    'roadik_chat_v1',
    'Messages',
    description: 'Incoming chat messages',
    importance: Importance.max,
    sound: RawResourceAndroidNotificationSound('roadik_chat'),
    enableVibration: true,
    enableLights: true,
  );
  // Android channel sounds cannot change after creation. This is the silent
  // variant of General, not a third user-facing sound preference.
  static const generalSilent = AndroidNotificationChannel(
    'roadik_general_silent_v1',
    'App notifications (silent)',
    description: 'General Roadik updates with app sound disabled',
    importance: Importance.max,
    playSound: false,
    enableVibration: true,
    enableLights: true,
  );

  static Future<void> create(FlutterLocalNotificationsPlugin plugin) async {
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    for (final channel in [general, chat, generalSilent]) {
      await android?.createNotificationChannel(channel);
    }
  }

  static NotificationDetails details(PushNotificationPolicy policy) {
    final isChat = policy.kind == PushNotificationKind.chat;
    final channel = isChat
        ? chat
        : (policy.playSound ? general : generalSilent);
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        icon: 'ic_stat_notification',
        color: AppColors.roadikYellow,
        importance: Importance.max,
        priority: Priority.max,
        sound: channel.sound,
        playSound: policy.playSound,
        enableVibration: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentBanner: true,
        presentList: true,
        presentSound: policy.playSound,
        sound: policy.playSound
            ? (isChat ? 'roadik_chat.wav' : 'roadik_notification.wav')
            : null,
      ),
    );
  }
}
