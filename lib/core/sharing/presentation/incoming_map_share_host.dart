import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/chat_location_strings.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/features/chat/data/repositories/chat_sharing_repository_impl.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';
import 'package:roadik/features/chat/domain/entities/shared_map_link.dart';
import 'package:roadik/features/chat/presentation/pages/chat_screen.dart';
import 'package:roadik/features/chat/presentation/controllers/chat_location_return_target.dart';
import 'package:roadik/features/chat/presentation/pages/location_recipient_screen.dart';
import 'package:roadik/injection_container.dart';
import '../data/native_map_share_bridge.dart';
import 'map_share_readiness.dart';

class IncomingMapShareHost extends StatefulWidget {
  const IncomingMapShareHost({super.key, required this.child});
  final Widget child;
  @override
  State<IncomingMapShareHost> createState() => _IncomingMapShareHostState();
}

class _IncomingMapShareHostState extends State<IncomingMapShareHost>
    with WidgetsBindingObserver {
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    if (!NativeMapShareBridge.supported) return;
    WidgetsBinding.instance.addObserver(this);
    MapShareReadiness.ready.addListener(_schedule);
    NativeMapShareBridge.channel.setMethodCallHandler((call) async {
      if (call.method == 'shareChanged') _schedule();
    });
    _schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(
      NativeMapShareBridge.syncSession(
        AppPreferences().token,
        locale: Localizations.localeOf(context).languageCode,
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    MapShareReadiness.ready.removeListener(_schedule);
    if (NativeMapShareBridge.supported) {
      NativeMapShareBridge.channel.setMethodCallHandler(null);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _schedule();
  }

  void _schedule() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_openPending());
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _openPending() async {
    if (_opening ||
        !MapShareReadiness.ready.value ||
        !NativeMapShareBridge.supported) {
      return;
    }
    final navigator = AppNavigator.navigatorKey.currentState;
    if (navigator == null) return;
    _opening = true;
    try {
      final payload = await NativeMapShareBridge.channel
          .invokeMapMethod<String, dynamic>('getPendingShare');
      if (payload == null || !mounted) return;
      final link = SharedMapLink.parse(payload['text']?.toString() ?? '');
      if (link == null) {
        if (navigator.context.mounted) {
          AppToast.showInfo(
            navigator.context,
            ChatLocationStrings.unsupported.tr(navigator.context),
          );
        }
      } else {
        final hadSession = AppPreferences().isLoggedIn;
        final returned =
            hadSession &&
            await ChatLocationReturnTarget.deliver(
              payload['preferredReference']?.toString(),
              link.message,
            );
        if (hadSession && !AppPreferences().isLoggedIn) return;
        if (returned) {
          await NativeMapShareBridge.channel.invokeMethod<void>('ackShare', {
            'id': payload['id'],
          });
          return;
        }
        final selected = await navigator.push<LeadChatSession>(
          MaterialPageRoute(
            settings: const RouteSettings(name: '/share-location'),
            builder: (_) => LocationRecipientScreen(
              link: link,
              repository: ChatSharingRepositoryImpl(sl<LeadChatApi>()),
              preferredReference: payload['preferredReference']?.toString(),
            ),
          ),
        );
        // An expired session may replace the navigator stack with Login.
        // Keep the native share until the authenticated shell returns.
        if (selected == null && hadSession && !AppPreferences().isLoggedIn) {
          return;
        }
        if (selected != null && mounted && navigator.mounted) {
          final reused = await ChatLocationReturnTarget.deliver(
            selected.reference,
            link.message,
          );
          if (!reused && mounted && navigator.mounted) {
            unawaited(
              navigator.push(
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    reference: selected.reference,
                    initialSharedLocation: link.message,
                  ),
                ),
              ),
            );
          }
        }
      }
      await NativeMapShareBridge.channel.invokeMethod<void>('ackShare', {
        'id': payload['id'],
      });
    } on MissingPluginException catch (_) {
      // No incoming-share bridge on desktop or older installed binaries.
    } on PlatformException catch (_) {
      // Keep the native pending item available for a later foreground retry.
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
