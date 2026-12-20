import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/core/utils/image_helper.dart';

class CustomNetworkImage extends StatelessWidget {
  final String imageUrl;
  final String? fallbackImageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double borderRadius;
  final BorderRadius? customBorderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CustomNetworkImage({
    super.key,
    required this.imageUrl,
    this.fallbackImageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.fill,
    this.borderRadius = 0.0,
    this.customBorderRadius,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final sanitizedUrl = ImageHelper.sanitizeUrl(imageUrl.trim());
    final rawFallback = fallbackImageUrl?.trim() ?? '';
    final sanitizedFallback = rawFallback.isEmpty
        ? ''
        : ImageHelper.sanitizeUrl(rawFallback);
    final activeUrl = sanitizedUrl.isNotEmpty
        ? sanitizedUrl
        : sanitizedFallback;
    final secondaryUrl =
        sanitizedUrl.isNotEmpty &&
            sanitizedFallback.isNotEmpty &&
            sanitizedFallback != sanitizedUrl
        ? sanitizedFallback
        : null;

    return ClipRRect(
      borderRadius: customBorderRadius ?? BorderRadius.circular(borderRadius),
      child: activeUrl.isEmpty
          ? (errorWidget ?? _buildErrorWidget())
          : _buildCachedImage(
              context,
              url: activeUrl,
              fallbackUrl: secondaryUrl,
            ),
    );
  }

  Widget _buildCachedImage(
    BuildContext context, {
    required String url,
    String? fallbackUrl,
  }) {
    return CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: width,
      fit: fit,
      placeholder: (context, _) => placeholder ?? _buildShimmer(context),
      errorWidget: (context, _, _) {
        if (fallbackUrl != null && fallbackUrl.isNotEmpty) {
          return _buildCachedImage(context, url: fallbackUrl);
        }
        return errorWidget ?? _buildErrorWidget();
      },
    );
  }

  Widget _buildShimmer(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: height ?? (constraints.hasBoundedHeight ? double.infinity : 100),
          width: width ?? (constraints.hasBoundedWidth ? double.infinity : 100),
          color: Colors.white,
        ),
      );
    });
  }

  Widget _buildErrorWidget() {
    return Container(
      height: height,
      width: width,
      color: Colors.grey[200],
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey,
        size: 30,
      ),
    );
  }
}
