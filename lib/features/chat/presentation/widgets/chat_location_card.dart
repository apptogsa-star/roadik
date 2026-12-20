import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/chat_location_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import '../../domain/entities/shared_map_link.dart';

class ChatLocationCard extends StatelessWidget {
  const ChatLocationCard({
    super.key,
    required this.link,
    this.foreground,
    this.onOpen,
  });
  final SharedMapLink link;
  final Color? foreground;
  final Future<bool> Function(Uri)? onOpen;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        var opened = false;
        try {
          opened =
              await (onOpen?.call(link.uri) ??
                  launchUrl(link.uri, mode: LaunchMode.externalApplication));
        } catch (_) {}
        if (!opened && context.mounted) {
          AppToast.showInfo(
            context,
            ChatLocationStrings.openFailed.tr(context),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(Icons.location_on_outlined, color: foreground, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ChatLocationStrings.shared.tr(context),
                    style: TextStyle(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ChatLocationStrings.open.tr(context),
                    style: TextStyle(
                      color: foreground,
                      decoration: TextDecoration.underline,
                      decorationColor: foreground,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.open_in_new_rounded, size: 18, color: foreground),
          ],
        ),
      ),
    ),
  );
}
