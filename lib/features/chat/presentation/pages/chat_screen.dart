import 'package:flutter/material.dart';
import '../controllers/chat_screen_state.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.reference,
    this.initialSharedLocation,
  }) : isDemo = false,
       demoCounterpartyName = null,
       demoContextLabel = null,
       initialDemoMessage = null;

  const ChatScreen.demo({
    super.key,
    required String counterpartyName,
    required String contextLabel,
    required String initialMessage,
  }) : reference = '',
       initialSharedLocation = null,
       isDemo = true,
       demoCounterpartyName = counterpartyName,
       demoContextLabel = contextLabel,
       initialDemoMessage = initialMessage;

  final String reference;
  final String? initialSharedLocation;
  final bool isDemo;
  final String? demoCounterpartyName;
  final String? demoContextLabel;
  final String? initialDemoMessage;

  @override
  State<ChatScreen> createState() => ChatScreenState();
}
