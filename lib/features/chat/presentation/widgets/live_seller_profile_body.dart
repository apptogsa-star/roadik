import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/media_url_resolver.dart';
import 'package:roadik/features/chat/data/seller_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';

class LiveSellerProfileBody extends StatelessWidget {
  const LiveSellerProfileBody({
    required this.seller,
    required this.loading,
    required this.error,
    required this.displayName,
    required this.fallbackCategory,
    required this.fallbackCity,
    required this.onRetry,
    required this.onRefresh,
    required this.onChat,
    required this.onPhone,
    this.topBanner,
    this.isOwnProfile = false,
    super.key,
  });

  final SellerDetail? seller;
  final bool loading;
  final String? error;
  final String displayName;
  final String? fallbackCategory;
  final String? fallbackCity;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final VoidCallback onChat;
  final VoidCallback? onPhone;
  final Widget? topBanner;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    final currentSeller = seller;
    if (loading && currentSeller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (currentSeller == null) {
      return Center(
        key: const ValueKey('live-seller-error'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error ?? AppStringsCatalog04.error.tr(context),
              style: const TextStyle(color: Colors.white70),
            ),
            TextButton(
              onPressed: onRetry,
              child: Text(AppStringsCatalog04.retry.tr(context)),
            ),
          ],
        ),
      );
    }

    final category = currentSeller.category ?? fallbackCategory;
    final city = currentSeller.city ?? fallbackCity;
    final resolvedAvatar = MediaUrlResolver.resolve(currentSeller.avatarUrl);
    final resolvedCover = MediaUrlResolver.resolve(currentSeller.coverUrl);
    final colors = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: EdgeInsets.only(bottom: 24.h),
        children: [
          if (topBanner != null)
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
              child: topBanner!,
            ),
          if (resolvedCover != null)
            Image.network(
              resolvedCover,
              height: 150.h,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => SizedBox(height: 80.h),
            ),
          Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 38.r,
                    backgroundColor: colors.isDark
                        ? const Color(0xFF1B1E26)
                        : const Color(0xFFEFF1F4),
                    backgroundImage: resolvedAvatar == null
                        ? null
                        : NetworkImage(resolvedAvatar),
                    child: resolvedAvatar == null
                        ? Icon(
                            Icons.person_outline_rounded,
                            size: 38.r,
                            color: colors.isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed,
                          )
                        : null,
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  displayName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 19.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (category?.trim().isNotEmpty == true) ...[
                  SizedBox(height: 6.h),
                  Text(
                    category!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 13.sp,
                    ),
                  ),
                ],
                if (city?.trim().isNotEmpty == true) ...[
                  SizedBox(height: 4.h),
                  Text(
                    city!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
                if (!isOwnProfile) ...[
                  SizedBox(height: 22.h),
                  ElevatedButton.icon(
                    key: const ValueKey('live-seller-chat'),
                    onPressed: onChat,
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: Text(AppStringsCatalog07.message.tr(context)),
                  ),
                  if (onPhone != null) ...[
                    SizedBox(height: 10.h),
                    OutlinedButton.icon(
                      key: const ValueKey('live-seller-phone'),
                      onPressed: onPhone,
                      icon: const Icon(Icons.call_outlined),
                      label: Text(AppStringsCatalog01.callAction.tr(context)),
                    ),
                  ],
                ],
                SizedBox(height: 22.h),
                Text(
                  AppStringsCatalog09.carReelsAndVideos.tr(context),
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (currentSeller.reels.isEmpty) ...[
                  SizedBox(height: 14.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 18.h,
                    ),
                    decoration: BoxDecoration(
                      color: colors.isDark
                          ? const Color(0xFF141720)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      isAr
                          ? 'لا توجد ريلات منشورة حاليًا'
                          : 'No published reels yet',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 12.5.sp,
                      ),
                    ),
                  ),
                ],
                for (final reel in currentSeller.reels)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: reel.posterUrl.isEmpty
                        ? Icon(
                            Icons.movie_outlined,
                            color: colors.textSecondary,
                          )
                        : Image.network(
                            reel.posterUrl,
                            width: 54,
                            height: 72,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.movie_outlined),
                          ),
                    title: Text(
                      reel.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.textPrimary),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReelsScreen(
                          initialReelSlug: reel.slug,
                          initialFilters: FeedQuery(
                            seller: currentSeller.publicId,
                          ),
                          scopeTitle: displayName,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
