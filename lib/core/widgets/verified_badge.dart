import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RoadikVerifiedBadge extends StatelessWidget {
  final double? size;
  final bool? isDark;
  const RoadikVerifiedBadge({super.key, this.size, this.isDark});

  @override
  Widget build(BuildContext context) {
    final dark = isDark ?? (Theme.of(context).brightness == Brightness.dark);
    final s = size ?? 18.r;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF082F49) : const Color(0xFFE0F2FE),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          Icons.check_rounded,
          size: s * 0.70,
          color: dark ? const Color(0xFF7DD3FC) : const Color(0xFF0284C7),
        ),
      ),
    );
  }
}
