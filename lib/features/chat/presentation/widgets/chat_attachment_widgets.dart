import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:roadik/injection_container.dart';
import 'package:video_player/video_player.dart';

typedef RefreshAttachmentCallback =
    Future<ChatAttachment?> Function(String mediaId);
typedef ReportAttachmentCallback =
    Future<void> Function(ChatAttachment attachment, String reason, String? note);

class ChatMessageAttachmentsView extends StatelessWidget {
  const ChatMessageAttachmentsView({
    super.key,
    required this.attachments,
    required this.isMine,
    required this.isDark,
    required this.foreground,
    this.onRefreshAttachment,
    this.onReportAttachment,
  });

  final List<ChatAttachment> attachments;
  final bool isMine;
  final bool isDark;
  final Color foreground;
  final RefreshAttachmentCallback? onRefreshAttachment;
  final ReportAttachmentCallback? onReportAttachment;

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) return const SizedBox.shrink();
    final isSingle = attachments.length == 1;

    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: isSingle
          ? _ChatAttachmentTile(
              attachment: attachments.first,
              isMine: isMine,
              isDark: isDark,
              foreground: foreground,
              isSingle: true,
              onRefreshAttachment: onRefreshAttachment,
              onReportAttachment: onReportAttachment,
            )
          : Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: attachments
                  .map(
                    (item) => SizedBox(
                      width: 112.w,
                      height: 112.w,
                      child: _ChatAttachmentTile(
                        attachment: item,
                        isMine: isMine,
                        isDark: isDark,
                        foreground: foreground,
                        isSingle: false,
                        onRefreshAttachment: onRefreshAttachment,
                        onReportAttachment: onReportAttachment,
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
    );
  }
}

class _ChatAttachmentTile extends StatefulWidget {
  const _ChatAttachmentTile({
    required this.attachment,
    required this.isMine,
    required this.isDark,
    required this.foreground,
    required this.isSingle,
    this.onRefreshAttachment,
    this.onReportAttachment,
  });

  final ChatAttachment attachment;
  final bool isMine;
  final bool isDark;
  final Color foreground;
  final bool isSingle;
  final RefreshAttachmentCallback? onRefreshAttachment;
  final ReportAttachmentCallback? onReportAttachment;

  @override
  State<_ChatAttachmentTile> createState() => _ChatAttachmentTileState();
}

class _ChatAttachmentTileState extends State<_ChatAttachmentTile> {
  bool _triedFallbackUrl = false;
  bool _triedRefresh = false;

  @override
  void initState() {
    super.initState();
    _refreshIfExpiring();
  }

