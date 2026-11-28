import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/verified_badge.dart';

class HomeSectionBusinessCarouselCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool locationAvailable;
  final VoidCallback onTap;

  const HomeSectionBusinessCarouselCard({
    super.key,
    required this.item,
    required this.locationAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final image = item['logo_url']?.toString() ?? '';
    final name = item['name']?.toString() ?? '';
    final isVerified = item['verified'] == true || item['is_verified'] == true;
    final tagline =
        (item['tagline'] ?? item['business_type'] ?? item['category'])
            ?.toString() ??
        '';
    final rating = item['reviews_avg'] ?? item['avg_rating'];
    final city = item['city']?.toString() ?? '';

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(
          color: isDark
              ? AppColors.borderDark
              : Colors.grey.withValues(alpha: 0.15),
          width: 0.8,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Top Row: Business Name (up to 2 lines, never cut off) + Verified Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (isVerified) ...[
                    SizedBox(width: 4.w),
                    RoadikVerifiedBadge(size: 14.r),
                  ],
                ],
              ),
              SizedBox(height: 5.h),

              // 2. Bottom Row: Logo + Info Column + Action Button ("مراسلة")
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: image.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: image,
                            width: 34.r,
                            height: 34.r,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => _placeholder(),
                            placeholder: (_, _) => _placeholder(),
                          )
                        : _placeholder(),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (tagline.isNotEmpty)
                          Text(
                            tagline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: isDark ? Colors.white70 : Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        SizedBox(height: 2.h),
                        Row(
                          children: [
                            if (rating is num) ...[
                              Text(
                                '★ ${rating.toStringAsFixed(1)}',
                                style: TextStyle(
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade700,
                                ),
                              ),
                              SizedBox(width: 4.w),
                            ],
                            if (city.isNotEmpty)
                              Expanded(
                                child: Text(
                                  city,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9.5.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 7.w,
                      vertical: 3.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.45),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 11.sp,
                          color: const Color(0xFF10B981),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          AppStringsCatalog07.message.tr(context),
                          style: TextStyle(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    width: 38.r,
    height: 38.r,
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8.r),
    ),
    child: Icon(Icons.storefront_rounded, color: AppColors.primary, size: 20.r),
  );
}
