import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/chat_location_strings.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/location/domain/device_location_repository.dart';
import 'package:roadik/core/location/presentation/location_permission_prompt.dart';
import 'package:roadik/core/sharing/data/native_map_share_bridge.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../../domain/entities/shared_map_link.dart';

class ChatLocationActions extends StatefulWidget {
  const ChatLocationActions({
    super.key,
    required this.onLocation,
    required this.reference,
    this.enabled = true,
    this.repository,
    this.openMaps,
  });
  final ValueChanged<String> onLocation;
  final String reference;
  final bool enabled;
  final DeviceLocationRepository? repository;
  final Future<bool> Function(Uri)? openMaps;

  @override
  State<ChatLocationActions> createState() => _ChatLocationActionsState();
}

class _ChatLocationActionsState extends State<ChatLocationActions> {
  bool _locating = false;

  Future<void> _choose() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.my_location_rounded),
              title: Text(ChatLocationStrings.current.tr(context)),
              onTap: () => Navigator.pop(context, 'current'),
            ),
            ListTile(
              leading: const Icon(Icons.share_location_rounded),
              title: Text(ChatLocationStrings.live.tr(context)),
              onTap: () => Navigator.pop(context, 'live'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (!mounted || !widget.enabled) return;
    if (choice == 'current') await _current();
    if (choice == 'live') await _live();
  }

  Future<void> _current() async {
    setState(() => _locating = true);
    try {
      final access = await LocationPermissionPrompt.request(
        context,
        repository: widget.repository,
        request: LocationRequest.userRefresh,
      );
      if (!mounted || !widget.enabled) return;
      final fix = access.location;
      if (access.status != LocationAccessStatus.available ||
          fix == null ||
          !fix.isValid ||
          !fix.isFresh(DateTime.now())) {
        AppToast.showInfo(context, ChatLocationStrings.unavailable.tr(context));
        return;
      }
      widget.onLocation(
        SharedMapLink.current(fix.latitude, fix.longitude).message,
      );
    } catch (_) {
      if (mounted) {
        AppToast.showInfo(context, ChatLocationStrings.unavailable.tr(context));
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _live() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ChatLocationStrings.live.tr(context)),
        content: Text(ChatLocationStrings.liveHint.tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(ChatLocationStrings.cancel.tr(context)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(ChatLocationStrings.openMaps.tr(context)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await NativeMapShareBridge.prefer(widget.reference);
    var opened = false;
    try {
      final uri = Uri.https('g.co', '/sharelocation');
      opened =
          await (widget.openMaps?.call(uri) ??
              launchUrl(uri, mode: LaunchMode.externalApplication));
    } catch (_) {}
    if (!opened && mounted) {
      AppToast.showInfo(context, ChatLocationStrings.openFailed.tr(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final loadingColor = colors.isDark
        ? AppColors.roadikYellow
        : AppColors.roadikRed;
    return Tooltip(
      message: ChatLocationStrings.share.tr(context),
      child: SizedBox(
        width: 36,
        height: 44,
        child: IconButton(
          key: const ValueKey('chat-share-location'),
          onPressed: widget.enabled && !_locating ? _choose : null,
          padding: EdgeInsets.zero,
          alignment: Alignment.center,
          visualDensity: VisualDensity.compact,
          splashRadius: 20,
          color: colors.textSecondary,
          disabledColor: colors.textMuted.withValues(alpha: 0.45),
          icon: _locating
              ? SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: loadingColor,
                  ),
                )
              : const Icon(Icons.location_on_outlined, size: 21),
        ),
      ),
    );
  }
}
