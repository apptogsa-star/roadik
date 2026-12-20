import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/core/utils/media_url_resolver.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final Color? backgroundColor;
  final bool isLoading;

  const UserAvatar({
    super.key,
    this.imageUrl,
    this.radius = 24,
    this.backgroundColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBackgroundColor = backgroundColor ?? Theme.of(context).cardColor;
    
    return CircleAvatar(
      radius: radius,
      backgroundColor: effectiveBackgroundColor,
      child: ClipOval(
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(8.0),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final resolvedUrl = MediaUrlResolver.resolve(imageUrl);
    if (MediaUrlResolver.isRemoteUrl(resolvedUrl)) {
      return Image.network(
        resolvedUrl!,
        fit: BoxFit.cover,
        width: radius * 2,
        height: radius * 2,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
              strokeWidth: 2,
            ),
          );
        },
      );
    }

    if (MediaUrlResolver.isLocalAsset(resolvedUrl)) {
      return Image.asset(
        resolvedUrl!,
        fit: BoxFit.cover,
        width: radius * 2,
        height: radius * 2,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    }

    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return SvgPicture.asset(
      AppAssets.manLogo,
      fit: BoxFit.cover,
      width: radius * 2,
      height: radius * 2,
    );
  }
}
