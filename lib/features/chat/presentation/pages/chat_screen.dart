import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';
import 'package:roadik/features/chat/presentation/widgets/chat_composer_bar.dart';
import 'package:roadik/features/chat/presentation/widgets/chat_message_bubble.dart';
import 'package:roadik/features/chat/presentation/widgets/chat_messages_shimmer.dart';
import 'package:roadik/injection_container.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.reference})
    : isDemo = false,
      demoCounterpartyName = null,
      demoContextLabel = null,
      initialDemoMessage = null;

  const ChatScreen.demo({
    super.key,
    required String counterpartyName,
    required String contextLabel,
    required String initialMessage,
  }) : reference = '',
       isDemo = true,
       demoCounterpartyName = counterpartyName,
       demoContextLabel = contextLabel,
       initialDemoMessage = initialMessage;

  final String reference;
  final bool isDemo;
  final String? demoCounterpartyName;
  final String? demoContextLabel;
  final String? initialDemoMessage;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final LeadChatApi _chatApi = sl<LeadChatApi>();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  LeadChatSession? _chat;
  List<LeadChatMessage> _messages = const [];
  String? _error;
  bool _loading = true;
  bool _sending = false;
  String? _updatingStatus;
  StreamSubscription<Map<String, dynamic>>? _pushSubscription;

  List<String> get _availableActions {
    final chat = _chat;
    if (chat == null || chat.role != 'owner' || !chat.isOpen) return const [];
    return chat.terminalActions
        .where((action) => const {'won', 'lost', 'spam'}.contains(action))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    if (sl.isRegistered<FcmService>()) {
      sl<FcmService>().activeLeadReference = widget.reference;
    }
    _pushSubscription = sl<FcmService>().foregroundMessages.listen((data) {
      if (data['lead_reference']?.toString() == widget.reference) {
        _loadLatestMessages();
      }
    });
    _loadChat();
  }

  @override
  void dispose() {
    if (sl.isRegistered<FcmService>() &&
        sl<FcmService>().activeLeadReference == widget.reference) {
      sl<FcmService>().activeLeadReference = null;
    }
    _messageController.dispose();
    _scrollController.dispose();
    _pushSubscription?.cancel();
    super.dispose();
  }

  List<LeadChatMessage> _mergeMessages(
    List<LeadChatMessage> current,
    List<LeadChatMessage> incoming,
  ) {
    final merged = <String, LeadChatMessage>{};
    for (final message in [...current, ...incoming]) {
      final key = message.id.isNotEmpty
          ? message.id
          : '${message.sender}:${message.createdAt}:${message.message}';
      merged[key] = message;
    }
    final values = merged.values.toList();
    values.sort(
      (a, b) => (a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
    );
    return values;
  }

  LeadChatSession _copyChat(LeadChatSession chat, {int? unreadCount}) {
    return LeadChatSession(
      reference: chat.reference,
      status: chat.status,
      channel: chat.channel,
      role: chat.role,
      isOpen: chat.isOpen,
      unreadCount: unreadCount ?? chat.unreadCount,
      lastActivityAt: chat.lastActivityAt,
      lastMessage: chat.lastMessage,
      contextLabel: chat.contextLabel,
      counterpartyName: chat.counterpartyName,
      counterpartyAvatar: chat.counterpartyAvatar,
      terminalActions: chat.terminalActions,
      broadcastChannel: chat.broadcastChannel,
      reel: chat.reel,
    );
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final response = error.response?.data;
      if (response is Map && response['message'] != null) {
        return response['message'].toString();
      }
      final code = error.response?.statusCode;
      if (code == 403) {
        return AppStringsCatalog07.noChatPermission.tr(context);
      }
      if (code == 404) {
        return AppStringsCatalog07.chatUnavailableCurrently.tr(context);
      }
      if (code == 429) {
        return AppStringsCatalog07.tooManyMessagesSent.tr(context);
      }
      return AppStringsCatalog07.connectionErrorCheckInternet.tr(context);
    }
    return error.toString().replaceFirst('Bad state: ', '');
  }

  void _showMessage(String message) {
    AppToast.showInfo(context, message);
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  String _statusLabel(String status) => switch (status) {
    'new' => AppStringsCatalog07.leadStatusSent.tr(context),
    'contacted' => AppStringsCatalog07.leadStatusContacted.tr(context),
    'negotiating' => AppStringsCatalog02.leadStatusNegotiating.tr(context),
    'won' => AppStringsCatalog06.completed.tr(context),
    'lost' => AppStringsCatalog07.leadStatusLost.tr(context),
    'spam' => AppStringsCatalog07.leadStatusLost.tr(context),
    _ => status,
  };

  String _statusActionTitle(String status) => switch (status) {
    'won' => AppStringsCatalog07.leadActionWon.tr(context),
    'lost' => AppStringsCatalog07.leadActionLost.tr(context),
    'spam' => AppStringsCatalog07.leadActionSpam.tr(context),
    _ => AppStringsCatalog07.closeChatAction.tr(context),
  };

  String _timeLabel(DateTime? dateTime) {
    if (dateTime == null) return '';
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${dateTime.hour >= 12 ? 'م' : 'ص'}';
  }

  Future<void> _loadChat() async {
    if (widget.isDemo) {
      final now = DateTime.now();
      final initialMessage = widget.initialDemoMessage ?? '';
      setState(() {
        _chat = LeadChatSession(
          reference: 'demo',
          status: 'new',
          channel: 'chat',
          role: 'buyer',
          isOpen: true,
          unreadCount: 0,
          lastActivityAt: now,
          lastMessage: initialMessage,
          contextLabel: widget.demoContextLabel ?? '',
          counterpartyName:
              widget.demoCounterpartyName ??
              AppStringsCatalog07.serviceProvider.tr(context),
          counterpartyAvatar: null,
          terminalActions: const [],
          broadcastChannel: null,
        );
        _messages = initialMessage.isEmpty
            ? const []
            : [
                LeadChatMessage(
                  id: 'demo-first-message',
                  sender: 'buyer',
                  message: initialMessage,
                  createdAt: now,
                ),
              ];
        _loading = false;
      });
      _scrollToLatest();
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      var bundle = await _chatApi.getChat(widget.reference);
      if (bundle.chat == null) {
        final messages = await _chatApi.getMessages(
          reference: widget.reference,
        );
        bundle = LeadChatBundle(chat: bundle.chat, messages: messages);
      }
      if (bundle.chat == null) {
        if (!mounted) return;
        throw StateError(AppStringsCatalog07.chatNotFound.tr(context));
      }
      if (!mounted) return;
      setState(() {
        _chat = bundle.chat;
        _messages = bundle.messages;
        _loading = false;
      });
      await _markRead();
      _scrollToLatest();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _errorMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _markRead() async {
    if (widget.isDemo) return;
    try {
      await _chatApi.markRead(widget.reference);
      if (mounted && _chat != null && _chat!.unreadCount != 0) {
        setState(() {
          _chat = _copyChat(_chat!, unreadCount: 0);
        });
      }
    } catch (_) {
      // Reading the thread should stay available if the read receipt fails.
    }
  }

  Future<void> _loadLatestMessages() async {
    if (widget.isDemo || !mounted) return;
    try {
      final latest = await _chatApi.getMessages(reference: widget.reference);
      if (!mounted) return;
      setState(() => _messages = _mergeMessages(_messages, latest));
      await _markRead();
      _scrollToLatest();
    } catch (_) {
      // Foreground push refresh is a best-effort fallback
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _sending || !(_chat?.isOpen ?? false)) return;
    if (text.length > 2000) {
      _showMessage(AppStringsCatalog07.maxMessageLengthNotice.tr(context));
      return;
    }
    if (widget.isDemo) {
      final now = DateTime.now();
      setState(() {
        _messageController.clear();
        _messages = [
          ..._messages,
          LeadChatMessage(
            id: 'demo-${now.microsecondsSinceEpoch}',
            sender: 'buyer',
            message: text,
            createdAt: now,
          ),
        ];
      });
      _scrollToLatest();
      return;
    }
    setState(() => _sending = true);
    try {
      final result = await _chatApi.sendMessage(
        reference: widget.reference,
        message: text,
      );
      if (!mounted) return;
      setState(() {
        _messageController.clear();
        if (result.chat != null) _chat = result.chat;
        _messages = _mergeMessages(_messages, result.messages);
        _sending = false;
      });
      await _markRead();
      _scrollToLatest();
    } catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      _showMessage(_errorMessage(error));
    }
  }

  Future<void> _updateStatus(String status) async {
    if (_updatingStatus != null || !_availableActions.contains(status)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_statusActionTitle(status)),
        content: Text(AppStringsCatalog07.closeLeadConfirmNotice.tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStringsCatalog07.back.tr(context)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStringsCatalog02.confirm.tr(context)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _updatingStatus = status);
    try {
      final updated = await _chatApi.updateStatus(
        reference: widget.reference,
        status: status,
      );
      if (!mounted) return;
      setState(() {
        if (updated != null) _chat = updated;
        _updatingStatus = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _updatingStatus = null);
      _showMessage(_errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = colors.isDark;

    if (_loading) {
      return Scaffold(
        backgroundColor: colors.bg,
        appBar: MainAppbar(
          title: AppStringsCatalog07.chatTitle.tr(context),
          showBottomBorder: true,
          backBtn: true,
        ),
        body: const ChatMessagesShimmer(),
      );
    }

    if (_error != null || _chat == null) {
      return Scaffold(
        backgroundColor: colors.bg,
        appBar: MainAppbar(
          title: AppStringsCatalog07.chatTitle.tr(context),
          showBottomBorder: true,
          backBtn: true,
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 42.sp,
                  color: colors.textMuted,
                ),
                SizedBox(height: 14.h),
                Text(
                  _error ?? AppStringsCatalog07.chatUnavailable.tr(context),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: colors.textSecondary,
                  ),
                ),
                SizedBox(height: 14.h),
                OutlinedButton.icon(
                  onPressed: _loadChat,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(AppStringsCatalog04.retry.tr(context)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final chat = _chat!;
    final initial = chat.counterpartyName.trim().isNotEmpty
        ? chat.counterpartyName.trim().characters.first.toUpperCase()
        : '؟';

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: MainAppbar(
        showBottomBorder: true,
        backBtn: true,
        mainWidget: Row(
          children: [
            CircleAvatar(
              radius: 19.r,
              backgroundColor: isDark
                  ? const Color(0xFF262C3A)
                  : const Color(0xFFEFF1F5),
              backgroundImage:
                  (chat.counterpartyAvatar != null &&
                      chat.counterpartyAvatar!.isNotEmpty)
                  ? NetworkImage(chat.counterpartyAvatar!)
                  : null,
              child:
                  (chat.counterpartyAvatar == null ||
                      chat.counterpartyAvatar!.isEmpty)
                  ? Center(
                      child: Text(
                        initial,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.roadikYellow
                              : AppColors.roadikRed,
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    chat.counterpartyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Container(
                        width: 7.r,
                        height: 7.r,
                        decoration: BoxDecoration(
                          color: chat.isOpen
                              ? const Color(0xFF10B981)
                              : Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        _statusLabel(chat.status),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_availableActions.isNotEmpty)
            PopupMenuButton<String>(
              tooltip: AppStringsCatalog07.manageChat.tr(context),
              icon: Icon(Icons.more_vert_rounded, color: colors.textPrimary),
              onSelected: _updateStatus,
              itemBuilder: (_) => _availableActions
                  .map(
                    (action) => PopupMenuItem<String>(
                      value: action,
                      child: Text(_statusActionTitle(action)),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
      body: Column(
        children: [
          if (chat.contextLabel.isNotEmpty &&
              chat.contextLabel.trim().toLowerCase() != 'ريل' &&
              chat.contextLabel.trim().toLowerCase() != 'reel')
            Container(
              margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF161922)
                    : const Color(0xFFF4F5F7),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF262C3A)
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 15.sp,
                    color: isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      chat.contextLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadLatestMessages,
              child: _messages.isEmpty
                  ? Center(
                      child: Text(
                        AppStringsCatalog07.startChatWithFirstMessage.tr(
                          context,
                        ),
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 13.sp,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) => ChatMessageBubble(
                        message: _messages[index],
                        chat: chat,
                        isDark: isDark,
                        timeLabel: _timeLabel(_messages[index].createdAt),
                      ),
                    ),
            ),
          ),
          if (chat.isOpen)
            ChatComposerBar(
              controller: _messageController,
              sending: _sending,
              isDark: isDark,
              onSend: _sendMessage,
              onChanged: (_) => setState(() {}),
            )
          else
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.r),
              color: colors.surface,
              child: Text(
                AppStringsCatalog07.chatClosedReturnNotice.tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.sp, color: colors.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}
