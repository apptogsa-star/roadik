import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/injection_container.dart';

import '../../data/lead_chat_api.dart';
import '../../domain/entities/lead_chat_models.dart';
import '../../domain/entities/shared_map_link.dart';
import '../../domain/lead_chat_updates.dart';
import '../pages/chat_screen.dart';
import '../utils/chat_media_picker.dart';
import '../utils/chat_thread_labels.dart';
import '../widgets/chat_composer_bar.dart';
import '../widgets/chat_status_confirmation.dart';
import '../widgets/chat_thread_view.dart';
import '../widgets/shared_location_preview.dart';
import 'chat_location_return_target.dart';

class ChatScreenState extends State<ChatScreen> {
  final LeadChatApi _chatApi = sl<LeadChatApi>();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  LeadChatSession? _chat;
  List<LeadChatMessage> _messages = const [];
  ChatMediaLimits? _mediaLimits;
  List<StagedChatAttachment> _stagedAttachments = const [];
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
    if (sl.isRegistered<FcmService>()) {
      _pushSubscription = sl<FcmService>().foregroundMessages.listen((data) {
        if (data['lead_reference']?.toString() == widget.reference) {
          _loadLatestMessages();
        }
      });
    }
    _messageController.text =
        SharedMapLink.parse(widget.initialSharedLocation ?? '')?.message ?? '';
    ChatLocationReturnTarget.attach(this, widget.reference, (message) async {
      if (!mounted ||
          ModalRoute.of(context)?.isCurrent != true ||
          _chat?.isOpen != true ||
          _sending) {
        return false;
      }
      await _putLocation(message);
      return mounted;
    });
    _loadChat();
  }

  @override
  void dispose() {
    ChatLocationReturnTarget.detach(this);
    if (sl.isRegistered<FcmService>() &&
        sl<FcmService>().activeLeadReference == widget.reference) {
      sl<FcmService>().activeLeadReference = null;
    }
    _messageController.dispose();
    _scrollController.dispose();
    _pushSubscription?.cancel();
    super.dispose();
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
      unawaited(_loadMediaLimits());
      await _markRead();
      _scrollToLatest();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = ChatThreadLabels.error(context, error);
        _loading = false;
      });
    }
  }

  Future<void> _loadMediaLimits() async {
    if (widget.isDemo) return;
    try {
      final limits = await _chatApi.getMediaLimits();
      if (!mounted || limits == null) return;
      setState(() => _mediaLimits = limits);
    } catch (_) {
      // Media limits are optional; chat remains usable for text if unavailable.
    }
  }

  String? _resolveCounterpartyBusinessSlug(LeadChatSession chat) {
    if (chat.counterpartySlug != null && chat.counterpartySlug!.isNotEmpty) {
      return chat.counterpartySlug;
    }
    if (chat.counterpartyDeepLink != null) {
      final match = RegExp(
        r'(?:^|/)(?:business|businesses)/([^/?#]+)',
      ).firstMatch(chat.counterpartyDeepLink!);
      if (match != null) return match.group(1);
    }
    if (chat.role == 'buyer' && chat.reel != null) {
      final direct = chat.reel!['business_slug']?.toString().trim();
      if (direct != null && direct.isNotEmpty) return direct;
      final biz = chat.reel!['business'];
      if (biz is Map) {
        final slug = biz['slug']?.toString().trim();
        if (slug != null && slug.isNotEmpty) return slug;
      }
    }
    return null;
  }

  String? _resolveCounterpartyPublicId(LeadChatSession chat) {
    if (chat.counterpartyPublicId != null &&
        chat.counterpartyPublicId!.isNotEmpty) {
      return chat.counterpartyPublicId;
    }
    if (chat.counterpartyDeepLink != null) {
      final match = RegExp(
        r'(?:^|/)(?:seller|sellers)/([^/?#]+)',
      ).firstMatch(chat.counterpartyDeepLink!);
      if (match != null) return match.group(1);
    }
    if (chat.role == 'buyer' && chat.reel != null) {
      final seller = chat.reel!['seller'];
      if (seller is Map) {
        final pid = seller['public_id']?.toString().trim();
        if (pid != null && pid.isNotEmpty) return pid;
      }
    }
    final isProfileCounterparty =
        chat.counterpartyType == 'seller' ||
        chat.counterpartyType == 'business' ||
        chat.role == 'buyer';
    if (isProfileCounterparty && chat.counterpartyId != null) {
      final idStr = chat.counterpartyId.toString().trim();
      if (idStr.isNotEmpty) return idStr;
    }
    return null;
  }

  bool get _canOpenCounterpartyProfile {
    final chat = _chat;
    if (chat == null || widget.isDemo) return false;
    return chat.counterpartyDeepLinkMap != null ||
        _resolveCounterpartyBusinessSlug(chat) != null ||
        _resolveCounterpartyPublicId(chat) != null;
  }

  void _openCounterpartyProfile() {
    final chat = _chat;
    if (chat == null || widget.isDemo) return;
    if (chat.counterpartyDeepLinkMap != null) {
      final handled = AppNavigator.openDeepLink(
        chat.counterpartyDeepLinkMap,
        context: context,
        replaceRoot: false,
      );
      if (handled) return;
    }
    final slug = _resolveCounterpartyBusinessSlug(chat);
    if (slug != null) {
      Navigator.pushNamed(
        context,
        AppRoutes.sellerProfile,
        arguments: {'business_slug': slug, 'name': chat.counterpartyName},
      );
      return;
    }
    final publicId = _resolveCounterpartyPublicId(chat);
    if (publicId != null) {
      Navigator.pushNamed(
        context,
        AppRoutes.sellerProfile,
        arguments: {'public_id': publicId, 'name': chat.counterpartyName},
      );
    }
  }

  Future<void> _pickMedia() async {
    final limits = _mediaLimits;
    if (limits == null || _sending || !(_chat?.isOpen ?? false)) return;
    final picked = await ChatMediaPickerHelper.pick(
      context: context,
      limits: limits,
      existing: _stagedAttachments,
    );
    if (picked == null || picked.isEmpty || !mounted) return;
    setState(() {
      _stagedAttachments = [..._stagedAttachments, ...picked];
    });
  }

  void _removeStagedAttachment(int index) {
    if (index < 0 || index >= _stagedAttachments.length) return;
    setState(() {
      final next = List<StagedChatAttachment>.from(_stagedAttachments);
      next.removeAt(index);
      _stagedAttachments = next;
    });
  }

  Future<ChatAttachment?> _refreshAttachment(String mediaId) async {
    if (widget.isDemo) return null;
    try {
      final fresh = await _chatApi.refreshAttachment(
        reference: widget.reference,
        mediaId: mediaId,
      );
      if (!mounted || fresh == null) return fresh;
      setState(() {
        _messages = ChatThreadUpdates.replaceAttachment(_messages, fresh);
      });
      return fresh;
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      if ((code == 403 || code == 404) && mounted) {
        for (final msg in _messages) {
          for (final item in msg.attachments) {
            if (item.id == mediaId) {
              final hiddenItem = item.copyWith(hidden: true);
              setState(() {
                _messages = ChatThreadUpdates.replaceAttachment(
                  _messages,
                  hiddenItem,
                );
              });
              return hiddenItem;
            }
          }
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _reportAttachment(
    ChatAttachment attachment,
    String reason,
    String? note,
  ) async {
    if (widget.isDemo) return;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    try {
      final result = await _chatApi.reportAttachment(
        reference: widget.reference,
        mediaId: attachment.id,
        reason: reason,
        note: note,
      );
      if (!mounted) return;
      final feedback = (result.message != null && result.message!.isNotEmpty)
          ? result.message!
          : (isAr ? 'تم إرسال البلاغ بنجاح' : 'Report submitted');
      AppToast.showInfo(context, feedback);
    } catch (error) {
      if (!mounted) return;
      AppToast.showInfo(context, ChatThreadLabels.error(context, error));
    }
  }

  Future<void> _markRead() async {
    if (widget.isDemo) return;
    try {
      await _chatApi.markRead(widget.reference);
      if (mounted && _chat != null && _chat!.unreadCount != 0) {
        setState(() {
          _chat = ChatThreadUpdates.copy(_chat!, unreadCount: 0);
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
      setState(() => _messages = ChatThreadUpdates.merge(_messages, latest));
      await _markRead();
      _scrollToLatest();
    } catch (_) {
      // Foreground push refresh is a best-effort fallback
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    final staged = _stagedAttachments;
    if ((text.isEmpty && staged.isEmpty) ||
        _sending ||
        !(_chat?.isOpen ?? false)) {
      return;
    }
    if (text.length > 2000) {
      AppToast.showInfo(
        context,
        AppStringsCatalog07.maxMessageLengthNotice.tr(context),
      );
      return;
    }
    if (widget.isDemo) {
      final now = DateTime.now();
      setState(() {
        _messageController.clear();
        _stagedAttachments = const [];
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
        attachmentPaths: staged.map((a) => a.path).toList(growable: false),
      );
      if (!mounted) return;
      setState(() {
        _messageController.clear();
        _stagedAttachments = const [];
        if (result.chat != null) _chat = result.chat;
        _messages = ChatThreadUpdates.merge(_messages, result.messages);
        _sending = false;
      });
      if (staged.isNotEmpty) {
        unawaited(_loadMediaLimits());
      }
      await _markRead();
      _scrollToLatest();
    } on DioException catch (error) {
      if (kDebugMode) {
        debugPrint(
          '[CHAT SEND ERROR] status=${error.response?.statusCode} '
          'url=${error.requestOptions.uri} '
          'payload=${error.requestOptions.data} '
          'response=${error.response?.data}',
        );
      }
      if (!mounted) return;
      setState(() => _sending = false);
      if (error.response?.statusCode == 413) {
        final isAr = Localizations.localeOf(context).languageCode == 'ar';
        AppToast.showInfo(
          context,
          isAr
              ? 'حجم الملف أكبر من الحد المسموح به، يرجى اختيار ملف أصغر'
              : 'Attachment is too large, please choose a smaller file',
        );
        return;
      }
      AppToast.showInfo(context, ChatThreadLabels.error(context, error));
    } catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      AppToast.showInfo(context, ChatThreadLabels.error(context, error));
    }
  }

  Future<void> _updateStatus(String status) async {
    if (_updatingStatus != null || !_availableActions.contains(status)) return;
    final confirmed = await confirmChatStatus(context, status);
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
      AppToast.showInfo(context, ChatThreadLabels.error(context, error));
    }
  }

  Future<void> _putLocation(String message) async {
    if (_messageController.text.trim() == message) return;
    if (_messageController.text.trim().isNotEmpty) {
      final replace = await confirmLocationDraftReplacement(context);
      if (replace != true || !mounted) return;
    }
    setState(() => _messageController.text = message);
  }

  @override
  Widget build(BuildContext context) => ChatThreadView(
    session: _chat,
    messages: _messages,
    loading: _loading,
    error: _error,
    sending: _sending,
    messageController: _messageController,
    scrollController: _scrollController,
    onReload: _loadChat,
    onRefresh: _loadLatestMessages,
    onSend: _sendMessage,
    onChanged: (_) => setState(() {}),
    onLocation: _putLocation,
    onStatus: _updateStatus,
    availableActions: _availableActions,
    statusLabel: (value) => ChatThreadLabels.status(context, value),
    actionTitle: (value) => ChatThreadLabels.action(context, value),
    timeLabel: ChatThreadLabels.time,
    onCounterpartyTap: _canOpenCounterpartyProfile
        ? _openCounterpartyProfile
        : null,
    onPickMedia: _pickMedia,
    onRemoveAttachment: _removeStagedAttachment,
    mediaLimits: _mediaLimits,
    stagedAttachments: _stagedAttachments,
    onRefreshAttachment: _refreshAttachment,
    onReportAttachment: _reportAttachment,
  );
}
