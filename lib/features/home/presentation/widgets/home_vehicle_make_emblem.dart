import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'home_category_section_cards.dart';

class HomeVehicleMakeEmblem extends StatelessWidget {
  const HomeVehicleMakeEmblem({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.padding,
    this.showShadow = false,
    this.assetPath,
    this.fallbackEmblem,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final double padding;
  final bool showShadow;
  final String? assetPath;
  final Widget? fallbackEmblem;

  @override
  Widget build(BuildContext context) {
    final discColor = AppColors.secondary;
    final hasImage = HomeCategoryVisualSpec.hasUsableRemoteImage(imageUrl);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: discColor, shape: BoxShape.circle),
      child: ClipOval(
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: hasImage
              ? CachedNetworkImage(
                  imageUrl: imageUrl!.trim(),
                  fit: BoxFit.contain,
                  placeholder: (_, _) => _fallback(),
                  errorWidget: (_, _, _) => _fallback(),
                )
              : _fallback(),
        ),
      ),
    );
  }

  Widget _fallback() =>
      fallbackEmblem ??
      (assetPath != null
          ? Image.asset(
              assetPath!,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _fallbackInitial(),
            )
          : _fallbackInitial());

  Widget _fallbackInitial() {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}
