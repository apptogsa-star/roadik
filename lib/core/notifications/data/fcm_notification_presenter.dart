import 'dart:convert';
import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../audio/data/asset_sound_player.dart';
import '../../audio/data/sound_preferences.dart';
import '../../audio/domain/app_sound_player.dart';
import '../../audio/domain/sound_preferences_repository.dart';
import '../domain/push_notification_policy.dart';
import 'push_notification_channels.dart';

/// Only FcmService calls this presenter. REST inbox/chat reads stay silent.
class FcmNotificationPresenter {
  FcmNotificationPresenter({
    required this.plugin,
    AppSoundPlayer? player,
    this.preferences = const SoundPreferences(),
  }) : _player = player ?? AssetSoundPlayer();

  final FlutterLocalNotificationsPlugin plugin;
  final SoundPreferencesRepository preferences;
  final AppSoundPlayer _player;

  Future<void> show(
    RemoteMessage message, {
    bool activeConversation = false,
  }) async {
    try {
      final policy = PushNotificationPolicy.forMessage(
        message.data,
        generalSoundEnabled: await preferences.generalSoundEnabled(),
        activeConversation: activeConversation,
      );
      if (!policy.showBanner) {
        // No banner over the open conversation, but incoming FCM still sounds.
        await _player.playToCompletion(AppSound.chat);
        return;
      }
      await plugin.show(
        id:
            (message.messageId?.hashCode ??
                DateTime.now().millisecondsSinceEpoch) &
            0x7fffffff,
        title: message.notification?.title ?? _title(message.data),
        body: message.notification?.body ?? _body(message.data),
        notificationDetails: PushNotificationChannels.details(policy),
        payload: jsonEncode(message.data),
      );
    } catch (error, trace) {
      log(
        'Unable to present an incoming FCM notification: $error',
        stackTrace: trace,
      );
    }
  }

  String _title(Map<String, dynamic> data) {
    final supplied = data['title']?.toString();
    if (supplied != null && supplied.isNotEmpty) return supplied;
    return PushNotificationPolicy.isChat(data) ? 'رسالة جديدة' : 'إشعار جديد';
  }

  String _body(Map<String, dynamic> data) {
    final supplied = (data['body'] ?? data['message'])?.toString();
    if (supplied != null && supplied.isNotEmpty) return supplied;
    return PushNotificationPolicy.isChat(data)
        ? 'وصلتك رسالة جديدة على روديك.'
        : 'لديك إشعار جديد من روديك.';
  }

  Future<void> dispose() => _player.dispose();
}
