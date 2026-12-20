import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';
import 'package:roadik/features/chat/domain/lead_chat_updates.dart';
import 'package:roadik/features/chat/presentation/widgets/chat_attachment_widgets.dart';
import 'package:roadik/features/chat/presentation/widgets/chat_composer_bar.dart';
import 'package:roadik/features/chat/presentation/widgets/chat_thread_header.dart';
import 'package:roadik/features/chat/presentation/widgets/chats_list_tile.dart';
import 'package:roadik/features/merchant_flow/presentation/portal_lead_status.dart';

import 'chat_location_test_helpers.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ChatMediaLimits & ChatAttachment models', () {
    test('parses media-limits payload and computes visibility/quota', () {
      final limits = ChatMediaLimits.fromJson({
        'limits': {
          'enabled': true,
          'images': {
            'enabled': true,
            'mimetypes': ['image/jpeg', 'image/png'],
            'extensions': ['jpg', 'jpeg', 'png'],
            'max_kilobytes': 5120,
            'max_per_message': 3,
            'max_edge_px': 1920,
          },
          'videos': {
            'enabled': true,
            'mimetypes': ['video/mp4'],
            'extensions': ['mp4'],
            'max_kilobytes': 25600,
            'max_per_message': 1,
            'max_duration_seconds': 30,
          },
          'message': {'max_files_total': 3},
          'quotas': {'per_user_per_day': 20, 'per_lead_per_day': 40},
          'signed_url_ttl_seconds': 300,
          'usage': {'user_today': 20, 'user_remaining': 0},
        },
      });

      expect(limits.enabled, isTrue);
      expect(limits.images.enabled, isTrue);
      expect(limits.images.maxEdgePx, 1920);
      expect(limits.videos.maxDurationSeconds, 30);
      expect(limits.showAttachButton, isTrue);
      expect(limits.usage.isExhausted, isTrue);
      expect(limits.canAttachAnything, isFalse);
    });

    test('hidden attachment strips urls and is never expiring', () {
      final hidden = ChatAttachment.fromJson({
        'id': '99',
        'kind': 'image',
        'hidden': true,
        'url': 'https://example.com/should-ignore.jpg',
        'thumb_url': 'https://example.com/should-ignore-thumb.jpg',
      });

      expect(hidden.hidden, isTrue);
      expect(hidden.url, isNull);
      expect(hidden.thumbUrl, isNull);
      expect(hidden.isExpiringSoon, isFalse);
    });

    test('replaceAttachment updates matching attachment inside message list', () {
      final msg = LeadChatMessage.fromJson({
        'id': 'm1',
        'sender': 'owner',
        'message': '',
        'body_type': 'media',
        'attachments_count': 1,
        'attachments': [
          {
            'id': '42',
            'kind': 'image',
            'url': 'https://cdn.example.com/old.jpg',
            'expires_at': DateTime.now()
                .toUtc()
                .subtract(const Duration(seconds: 5))
                .toIso8601String(),
          },
        ],
      });

      expect(msg.attachments.single.isExpiringSoon, isTrue);

      final refreshed = msg.attachments.single.copyWith(
        url: 'https://cdn.example.com/new.jpg',
        expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
      );
      final next = ChatThreadUpdates.replaceAttachment([msg], refreshed);
      expect(next.single.attachments.single.url, 'https://cdn.example.com/new.jpg');
      expect(next.single.attachments.single.isExpiringSoon, isFalse);
    });
  });

  group('LeadChatApi media endpoints', () {
    test('getMediaLimits, refreshAttachment, and reportAttachment hit expected paths', () async {
      final seenPaths = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com/v1/'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        seenPaths.add('${options.method} ${options.path}');
        if (options.path.endsWith('chats/media-limits')) {
          return ResponseBody.fromString(
            '{"data":{"limits":{"enabled":true,"images":{"enabled":true,"max_per_message":3},"videos":{"enabled":false}}}}',
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        }
        if (options.path.contains('/attachments/7/report')) {
          return ResponseBody.fromString(
            '{"message":"تم تسجيل البلاغ"}',
            201,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        }
        if (options.path.contains('/attachments/7')) {
          return ResponseBody.fromString(
            '{"data":{"attachment":{"id":7,"kind":"image","url":"https://cdn.example.com/fresh.jpg"}}}',
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        }
        return ResponseBody.fromString('{}', 404);
      });

      final api = LeadChatApi(apiClient: ApiClient(dio: dio));
      final limits = await api.getMediaLimits();
      expect(limits?.enabled, isTrue);
      expect(limits?.images.enabled, isTrue);
      expect(limits?.videos.enabled, isFalse);

      final fresh = await api.refreshAttachment(reference: 'ref-1', mediaId: '7');
      expect(fresh?.url, 'https://cdn.example.com/fresh.jpg');

      final report = await api.reportAttachment(
        reference: 'ref-1',
        mediaId: '7',
        reason: 'offensive',
        note: 'test note',
      );
      expect(report.success, isTrue);
      expect(report.message, 'تم تسجيل البلاغ');
      expect(seenPaths, [
        'GET chats/media-limits',
        'GET chats/ref-1/attachments/7',
        'POST chats/ref-1/attachments/7/report',
      ]);
    });
  });

  group('Chat UI widgets', () {
    testWidgets('ChatComposerBar hides location text label and gates attach icon by limits', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      // Disabled media limits -> no attach icon, no "الموقع" label
      await tester.pumpWidget(
        chatLocationTestApp(
          ChatComposerBar(
            controller: controller,
            sending: false,
            isDark: true,
            onSend: () {},
            onChanged: (_) {},
            onLocation: (_) {},
            onPickMedia: () {},
            mediaLimits: const ChatMediaLimits(
              enabled: false,
              images: ChatMediaTypeLimits(enabled: false),
              videos: ChatMediaTypeLimits(enabled: false),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('chat-attach-media')), findsNothing);
      expect(find.byKey(const ValueKey('chat-share-location')), findsOneWidget);
      expect(find.text('الموقع'), findsNothing);
      expect(find.text('Location'), findsNothing);

      // Enabled media limits -> shows attach icon
      await tester.pumpWidget(
        chatLocationTestApp(
          ChatComposerBar(
            controller: controller,
            sending: false,
            isDark: true,
            onSend: () {},
            onChanged: (_) {},
            onLocation: (_) {},
            onPickMedia: () {},
            mediaLimits: const ChatMediaLimits(
              enabled: true,
              images: ChatMediaTypeLimits(enabled: true, maxPerMessage: 3),
              videos: ChatMediaTypeLimits(enabled: false),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('chat-attach-media')), findsOneWidget);
    });

    testWidgets('chatThreadHeader triggers onCounterpartyTap when name is tapped', (
      tester,
    ) async {
      var tapped = false;
      final session = LeadChatSession.fromJson({
        'reference': 'lead-1',
        'status': 'new',
        'role': 'buyer',
        'is_open': true,
        'counterparty': {'name': 'مركز شاين للتلميع', 'slug': 'shine-center'},
      });

      await tester.pumpWidget(
        chatLocationTestApp(
          Builder(
            builder: (context) => Scaffold(
              appBar: chatThreadHeader(
                context,
                session,
                statusLabel: (s) => s,
                actionTitle: (a) => a,
                availableActions: const [],
                onStatus: (_) {},
                onCounterpartyTap: () => tapped = true,
              ),
              body: const SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('chat-header-profile-tap')));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('ChatMessageAttachmentsView renders hidden placeholder and restricts report to counterparty', (
      tester,
    ) async {
      final hiddenAttachment = ChatAttachment.fromJson({
        'id': 'h1',
        'kind': 'image',
        'hidden': true,
      });

      await tester.pumpWidget(
        chatLocationTestApp(
          ChatMessageAttachmentsView(
            attachments: [hiddenAttachment],
            isMine: false,
            isDark: true,
            foreground: Colors.white,
            onReportAttachment: (_, _, _) async {},
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('chat-attachment-hidden-h1')), findsOneWidget);
      expect(find.text('Attachment removed'), findsOneWidget);
      expect(find.byKey(const ValueKey('chat-attachment-report-h1')), findsNothing);

      final visibleNoUrl = const ChatAttachment(id: 'v1', kind: 'video', durationSeconds: 12);
      // Own message -> NO report button
      await tester.pumpWidget(
        chatLocationTestApp(
          ChatMessageAttachmentsView(
            attachments: [visibleNoUrl],
            isMine: true,
            isDark: true,
            foreground: Colors.white,
            onReportAttachment: (_, _, _) async {},
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('chat-attachment-report-v1')), findsNothing);

      // Counterparty message -> report button visible
      await tester.pumpWidget(
        chatLocationTestApp(
          ChatMessageAttachmentsView(
            attachments: [visibleNoUrl],
            isMine: false,
            isDark: true,
            foreground: Colors.white,
            onReportAttachment: (_, _, _) async {},
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('chat-attachment-report-v1')), findsOneWidget);
    });

    testWidgets('ChatsListTile renders friendly photo/video labels for media placeholders', (
      tester,
    ) async {
      final imgChat = LeadChatSession.fromJson({
        'reference': 'c1',
        'status': 'contacted',
        'role': 'buyer',
        'is_open': true,
        'last_message': '[image]',
        'counterparty': {'name': 'Workshop A'},
      });

      await tester.pumpWidget(
        chatLocationTestApp(
          ChatsListTile(
            chat: imgChat,
            isDark: true,
            timeLabel: '8:15 م',
            onTap: () {},
          ),
        ),
      );
      await tester.pump();
      expect(find.text('📷 Photo'), findsOneWidget);

      final vidChat = LeadChatSession.fromJson({
        'reference': 'c2',
        'status': 'contacted',
        'role': 'buyer',
        'is_open': true,
        'last_message': '[video]',
        'counterparty': {'name': 'Workshop B'},
      });

      await tester.pumpWidget(
        chatLocationTestApp(
          ChatsListTile(
            chat: vidChat,
            isDark: true,
            timeLabel: '8:16 م',
            onTap: () {},
          ),
        ),
      );
      await tester.pump();
      expect(find.text('🎥 Video'), findsOneWidget);
    });

    test('portalLeadStatusText maps spam to Arabic label', () {
      expect(portalLeadStatusText('spam'), 'بريد مزعج');
    });
  });
}
