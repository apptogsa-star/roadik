import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppIconButton extends StatelessWidget {
  final String? svgAsset;
  final IconData? icon;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? iconColor;
  final double radius;
  final double iconSize;

  const AppIconButton({
    super.key,
    this.svgAsset,
    this.icon,
    required this.onTap,
    this.backgroundColor,
    this.iconColor,
    this.radius = 18,
    this.iconSize = 18,
  }) : assert(svgAsset != null || icon != null);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        backgroundColor: backgroundColor ?? Theme.of(context).cardColor,
        radius: radius,
        child: svgAsset != null
            ? SvgPicture.asset(
                svgAsset!,
                colorFilter: ColorFilter.mode(iconColor ?? Theme.of(context).primaryColor, BlendMode.srcIn),
                width: iconSize,
              )
            : Icon(icon, color: iconColor ?? Theme.of(context).primaryColor, size: iconSize),
      ),
    );
  }
}
