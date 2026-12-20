import 'package:flutter/material.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/sharing/presentation/map_share_readiness.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/chat_location_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import '../../domain/entities/lead_chat_models.dart';
import '../../domain/entities/shared_map_link.dart';
import '../../domain/repositories/chat_sharing_repository.dart';
import '../widgets/location_recipient_header.dart';
import '../widgets/location_recipient_tile.dart';
import 'package:roadik/core/utils/app_colors.dart';

class LocationRecipientScreen extends StatefulWidget {
  const LocationRecipientScreen({
    super.key,
    required this.link,
    required this.repository,
    this.preferredReference,
  });
  final SharedMapLink link;
  final ChatSharingRepository repository;
  final String? preferredReference;

  @override
  State<LocationRecipientScreen> createState() =>
      _LocationRecipientScreenState();
}

class _LocationRecipientScreenState extends State<LocationRecipientScreen> {
  List<LeadChatSession> _chats = [];
  bool _loading = true, _failed = false;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    if (!AppPreferences().isLoggedIn) {
      MapShareReadiness.returnAfterLogin = true;
      setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final chats = await widget.repository.recipients();
      chats.sort((a, b) {
        if (a.reference == widget.preferredReference) return -1;
        if (b.reference == widget.preferredReference) return 1;
        return (b.lastActivityAt ?? DateTime(1970)).compareTo(
          a.lastActivityAt ?? DateTime(1970),
        );
      });
      if (mounted) {
        setState(() {
          _chats = chats;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    MapShareReadiness.returnAfterLogin = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final chats = _chats
        .where(
          (c) =>
              c.counterpartyName.toLowerCase().contains(query) ||
              c.contextLabel.toLowerCase().contains(query),
        )
        .toList();
    return Scaffold(
      backgroundColor: AppColors.of(context).bg,
      appBar: MainAppbar(
        title: ChatLocationStrings.choose.tr(context),
        showBottomBorder: true,
      ),
      body: !AppPreferences().isLoggedIn
          ? RoadikGuestPlaceholder(onLoggedIn: _load)
          : Column(
              children: [
                LocationRecipientHeader(
                  link: widget.link,
                  search: _searchController,
                  onChanged: (_) => setState(() {}),
                  compact: MediaQuery.viewInsetsOf(context).bottom > 0,
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _failed
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(ChatLocationStrings.loadFailed.tr(context)),
                              TextButton(
                                onPressed: _load,
                                child: Text(
                                  ChatLocationStrings.retry.tr(context),
                                ),
                              ),
                            ],
                          ),
                        )
                      : chats.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              (query.isEmpty
                                      ? ChatLocationStrings.empty
                                      : ChatLocationStrings.noMatches)
                                  .tr(context),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : ListView.separated(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.paddingOf(context).bottom + 16,
                          ),
                          itemCount: chats.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: AppColors.of(
                              context,
                            ).border.withValues(alpha: .5),
                          ),
                          itemBuilder: (context, index) =>
                              LocationRecipientTile(
                                chat: chats[index],
                                onTap: () =>
                                    Navigator.pop(context, chats[index]),
                              ),
                        ),
                ),
              ],
            ),
    );
  }
}
