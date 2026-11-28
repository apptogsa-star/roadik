import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';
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
    return Scaffold(
      backgroundColor: colors.surface,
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
                padding: const EdgeInsets.all(16),
                children: [
                  if (error != null) ...[
                    Text(
                      error!,
                      key: const ValueKey('saved-reels-error'),
                      style: TextStyle(color: colors.textSecondary),
                    ),
                    TextButton(
                      key: const ValueKey('saved-reels-retry'),
                      onPressed: () => onRetry(items.isNotEmpty),
                      child: Text(AppStringsCatalog04.retry.tr(context)),
                    ),
                  ],
                  if (error == null && items.isEmpty)
                    Padding(
                      key: const ValueKey('saved-reels-empty'),
                      padding: EdgeInsets.symmetric(
                        vertical: 48.h,
                        horizontal: 24.w,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68.r,
                            height: 68.r,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.cardBackground,
                              border: Border.all(
                                color: colors.border.withValues(alpha: 0.6),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.bookmark_border_rounded,
                              color: AppColors.roadikYellow,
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
                            AppStringsCatalog09.savedReelsEmptyHint.tr(context),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 12.sp,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final reel in items)
                    _SavedReelTile(
                      reel: reel,
                      isWorking: workingSlugs.contains(reel.slug),
                      onUnsave: () => onUnsave(reel),
                    ),
                  if (hasMore && error == null)
                    TextButton(
                      onPressed: loadingMore ? null : onLoadMore,
                      child: Text(AppStringsCatalog02.more.tr(context)),
                    ),
                  if (loadingMore)
                    const Center(child: CircularProgressIndicator()),
                ],
              ),
            ),
    );
  }
}

class _SavedReelTile extends StatelessWidget {
  const _SavedReelTile({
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
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Material(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 52,
              height: 68,
              child: reel.posterUrl.isEmpty
                  ? const _SavedReelPlaceholder()
                  : Image.network(
                      reel.posterUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _SavedReelPlaceholder(),
                    ),
            ),
          ),
          title: Text(
            reel.caption.isEmpty ? reel.sellerName : reel.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          subtitle: reel.caption.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    reel.sellerName,
                    style: TextStyle(color: colors.textSecondary, fontSize: 12),
                  ),
                ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReelsScreen(initialReelSlug: reel.slug),
            ),
          ),
          trailing: IconButton(
            key: ValueKey('unsave-${reel.slug}'),
            onPressed: isWorking ? null : onUnsave,
            icon: const Icon(
              Icons.bookmark_rounded,
              color: AppColors.roadikYellow,
            ),
            tooltip: AppStringsCatalog05.removeBtnLabelText.tr(context),
          ),
        ),
      ),
    );
  }
}

class _SavedReelPlaceholder extends StatelessWidget {
  const _SavedReelPlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFF0C0E12),
    child: const Icon(
      Icons.play_circle_fill_rounded,
      color: AppColors.roadikYellow,
      size: 28,
    ),
  );
}
