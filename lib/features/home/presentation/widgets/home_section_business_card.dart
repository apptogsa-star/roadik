import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/verified_badge.dart';

class HomeSectionBusinessCard extends StatelessWidget {
  const HomeSectionBusinessCard({
    super.key,
    required this.item,
    required this.locationAvailable,
    required this.onTap,
  });

  final Map<String, dynamic> item;
  final bool locationAvailable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = item['logo_url']?.toString() ?? '';
    final distance = item['distance_km'];
    final distanceLabel = locationAvailable && distance is num
        ? '${distance.toStringAsFixed(1)} ${AppStringsCatalog07.km.tr(context)}'
        : null;
    final rating = item['reviews_avg'] ?? item['avg_rating'];
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: image.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: image,
                        width: 54.r,
                        height: 54.r,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => _businessPlaceholder(),
                        placeholder: (_, _) => _businessPlaceholder(),
                      )
                    : _businessPlaceholder(),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item['name']?.toString() ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                        ),
                        if (item['verified'] == true) ...[
                          SizedBox(width: 4.w),
                          RoadikVerifiedBadge(size: 14.r),
                        ],
                      ],
                    ),
                    if ((item['tagline'] ?? item['business_type']) != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        (item['tagline'] ?? item['business_type']).toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                      ),
                    ],
                    SizedBox(height: 4.h),
                    Wrap(
                      spacing: 8.w,
                      children: [
                        if (item['city']?.toString().isNotEmpty == true)
                          Text(
                            item['city'].toString(),
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: Colors.grey,
                            ),
                          ),
                        if (distanceLabel != null)
                          Text(
                            distanceLabel,
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: AppColors.primary,
                            ),
                          ),
                        if (rating is num)
                          Text(
                            '★ ${rating.toStringAsFixed(1)}',
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: Colors.orange.shade700,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _businessPlaceholder() => Container(
    width: 58.r,
    height: 58.r,
    color: AppColors.primary.withValues(alpha: 0.1),
    child: Icon(Icons.storefront_rounded, color: AppColors.primary, size: 26.r),
  );
}
