import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/data/reel_demo_media.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';

class RoadikReelItem {
  final String id;
  final String title;
  final String authorName;
  final String authorCategory;
  final String thumbnailPath;
  final String views;
  final String duration;
  final String price;
  final String tag;
  final int likes;

  const RoadikReelItem({
    required this.id,
    required this.title,
    required this.authorName,
    required this.authorCategory,
    required this.thumbnailPath,
    required this.views,
    required this.duration,
    required this.price,
    this.tag = AppStrings.forSale,
    this.likes = 22,
  });
}

class RoadikReelsHorizontalFeed extends StatelessWidget {
  const RoadikReelsHorizontalFeed({super.key});

  // Exactly matching Screenshot 1 Batch 2
  static const List<RoadikReelItem> reels = [
    RoadikReelItem(
      id: '1',
      title: 'Mercedes-Benz C-Class',
      authorName: 'القاهرة لمستلزمات السيارات · مدينة نصر',
      authorCategory: 'معارض وتأجير',
      thumbnailPath: 'assets/images/reels/reel_new_cars.webp',
      views: '18.4K',
      duration: '0:34',
      price: '2,970.00',
      tag: 'للبيع',
      likes: 22,
    ),
    RoadikReelItem(
      id: '2',
      title: 'Hyundai Elantra',
      authorName: 'القاهرة لمستلزمات السيارات · مدينة نصر',
      authorCategory: 'معارض وتأجير',
      thumbnailPath: 'assets/images/reels/reel_used_cars.webp',
      views: '29.1K',
      duration: '0:45',
      price: '1,600.00',
      tag: 'للبيع',
      likes: 13,
    ),
    RoadikReelItem(
      id: '3',
      title: 'باقة صيانة وفحص شامل للسيارات',
      authorName: 'ورشة القاهرة لصيانة السيارات · المعادي',
      authorCategory: 'صيانة وإصلاح',
      thumbnailPath: 'assets/images/reels/reel_maintenance.webp',
      views: '14.2K',
      duration: '0:52',
      price: '850.00',
      tag: 'للبيع',
      likes: 18,
    ),
    RoadikReelItem(
      id: '4',
      title: 'بطارية بوش الأصلية مع الضمان والتركيب',
      authorName: 'المركز الدولي للبطاريات والإطارات',
      authorCategory: 'إطارات وبطاريات',
      thumbnailPath: 'assets/images/reels/reel_batteries.webp',
      views: '41.8K',
      duration: '0:28',
      price: '3,200.00',
      tag: 'للبيع',
      likes: 11,
    ),
  ];

  void _openReelsAt(BuildContext context, int initialIndex) {
    HapticFeedback.mediumImpact();
    final playerItems = reels.map((r) {
      return ReelVideoItem(
        id: r.id,
        videoUrl: ReelDemoMedia.videoForPoster(r.thumbnailPath),
        thumbnailUrl: r.thumbnailPath,
        authorName: r.authorName,
        authorCategory: r.authorCategory,
        title: '${r.title} — السعر: ${r.price} ج.م',
        likesCount: r.likes * 100,
        phoneUrl: '+201000000000',
        isDemoData: true,
      );
    }).toList();

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, __, ___) => TikTokStyleReelPlayer(
          reels: playerItems,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header with Chic Vertical Accent Bar + Chic Capsule Button (فتح الخلاصة)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 4.w,
                      height: 18.h,
                      decoration: BoxDecoration(
                        color: AppColors.roadikRed,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        AppStrings.latestReels.tr(context),
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white
                              : AppColors.textPrimaryLight,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),

              // Chic Capsule Button: فتح الخلاصة
              Semantics(
                button: true,
                label: AppStrings.viewAllReels.tr(context),
                child: GestureDetector(
                  onTap: () => _openReelsAt(context, 0),
                  child: ExcludeSemantics(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 4.h,
                      ),

                      decoration: BoxDecoration(
                        color: AppColors.roadikRed.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: AppColors.roadikRed.withValues(alpha: 0.4),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppStrings.seeAll.tr(context),
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.roadikRed,
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            size: 15.sp,
                            color: AppColors.roadikRed,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // Horizontal Scrolling ListView of Reels (تسكروّل يمين وشمال)
          SizedBox(
            height: 220.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: reels.length,
              separatorBuilder: (_, __) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                final reel = reels[index];
                return SizedBox(
                  width: 140.w,
                  child: _buildReelCard(context, reel, index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReelCard(BuildContext context, RoadikReelItem reel, int index) {
    return GestureDetector(
      onTap: () => _openReelsAt(context, index),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF14171E),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Thumbnail Image
            Image.asset(
              reel.thumbnailPath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF1B202B),
                child: const Center(
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    color: Colors.white24,
                    size: 44,
                  ),
                ),
              ),
            ),

            // Top Badges Row (Likes left, Tag right) (Screenshot 1 Batch 2)
            Positioned(
              top: 10.h,
              left: 10.w,
              right: 10.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Likes pill
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${reel.likes}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 12.sp,
                        ),
                      ],
                    ),
                  ),

                  // Let the tag shrink on narrow screens instead of overflowing.
                  Flexible(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        reel.tag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Center Play Icon Button
            Center(
              child: Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white30, width: 1.0),
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 28.sp,
                ),
              ),
            ),

            // Bottom Gradient & Information (Price, Model, Author)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                      Colors.black.withValues(alpha: 0.95),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Price
                    Text(
                      reel.price,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Car Model Title
                    Text(
                      reel.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),

                    // Author / Store (Tappable to Seller Profile)
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/seller',
                          arguments: {
                            'public_id': 'seller-${reel.id}',
                            'name': reel.authorName,
                            'category': reel.authorCategory,
                            'is_verified': true,
                          },
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.storefront_rounded,
                            size: 11.sp,
                            color: AppColors.roadikYellow,
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              reel.authorName,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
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
