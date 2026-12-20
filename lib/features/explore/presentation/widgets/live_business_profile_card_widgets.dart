import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';

class LiveBusinessProfileBanner extends StatelessWidget {
  const LiveBusinessProfileBanner({
    super.key,
    required this.business,
    required this.isDark,
    required this.cardBackground,
  });

  final BusinessDetail business;
  final bool isDark;
  final Color cardBackground;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Cover Image
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 132.h,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (business.coverUrl != null && business.coverUrl!.isNotEmpty)
                  Image.network(
                    business.coverUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: isDark
                          ? const Color(0xFF1E2129)
                          : const Color(0xFFE2E8F0),
                    ),
                  )
                else
                  Container(
                    color: isDark
                        ? const Color(0xFF1E2129)
                        : const Color(0xFFE2E8F0),
                    child: Center(
                      child: Icon(
                        Icons.business_rounded,
                        size: 36.sp,
                        color: isDark ? Colors.white24 : Colors.black12,
                      ),
                    ),
                  ),
                // Scrim Gradient
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 44.h,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Overlapping Avatar (72x72, 3px ring) matching web proportion
          PositionedDirectional(
            start: 14.w,
            top: 96.h, // 132 - 36
            child: Container(
              width: 72.r,
              height: 72.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cardBackground,
                border: Border.all(color: cardBackground, width: 3.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: business.logoUrl != null && business.logoUrl!.isNotEmpty
                    ? Image.network(
                        business.logoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            BusinessProfilePlaceholderLogo(
                              name: business.name,
                              isDark: isDark,
                            ),
                      )
                    : BusinessProfilePlaceholderLogo(
                        name: business.name,
                        isDark: isDark,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LiveBusinessProfileStatsRow extends StatelessWidget {
  const LiveBusinessProfileStatsRow({
    super.key,
    required this.business,
    required this.isDark,
    required this.cardBorder,
    required this.textPrimary,
    required this.textSecondary,
  });

  final BusinessDetail business;
  final bool isDark;
  final Color cardBorder;
  final Color textPrimary;
  final Color textSecondary;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 6.h,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Rating Chip
        Container(
          padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
          decoration: BoxDecoration(
            color: const Color(
              0xFFF59E0B,
            ).withValues(alpha: isDark ? 0.2 : 0.1),
            borderRadius: BorderRadius.circular(7.r),
            border: Border.all(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star_rounded,
                color: const Color(0xFFF59E0B),
                size: 12.sp,
              ),
              SizedBox(width: 3.w),
              Text(
                '${(business.reviewsAverage ?? 5.0).toStringAsFixed(1)} (${business.reviewsCount})',
                style: TextStyle(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ),
        // Followers Chip
        if (business.followersCount > 0)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5),
              borderRadius: BorderRadius.circular(7.r),
              border: Border.all(color: cardBorder, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.people_alt_rounded,
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                  size: 12.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  '${business.followersCount}',
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                SizedBox(width: 3.w),
                Text(
                  Localizations.localeOf(context).languageCode == 'ar'
                      ? 'متابع'
                      : 'followers',
                  style: TextStyle(fontSize: 10.sp, color: textSecondary),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class BusinessProfilePlaceholderLogo extends StatelessWidget {
  const BusinessProfilePlaceholderLogo({
    super.key,
    required this.name,
    required this.isDark,
  });

  final String name;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
          ),
        ),
      ),
    );
  }
}