  @override
  void didUpdateWidget(covariant _ChatAttachmentTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.attachment.url != widget.attachment.url ||
        oldWidget.attachment.thumbUrl != widget.attachment.thumbUrl) {
      _triedFallbackUrl = false;
    }
    if (oldWidget.attachment.id != widget.attachment.id) {
      _triedRefresh = false;
      _refreshIfExpiring();
    }
  }

  void _refreshIfExpiring() {
    if (!widget.attachment.hidden &&
        widget.attachment.isExpiringSoon &&
        !_triedRefresh &&
        widget.onRefreshAttachment != null) {
      _triedRefresh = true;
      widget.onRefreshAttachment!(widget.attachment.id);
    }
  }

  Future<ChatAttachment> _ensureFreshAttachment() async {
    var current = widget.attachment;
    if (!current.hidden &&
        (current.isExpiringSoon || current.url == null) &&
        widget.onRefreshAttachment != null) {
      final refreshed = await widget.onRefreshAttachment!(current.id);
      if (refreshed != null) current = refreshed;
    }
    return current;
  }

  Future<void> _openViewer() async {
    if (widget.attachment.hidden) return;
    final fresh = await _ensureFreshAttachment();
    if (!mounted || fresh.hidden || fresh.url == null) return;
    final canReport = !widget.isMine && widget.onReportAttachment != null;

    if (fresh.isVideo) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _ChatVideoPlayerScreen(
            attachment: fresh,
            canReport: canReport,
            onReport: canReport
                ? () => _openReportSheet(fresh)
                : null,
          ),
        ),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ChatImageLightboxScreen(
          attachment: fresh,
          canReport: canReport,
          onReport: canReport ? () => _openReportSheet(fresh) : null,
        ),
      ),
    );
  }

  Future<void> _openReportSheet(ChatAttachment attachment) async {
    if (widget.isMine || attachment.hidden || widget.onReportAttachment == null) {
      return;
    }
    await showChatAttachmentReportSheet(
      context,
      onSubmit: (reason, note) =>
          widget.onReportAttachment!(attachment, reason, note),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final item = widget.attachment;

    if (item.hidden) {
      return Container(
        key: ValueKey('chat-attachment-hidden-${item.id}'),
        width: widget.isSingle ? 210.w : double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: widget.isDark ? 0.35 : 0.08),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.hide_image_outlined,
              size: 18.sp,
              color: widget.foreground.withValues(alpha: 0.7),
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                isAr ? 'تمت إزالة المرفق' : 'Attachment removed',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: widget.foreground.withValues(alpha: 0.75),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final displayUrl = (!_triedFallbackUrl && item.thumbUrl != null)
        ? item.thumbUrl
        : item.url;

    final tile = ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        width: widget.isSingle ? 220.w : double.infinity,
        height: widget.isSingle ? 168.h : double.infinity,
        color: Colors.black26,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (displayUrl != null && displayUrl.isNotEmpty)
              Image.network(
                displayUrl,
                fit: BoxFit.cover,
                // IMPORTANT: Do NOT pass Authorization Bearer on signed media URLs.
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white70,
                      ),
                    ),
                  );
                },
                errorBuilder: (_, _, _) {
                  if (!_triedFallbackUrl &&
                      item.thumbUrl != null &&
                      item.url != null &&
                      item.thumbUrl != item.url) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() => _triedFallbackUrl = true);
                    });
                  } else if (!_triedRefresh &&
                      widget.onRefreshAttachment != null) {
                    _triedRefresh = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      widget.onRefreshAttachment!(item.id);
                    });
                  }
                  return Center(
                    child: Icon(
                      item.isVideo
                          ? Icons.videocam_rounded
                          : Icons.broken_image_outlined,
                      color: Colors.white54,
                      size: 28,
                    ),
                  );
                },
              )
            else
              Center(
                child: Icon(
                  item.isVideo
                      ? Icons.videocam_rounded
                      : Icons.image_outlined,
                  color: Colors.white54,
                  size: 32,
                ),
              ),
            if (item.isVideo) ...[
              Center(
                child: Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
              if (item.durationSeconds != null)
                PositionedDirectional(
                  bottom: 6,
                  end: 6,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      _formatDuration(item.durationSeconds!),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
            if (!widget.isMine && widget.onReportAttachment != null)
              PositionedDirectional(
                top: 6,
                end: 6,
                child: GestureDetector(
                  key: ValueKey('chat-attachment-report-${item.id}'),
                  onTap: () => _openReportSheet(item),
                  child: Container(
                    padding: EdgeInsets.all(5.r),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.flag_outlined,
                      size: 14.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return GestureDetector(
      key: ValueKey('chat-attachment-${item.id}'),
      onTap: _openViewer,
      child: tile,
    );
  }

  static String _formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '$mins:${secs.toString().padLeft(2, '0')}';
  }
}

class _ChatImageLightboxScreen extends StatelessWidget {
  const _ChatImageLightboxScreen({
    required this.attachment,
    required this.canReport,
    this.onReport,
  });

  final ChatAttachment attachment;
  final bool canReport;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (canReport && onReport != null)
            IconButton(
              tooltip: isAr ? 'إبلاغ عن المرفق' : 'Report attachment',
              icon: const Icon(Icons.flag_outlined),
              onPressed: onReport,
            ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4.0,
          child: Image.network(
            attachment.url!,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 48,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatVideoPlayerScreen extends StatefulWidget {
  const _ChatVideoPlayerScreen({
    required this.attachment,
    required this.canReport,
    this.onReport,
  });

  final ChatAttachment attachment;
  final bool canReport;
  final VoidCallback? onReport;

  @override
  State<_ChatVideoPlayerScreen> createState() => _ChatVideoPlayerScreenState();
}

class _ChatVideoPlayerScreenState extends State<_ChatVideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final url = widget.attachment.url;
    if (url == null || url.isEmpty) {
      setState(() => _failed = true);
      return;
    }
    try {
      // Signed URL: do NOT pass Authorization Bearer header.
      final ctrl = VideoPlayerController.networkUrl(Uri.parse(url));
      _controller = ctrl;
      await ctrl.initialize();
      await ctrl.setLooping(true);
      await ctrl.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final ctrl = _controller;
    final ready = ctrl != null && ctrl.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (widget.canReport && widget.onReport != null)
            IconButton(
              tooltip: isAr ? 'إبلاغ عن المرفق' : 'Report attachment',
              icon: const Icon(Icons.flag_outlined),
              onPressed: widget.onReport,
            ),
        ],
      ),
      body: Center(
        child: _failed
            ? Text(
                isAr ? 'تعذر تشغيل الفيديو' : 'Unable to play video',
                style: const TextStyle(color: Colors.white70),
              )
            : !ready
            ? const CircularProgressIndicator(color: Colors.white)
            : GestureDetector(
                onTap: () {
                  setState(() {
                    ctrl.value.isPlaying ? ctrl.pause() : ctrl.play();
                  });
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: AspectRatio(
                        aspectRatio: ctrl.value.aspectRatio > 0
                            ? ctrl.value.aspectRatio
                            : 9 / 16,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(ctrl),
                            if (!ctrl.value.isPlaying)
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 42,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      child: VideoProgressIndicator(
                        ctrl,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: AppColors.roadikYellow,
                          bufferedColor: Colors.white30,
                          backgroundColor: Colors.white12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

Future<void> showChatAttachmentReportSheet(
  BuildContext context, {
  required Future<void> Function(String reason, String? note) onSubmit,
}) async {
  final isAr = Localizations.localeOf(context).languageCode == 'ar';
  var reasons = <ReportReasonItem>[
    ReportReasonItem(key: 'offensive', label: isAr ? 'محتوى مسيء' : 'Offensive'),
    ReportReasonItem(key: 'fraud', label: isAr ? 'احتيال أو نصب' : 'Fraud'),
    ReportReasonItem(key: 'misleading', label: isAr ? 'مضلل' : 'Misleading'),
    ReportReasonItem(
      key: 'policy',
      label: isAr ? 'مخالفة السياسة' : 'Policy violation',
    ),
    ReportReasonItem(key: 'other', label: isAr ? 'سبب آخر' : 'Other'),
  ];
  if (sl.isRegistered<FeedApi>()) {
    try {
      final fetched = await sl<FeedApi>().getReportReasons();
      if (fetched.isNotEmpty) reasons = fetched;
    } catch (_) {}
  }
  if (!context.mounted) return;

  String selected = reasons.first.key;
  final noteController = TextEditingController();
  var submitting = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.of(context).surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (sheetCtx) => StatefulBuilder(
      builder: (sheetCtx, setSheetState) {
        final colors = AppColors.of(sheetCtx);
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16.w,
            4.h,
            16.w,
            16.h + MediaQuery.viewInsetsOf(sheetCtx).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'إبلاغ عن المرفق' : 'Report Attachment',
                  style: TextStyle(
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: 10.h),
                for (final r in reasons)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      selected == r.key
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected == r.key
                          ? (colors.isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed)
                          : colors.textMuted,
                    ),
                    title: Text(
                      r.label,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: colors.textPrimary,
                      ),
                    ),
                    onTap: () => setSheetState(() => selected = r.key),
                  ),
                SizedBox(height: 8.h),
                TextField(
                  controller: noteController,
                  maxLength: 1000,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: isAr
                        ? 'ملاحظة إضافية (اختياري)...'
                        : 'Additional note (optional)...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    isDense: true,
                  ),
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  width: double.infinity,
                  height: 44.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.roadikRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: submitting
                        ? null
                        : () async {
                            setSheetState(() => submitting = true);
                            await onSubmit(selected, noteController.text.trim());
                            if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                          },
                    child: submitting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isAr ? 'إرسال البلاغ' : 'Submit Report',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
  noteController.dispose();
}
