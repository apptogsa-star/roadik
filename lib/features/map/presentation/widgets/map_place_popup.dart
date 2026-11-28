import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'map_place_popup_content.dart';

class MapPlacePopup extends StatelessWidget {
  final Map<String, dynamic> place;
  final VoidCallback? onOpenChat;

  const MapPlacePopup({super.key, required this.place, this.onOpenChat});

  static void show(
    BuildContext context,
    Map<String, dynamic> place, {
    VoidCallback? onOpenChat,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MapPlacePopup(place: place, onOpenChat: onOpenChat),
    );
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

  Future<void> _launchWhatsApp(String? phone) async {
    final cleanPhone = (phone ?? '201012345678').replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    final uri = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchPhoneCall(String? phone) async {
    final phoneNum = phone ?? '201012345678';
    final uri = Uri.parse('tel:$phoneNum');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) => MapPlacePopupContent(
    place: place,
    onOpenChat: onOpenChat,
    onDirections: _launchDirections,
    onWhatsApp: _launchWhatsApp,
    onPhoneCall: _launchPhoneCall,
  );
}
