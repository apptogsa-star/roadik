enum PushNotificationKind { general, chat }

class PushNotificationPolicy {
  const PushNotificationPolicy({
    required this.kind,
    required this.playSound,
    required this.showBanner,
  });

  final PushNotificationKind kind;
  final bool playSound;
  final bool showBanner;

  static bool isChat(Map<String, dynamic> data) {
    final type = (data['type'] ?? data['notification_type'])?.toString();
    if (const {
      'lead_message_received',
      'chat_message',
      'chat_message_received',
    }.contains(type)) {
      return true;
    }
    // The first chat message can also create the lead itself.
    if (type == 'lead_received' && data['channel'] == 'chat') return true;
    // A lead reference also belongs to phone/status notifications. It does not
    // make a notification an incoming message.
    return (type == null || type.isEmpty) && data['channel'] == 'chat';
  }

  factory PushNotificationPolicy.forMessage(
    Map<String, dynamic> data, {
    required bool generalSoundEnabled,
    required bool activeConversation,
  }) {
    final chat = isChat(data);
    return PushNotificationPolicy(
      kind: chat ? PushNotificationKind.chat : PushNotificationKind.general,
      playSound: chat || generalSoundEnabled,
      showBanner: !(chat && activeConversation),
    );
  }
}

/// Limit retained IDs and ignore duplicate FCM deliveries within this isolate.
class PushDeliveryTracker {
  final Set<String> _ids = {};

  bool accept(String? messageId) {
    if (messageId == null || messageId.isEmpty) return true;
    if (!_ids.add(messageId)) return false;
    if (_ids.length > 128) _ids.remove(_ids.first);
    return true;
  }
}
