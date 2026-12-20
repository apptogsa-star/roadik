import 'package:flutter/material.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'map_place_popup_content.dart';

class MapPlacePopup extends StatelessWidget {
  final Map<String, dynamic> place;
  final VoidCallback? onOpenChat;
  final BuildContext? parentContext;

  const MapPlacePopup({
    super.key,
    required this.place,
    this.onOpenChat,
    this.parentContext,
  });

  static void show(
    BuildContext context,
    Map<String, dynamic> place, {
    VoidCallback? onOpenChat,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MapPlacePopup(
        place: place,
        onOpenChat: onOpenChat,
        parentContext: context,
      ),
    );
  }

  bool get _isLive => place['isLive'] == true;

  String get _businessName =>
      place['name']?.toString().trim().isNotEmpty == true
          ? place['name'].toString().trim()
          : 'Roadik';

  String? get _businessSlug {
    final slug = place['slug']?.toString().trim();
    if (slug != null && slug.isNotEmpty) return slug;
    final id = place['id']?.toString().trim();
    if (id != null && id.isNotEmpty) return id;
    return null;
  }

  Future<void> _launchDirections(double? lat, double? lng) async {
    final latitude = lat ?? 30.0444;
    final longitude = lng ?? 31.2357;
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _startInAppChat(BuildContext sheetContext) async {
    final hostContext = parentContext;
    if (Navigator.of(sheetContext).canPop()) {
      Navigator.of(sheetContext).pop();
    }
    final actionContext = (hostContext != null && hostContext.mounted)
        ? hostContext
        : (sheetContext.mounted ? sheetContext : null);
    if (actionContext == null) return;

    await LeadContactCoordinator.instance.startChat(
      context: actionContext,
      isDemo: !_isLive,
      targetType: LeadTargetType.business,
      targetReference: _businessSlug,
      counterpartyName: _businessName,
      contextLabel: _businessName,
    );
  }

  Future<void> _launchPhoneCall(
    BuildContext sheetContext,
    String? phone,
  ) async {
    final hostContext = parentContext;
    if (Navigator.of(sheetContext).canPop()) {
      Navigator.of(sheetContext).pop();
    }
    final actionContext = (hostContext != null && hostContext.mounted)
        ? hostContext
        : (sheetContext.mounted ? sheetContext : null);
    if (actionContext == null) return;

    await LeadContactCoordinator.instance.startPhoneContact(
      context: actionContext,
      isDemo: !_isLive,
      targetType: LeadTargetType.business,
      targetReference: _businessSlug,
      phoneUrl: phone?.trim() ?? '',
      counterpartyName: _businessName,
      contextLabel: _businessName,
    );
  }

  @override
  Widget build(BuildContext context) => MapPlacePopupContent(
    place: place,
    onDirections: _launchDirections,
    onChat: () => _startInAppChat(context),
    onPhoneCall: (phone) => _launchPhoneCall(context, phone),
  );
}
