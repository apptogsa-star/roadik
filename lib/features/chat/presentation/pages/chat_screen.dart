import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/injection_container.dart';
import 'dart:async';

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

  @override
  void initState() {
    super.initState();
    _pushSubscription = sl<FcmService>().foregroundMessages.listen((data) {
      if (data['lead_reference']?.toString() == widget.reference) {
        _loadLatestMessages();
      }
    });
    _loadChat();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _pushSubscription?.cancel();
    super.dispose();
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
          counterpartyName: widget.demoCounterpartyName ?? 'مقدم الخدمة',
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
      if (bundle.chat == null) throw StateError('لم يتم العثور على المحادثة.');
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
      // Foreground push refresh is a best-effort fallback; the REST refresh
      // control remains available if the message event cannot be fetched.
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _sending || !(_chat?.isOpen ?? false)) return;
    if (text.length > 2000) {
      _showMessage('الحد الأقصى للرسالة 2000 حرف.');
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
        content: const Text(
          'سيُغلق هذا الـ lead ولن يمكن إرسال رسائل أخرى فيه.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد'),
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

  List<String> get _availableActions {
    final chat = _chat;
    if (chat == null || chat.role != 'owner' || !chat.isOpen) return const [];
    return chat.terminalActions
        .where((action) => const {'won', 'lost', 'spam'}.contains(action))
        .toList();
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
        return 'لا تملك صلاحية فتح هذه المحادثة.';
      }
      if (code == 404) {
        return 'المحادثة غير متاحة حاليًا.';
      }
      if (code == 429) {
        return 'أرسلت رسائل كثيرة. انتظر قليلًا ثم حاول مرة أخرى.';
      }
      return 'تعذر الاتصال. تحقق من الإنترنت وحاول مرة أخرى.';
    }
    return error.toString().replaceFirst('Bad state: ', '');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
    'new' => 'أُرسلت',
    'contacted' => 'تم التواصل',
    'negotiating' => 'قيد النقاش',
    'won' => 'مكتمل',
    'lost' => 'مغلق',
    'spam' => 'مغلق',
    _ => status,
  };

  String _statusActionTitle(String status) => switch (status) {
    'won' => 'تسجيل كصفقة مكتملة',
    'lost' => 'إغلاق كفرصة غير مكتملة',
    'spam' => 'الإبلاغ عن الرسائل المزعجة',
    _ => 'إغلاق المحادثة',
  };

  String _timeLabel(DateTime? dateTime) {
    if (dateTime == null) return '';
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${dateTime.hour >= 12 ? 'م' : 'ص'}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _chat == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('المحادثة')),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 42,
                  color: Colors.grey,
                ),
                SizedBox(height: 14.h),
                Text(
                  _error ?? 'المحادثة غير متاحة.',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 14.h),
                OutlinedButton.icon(
                  onPressed: _loadChat,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final chat = _chat!;
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0B141A)
          : const Color(0xFFEFEAE2),
      appBar: AppBar(
        backgroundColor: isDark
            ? const Color(0xFF14171F)
            : const Color(0xFF008069),
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundColor: AppColors.roadikYellow.withValues(alpha: 0.2),
              backgroundImage: chat.counterpartyAvatar?.isNotEmpty == true
                  ? NetworkImage(chat.counterpartyAvatar!)
                  : null,
              child: chat.counterpartyAvatar?.isNotEmpty == true
                  ? null
                  : const Icon(
                      Icons.storefront_rounded,
                      color: AppColors.roadikYellow,
                      size: 20,
                    ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.counterpartyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _statusLabel(chat.status),
                    style: TextStyle(fontSize: 10.5.sp, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (!widget.isDemo)
            IconButton(
              tooltip: 'تحديث الرسائل',
              onPressed: _loadLatestMessages,
              icon: const Icon(Icons.refresh_rounded),
            ),
          if (_availableActions.isNotEmpty)
            PopupMenuButton<String>(
              tooltip: 'إدارة المحادثة',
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
          if (chat.contextLabel.isNotEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              color: isDark ? const Color(0xFF14171F) : Colors.white,
              child: Text(
                chat.contextLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
              ),
            ),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Text(
                      'ابدأ المحادثة برسالتك الأولى.',
                      style: TextStyle(
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) =>
                        _buildMessageBubble(_messages[index], chat, isDark),
                  ),
          ),
          if (chat.isOpen)
            _buildComposer(isDark)
          else
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.r),
              color: isDark ? const Color(0xFF14171F) : Colors.white,
              child: Text(
                'أُغلقت هذه المحادثة. لبدء تواصل جديد، ارجع إلى الإعلان أو ملف النشاط.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
    LeadChatMessage message,
    LeadChatSession chat,
    bool isDark,
  ) {
    final isMine = chat.role == 'buyer'
        ? message.sender == 'buyer'
        : message.sender == 'owner';
    final isSystem = message.sender == 'system';
    if (isSystem) {
      return Container(
        margin: EdgeInsets.symmetric(vertical: 7.h, horizontal: 24.w),
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          message.message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.sp,
            color: isDark ? Colors.white60 : Colors.black54,
          ),
        ),
      );
    }
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: 0.82.sw),
        margin: EdgeInsets.symmetric(vertical: 3.h),
        padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 6.h),
        decoration: BoxDecoration(
          color: isMine
              ? (isDark ? const Color(0xFF005C4B) : const Color(0xFFD9FDD3))
              : (isDark ? const Color(0xFF202C33) : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12.r),
            topRight: Radius.circular(12.r),
            bottomLeft: Radius.circular(isMine ? 12.r : 2.r),
            bottomRight: Radius.circular(isMine ? 2.r : 12.r),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.message,
              style: TextStyle(
                fontSize: 13.sp,
                height: 1.35,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 3.h),
            Align(
              alignment: AlignmentDirectional.bottomEnd,
              child: Text(
                _timeLabel(message.createdAt),
                style: TextStyle(
                  fontSize: 9.sp,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComposer(bool isDark) {
    final canSend = !_sending && _messageController.text.trim().isNotEmpty;
    return Container(
      padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 8.h),
      color: isDark ? const Color(0xFF14171F) : const Color(0xFFF0F2F5),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                maxLength: 2000,
                minLines: 1,
                maxLines: 5,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'اكتب رسالة للبائع…',
                  counterText: '',
                  filled: true,
                  fillColor: isDark ? const Color(0xFF20242E) : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 11.h,
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            SizedBox(
              height: 46.r,
              width: 46.r,
              child: FilledButton(
                onPressed: canSend ? _sendMessage : null,
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: AppColors.roadikRed,
                  shape: const CircleBorder(),
                ),
                child: _sending
                    ? SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
