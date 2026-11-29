import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class CircleImageWithBorder extends StatelessWidget {
  final double width;
  final double height;
  final String? imageUrl;
  final bool isBorder;
  final double borderWidth;
  final Color? borderColor;

  const CircleImageWithBorder({
    super.key,
    this.width = 63,
    this.height = 60,
    this.imageUrl,
    this.isBorder = true,
    this.borderWidth = 2,
    this.borderColor,
  });

  static const String defaultImage =
      "https://www.goroadik.com/images/default_avatar.png";

  @override
  Widget build(BuildContext context) {
    final image = imageUrl?.isNotEmpty == true ? imageUrl! : defaultImage;

    return Container(
      padding: EdgeInsets.all(borderWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isBorder ? (borderColor ?? AppColors.lightBarby) : Colors.transparent,
      ),
      child: Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: ClipOval(
          child: Image.network(
            image,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey.shade200,
                child: Icon(Icons.storefront_rounded, size: height * 0.5, color: Colors.grey),
              );
            },
          ),
        ),
      ),
    );
  }
}

class CustomAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final double? fontSize;
  final String? imageUrl;

  const CustomAvatar({
    super.key,
    required this.name,
    this.radius = 20,
    this.fontSize,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(imageUrl!),
      );
    }
    final initial =
        name.trim().isNotEmpty ? name.trim().characters.first.toUpperCase() : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: fontSize ?? (radius * 0.8),
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
