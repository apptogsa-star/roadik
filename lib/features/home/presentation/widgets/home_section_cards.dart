import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';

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
    final image = item.raw['image_url']?.toString() ?? '';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: 106.w,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (image.isNotEmpty)
              ClipOval(
                child: CachedNetworkImage(
                  imageUrl: image,
                  width: 48.r,
                  height: 48.r,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => _placeholder(),
                  errorWidget: (_, _, _) => _placeholder(),
                ),
              )
            else
              CircleAvatar(
                radius: 24.r,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Icon(
                  Icons.category_outlined,
                  color: AppColors.primary,
                  size: 22.r,
                ),
              ),
            SizedBox(height: 7.h),
            Text(
              item.raw['name']?.toString() ?? '',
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

  Widget _placeholder() => CircleAvatar(
    radius: 24.r,
    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
    child: Icon(Icons.category_outlined, color: AppColors.primary, size: 22.r),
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
    final image =
        item.raw['mobile_image']?.toString() ??
        item.raw['image']?.toString() ??
        '';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image.isNotEmpty)
              CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: Colors.black12),
                errorWidget: (_, _, _) => Container(
                  color: Colors.black12,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              )
            else
              Container(
                color: Colors.black12,
                child: const Icon(Icons.image_not_supported_outlined),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.all(9.r),
                color: Colors.black.withValues(alpha: 0.55),
                child: Text(
                  item.raw['title']?.toString() ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                  ),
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
  });

  final Map<String, dynamic> item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = item['thumbnail_url']?.toString() ?? '';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image.isNotEmpty)
              CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: Colors.black12),
                errorWidget: (_, _, _) => Container(
                  color: Colors.black12,
                  child: const Icon(Icons.play_circle_outline_rounded),
                ),
              )
            else
              Container(
                color: Colors.black12,
                child: const Icon(Icons.play_circle_outline_rounded),
              ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0.35, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10.h,
              right: 10.w,
              child: Icon(
                Icons.play_circle_fill_rounded,
                color: Colors.white,
                size: 28.r,
              ),
            ),
            Positioned(
              right: 10.w,
              left: 10.w,
              bottom: 10.h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item['caption']?.toString() ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if ((item['seller_name'] ?? item['price_formatted']) !=
                      null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      [item['seller_name'], item['price_formatted']]
                          .where(
                            (value) =>
                                value != null && value.toString().isNotEmpty,
                          )
                          .join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white70, fontSize: 10.sp),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
