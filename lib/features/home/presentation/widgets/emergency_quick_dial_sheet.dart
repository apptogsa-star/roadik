import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'emergency_quick_dial_sheet_ui.dart';

class EmergencyQuickDialFab extends StatelessWidget {
  const EmergencyQuickDialFab({super.key});

  static void showEmergencySheet(BuildContext context) {
    EmergencyQuickDialSheet.show(context);
  }

  Future<void> _openNearestGasStation() async {
    HapticFeedback.mediumImpact();
    // Launch Google Maps for the nearest gas station
    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=gas+station',
    );
    final Uri geoUrl = Uri.parse('geo:0,0?q=gas+station');

    try {
      if (await canLaunchUrl(geoUrl)) {
        await launchUrl(geoUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'أقرب محطة وقود',
      child: GestureDetector(
        onTap: _openNearestGasStation,
        onLongPress: () => showEmergencySheet(context),
        child: Container(
          width: 44.r,
          height: 44.r,
          decoration: BoxDecoration(
            color: AppColors.roadikYellow,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.10),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.local_gas_station_rounded,
              color: Colors.black87,
              size: 22.r,
            ),
          ),
        ),
      ),
    );
  }
}
