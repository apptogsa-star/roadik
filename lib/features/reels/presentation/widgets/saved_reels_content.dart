import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_grid_card_components.dart';
import 'saved_reels_shimmer.dart';

class SavedReelsContent extends StatelessWidget {
  const SavedReelsContent({
    required this.authenticated,
    required this.loading,
    required this.loadingMore,
    required this.hasMore,
    required this.items,
    required this.error,
    required this.workingSlugs,
    required this.onRefresh,
    required this.onRetry,
    required this.onLoadMore,
    required this.onUnsave,
    super.key,
  });

  final bool authenticated;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final List<FeedReel> items;
  final String? error;
  final Set<String> workingSlugs;
  final Future<void> Function() onRefresh;
  final ValueChanged<bool> onRetry;
  final VoidCallback onLoadMore;
  final ValueChanged<FeedReel> onUnsave;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: MainAppbar(
        title: AppStringsCatalog09.savedReels.tr(context),
        showBottomBorder: true,
      ),
      body: !authenticated
          ? RoadikGuestPlaceholder(
              icon: Icons.bookmark_border_rounded,
              title: AppStringsCatalog09.savedReels.tr(context),
              message: AppStringsCatalog10.guestModeMessage.tr(context),
              onLoggedIn: onRefresh,
            )
          : loading && items.isEmpty
          ? const SavedReelsShimmer()
          : RefreshIndicator(
              onRefresh: onRefresh,
              child: ListView(
                padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 24.h),
                children: [
                  if (error != null)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 48.h,
                        horizontal: 8.w,
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          vertical: 30.h,
                          horizontal: 20.w,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 64.r,
                              height: 64.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.roadikRed.withValues(
                                  alpha: colors.isDark ? 0.14 : 0.10,
                                ),
                                border: Border.all(
                                  color: AppColors.roadikRed.withValues(
                                    alpha: 0.35,
                                  ),
                                  width: 1.2,
                                ),
                              ),
                              child: Icon(
                                Icons.wifi_off_rounded,
                                color: AppColors.roadikRed,
                                size: 28.r,
                              ),
                            ),
                            SizedBox(height: 14.h),
                            Text(
                              isAr
                                  ? 'تعذر تحميل الريلز المحفوظة'
                                  : 'Couldn\'t load saved reels',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              error!,
                              key: const ValueKey('saved-reels-error'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 12.5.sp,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: 18.h),
                            ElevatedButton.icon(
                              key: const ValueKey('saved-reels-retry'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                                foregroundColor: colors.isDark
                                    ? Colors.black
                                    : Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 22.w,
                                  vertical: 10.h,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                              onPressed: () => onRetry(items.isNotEmpty),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: Text(
                                AppStringsCatalog04.retry.tr(context),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (error == null && items.isEmpty)
                    Padding(
                      key: const ValueKey('saved-reels-empty'),
                      padding: EdgeInsets.symmetric(
                        vertical: 56.h,
                        horizontal: 12.w,
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          vertical: 32.h,
                          horizontal: 20.w,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 68.r,
                              height: 68.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: (colors.isDark
                                        ? AppColors.roadikYellow
                                        : AppColors.roadikRed)
                                    .withValues(alpha: 0.12),
                                border: Border.all(
                                  color: (colors.isDark
                                          ? AppColors.roadikYellow
                                          : AppColors.roadikRed)
                                      .withValues(alpha: 0.35),
                                  width: 1.2,
                                ),
                              ),
                              child: Icon(
                                Icons.bookmark_border_rounded,
                                color: colors.isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                                size: 32.r,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              AppStringsCatalog09.savedReels.tr(context),
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              AppStringsCatalog09.savedReelsEmptyHint
                                  .tr(context),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 12.sp,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (items.isNotEmpty)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 12.h,
                        childAspectRatio: 0.62,
                      ),
                      itemBuilder: (context, index) {
                        final reel = items[index];
                        return _SavedReelCard(
                          reel: reel,
                          isWorking: workingSlugs.contains(reel.slug),
                          onUnsave: () => onUnsave(reel),
                        );
                      },
                    ),
                  if (hasMore && error == null) ...[
                    SizedBox(height: 12.h),
                    Center(
                      child: OutlinedButton(
                        onPressed: loadingMore ? null : onLoadMore,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.isDark
                              ? AppColors.roadikYellow
                              : AppColors.roadikRed,
                          side: BorderSide(color: colors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: Text(AppStringsCatalog02.more.tr(context)),
                      ),
                    ),
                  ],
                  if (loadingMore) ...[
                    SizedBox(height: 12.h),
                    const Center(child: CircularProgressIndicator()),
                  ],
                ],
              ),
            ),
    );
  }
}

class _SavedReelCard extends StatelessWidget {
  const _SavedReelCard({
    required this.reel,
    required this.isWorking,
    required this.onUnsave,
  });

  final FeedReel reel;
  final bool isWorking;
  final VoidCallback onUnsave;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final title = reel.caption.isEmpty ? reel.sellerName : reel.caption;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReelsScreen(initialReelSlug: reel.slug),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: colors.border, width: 1.0),
          color: const Color(0xFF12151C),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Vertical 9:16 Reel Thumbnail
            ReelCardCoverImage(
              posterUrl: reel.posterUrl,
              slug: reel.slug,
              videoUrl: reel.videoUrl,
              businessLogoUrl: reel.sellerAvatarUrl,
            ),

            // 2. Top & Bottom Cinematic Gradient Scrim
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.28, 0.58, 1.0],
                  colors: [
                    Color(0x66000000),
                    Color(0x00000000),
                    Color(0x26000000),
                    Color(0xE6000000),
                  ],
                ),
              ),
            ),

            // 3. Top-Start: Reel Indicator Pill
            PositionedDirectional(
              top: 8.h,
              start: 8.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.5.h),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 13.r,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      isAr ? 'ريل' : 'Reel',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 4. Top-End: Bookmark / Unsave Action Button
            PositionedDirectional(
              top: 6.h,
              end: 6.w,
              child: Material(
                color: Colors.black.withValues(alpha: 0.55),
                shape: CircleBorder(
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.16),
                    width: 0.8,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('unsave-${reel.slug}'),
                  onTap: isWorking ? null : onUnsave,
                  child: SizedBox(
                    width: 32.r,
                    height: 32.r,
                    child: Center(
                      child: isWorking
                          ? SizedBox(
                              width: 14.r,
                              height: 14.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.roadikYellow,
                              ),
                            )
                          : Icon(
                              Icons.bookmark_rounded,
                              color: AppColors.roadikYellow,
                              size: 18.r,
                            ),
                    ),
                  ),
                ),
              ),
            ),

            // 5. Subtle Center Play Affordance (when poster exists)
            if (reel.posterUrl.isNotEmpty)
              Center(
                child: Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.38),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                      width: 1.0,
                    ),
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 22.r,
                  ),
                ),
              ),

            // 6. Bottom Reel Caption & Seller Metadata
            PositionedDirectional(
              start: 10.w,
              end: 10.w,
              bottom: 10.h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.sp,
                      height: 1.3,
                      shadows: const [
                        Shadow(
                          color: Colors.black54,
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  if (reel.caption.isNotEmpty &&
                      reel.sellerName.isNotEmpty) ...[
                    SizedBox(height: 5.h),
                    Row(
                      children: [
                        Icon(
                          Icons.storefront_rounded,
                          color: AppColors.roadikYellow,
                          size: 12.r,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            reel.sellerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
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
