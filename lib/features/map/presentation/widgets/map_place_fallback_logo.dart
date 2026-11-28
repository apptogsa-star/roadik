import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class MapPlaceFallbackLogo extends StatelessWidget {
  const MapPlaceFallbackLogo({super.key, required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    IconData icon = Icons.storefront_rounded;
    Color color = AppColors.roadikRed;

    if (category.contains('????????????') ||
        category.contains('??????????????')) {
      icon = Icons.battery_charging_full_rounded;
      color = const Color(0xFFEC4899);
    } else if (category.contains('????????') ||
        category.contains('??????????')) {
      icon = Icons.local_gas_station_rounded;
      color = const Color(0xFFF97316);
    } else if (category.contains('????????????????') ||
        category.contains('??????')) {
      icon = Icons.build_rounded;
      color = const Color(0xFF10B981);
    } else if (category.contains('??????')) {
      icon = Icons.local_shipping_rounded;
      color = const Color(0xFF3B82F6);
    } else if (category.contains('????????') ||
        category.contains('????????????')) {
      icon = Icons.directions_car_filled_rounded;
      color = const Color(0xFF06B6D4);
    }

    return Container(
      color: color.withValues(alpha: 0.12),
      child: Center(
        child: Icon(icon, color: color, size: 28.sp),
      ),
    );
  }
}
