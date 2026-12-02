import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/home/presentation/widgets/home_category_section_cards.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_grid_card_components.dart';

class HomeSectionCategoryCard extends StatelessWidget {
  const HomeSectionCategoryCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final HomeSectionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = item.raw['name']?.toString() ?? '';
    final slug = item.raw['slug']?.toString() ?? '';
    final image =
        (item.raw['image_url'] ?? item.raw['image'])?.toString() ?? '';
    final useRemoteImage = HomeCategoryVisualSpec.hasUsableRemoteImage(image);
    final spec = HomeCategoryVisualSpec.resolve(slug: slug, name: name);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? spec.accent : AppColors.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: 106.w,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark
                ? const Color(0xFF262C3A)
                : Colors.black.withValues(alpha: 0.06),
            width: 0.9,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (useRemoteImage)
              ClipOval(
                child: CachedNetworkImage(
                  imageUrl: image.trim(),
                  width: 48.r,
                  height: 48.r,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => _placeholder(spec.icon, iconColor),
                  errorWidget: (_, _, _) => _placeholder(spec.icon, iconColor),
                ),
              )
            else if (spec.fallbackAssetPath != null)
              ClipOval(
                child: Image.asset(
                  spec.fallbackAssetPath!,
                  width: 48.r,
                  height: 48.r,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _placeholder(spec.icon, iconColor),
                ),
              )
            else
              _placeholder(spec.icon, iconColor),
            SizedBox(height: 7.h),
            Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(IconData icon, Color accent) => CircleAvatar(
    radius: 24.r,
    backgroundColor: accent.withValues(alpha: 0.14),
    child: Icon(icon, color: accent, size: 22.r),
  );
}

class HomeSectionSliderCard extends StatelessWidget {
  const HomeSectionSliderCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final HomeSectionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final banner = BannerModel.fromJson(item.raw);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomNetworkImage(
              imageUrl: banner.image,
              fallbackImageUrl: banner.fallbackImage,
              fit: BoxFit.cover,
              placeholder: Container(color: Colors.black12),
              errorWidget: Container(
                color: Colors.black12,
                child: const Icon(Icons.image_not_supported_outlined),
              ),
            ),
            if ((banner.title?.isNotEmpty ?? false) ||
                (banner.buttonText?.isNotEmpty ?? false))
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.all(9.r),
                  color: Colors.black.withValues(alpha: 0.55),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (banner.title?.isNotEmpty ?? false)
                        Text(
                          banner.title!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      if (banner.buttonText?.isNotEmpty ?? false)
                        Padding(
                          padding: EdgeInsets.only(top: 3.h),
                          child: Text(
                            banner.buttonText!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.roadikYellow,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class HomeSectionReelCard extends StatelessWidget {
  const HomeSectionReelCard({
    super.key,
    required this.item,
    required this.onTap,
    this.defaultIntent,
  });

  final Map<String, dynamic> item;
  final VoidCallback onTap;
  final String? defaultIntent;

  @override
  Widget build(BuildContext context) {
    final photos = item['photos'];
    String? firstPhoto;
    if (photos is List && photos.isNotEmpty) {
      final first = photos.first;
      if (first is String && first.trim().isNotEmpty) {
        firstPhoto = first.trim();
      } else if (first is Map) {
        firstPhoto = (first['url'] ?? first['path'])?.toString().trim();
      }
    }
    final posterUrl =
        _nonEmpty(firstPhoto) ??
        _nonEmpty(item['thumbnail_url']) ??
        _nonEmpty(item['poster_url']) ??
        _nonEmpty(item['cover_url']) ??
        '';
    final videoUrl = _nonEmpty(item['video_url']);
    final businessLogoUrl =
        _nonEmpty(item['seller_avatar']) ??
        _nonEmpty(item['business_logo']) ??
        _nonEmpty(item['logo_url']);
    final slug = _nonEmpty(item['slug']) ?? _nonEmpty(item['id']) ?? '';
    final title =
        _nonEmpty(item['vehicle_headline']) ?? _nonEmpty(item['caption']) ?? '';
    final priceLabel = _nonEmpty(item['price_formatted']);
    final categoryRaw = item['category'];
    final categoryText = categoryRaw is Map
        ? (_nonEmpty(categoryRaw['name']) ?? '')
        : (_nonEmpty(categoryRaw) ?? '');
    final intent = _nonEmpty(item['intent']) ?? defaultIntent;
    final isSold = item['is_sold'] == true;
    final viewsCount = _asInt(item['views_count']);
    final likesCount = _asInt(item['likes_count']);

    final IconData metricIcon;
    final String metricLabel;
    if (viewsCount != null && viewsCount > 0) {
      metricIcon = Icons.play_arrow_rounded;
      metricLabel = _formatCompactCount(viewsCount);
    } else if (likesCount != null && likesCount > 0) {
      metricIcon = Icons.favorite;
      metricLabel = _formatCompactCount(likesCount);
    } else {
      metricIcon = Icons.play_arrow_rounded;
      metricLabel = '';
    }

    return ExploreStyleReelGridCard(
      posterUrl: posterUrl,
      slug: slug,
      videoUrl: videoUrl,
      businessLogoUrl: businessLogoUrl,
      title: title,
      priceLabel: priceLabel,
      metricIcon: metricIcon,
      metricLabel: metricLabel,
      intent: intent,
      categoryText: categoryText,
      isSold: isSold,
      onTap: onTap,
    );
  }

  static String? _nonEmpty(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString().trim() ?? '');
  }

  static String _formatCompactCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '$count';
  }
}
