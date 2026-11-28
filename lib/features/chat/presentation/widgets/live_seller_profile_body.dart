import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/chat/data/seller_api.dart';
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
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: EdgeInsets.only(bottom: 24.h),
        children: [
          if (currentSeller.coverUrl != null)
            Image.network(
              currentSeller.coverUrl!,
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
                    backgroundColor: const Color(0xFF1B1E26),
                    backgroundImage: currentSeller.avatarUrl == null
                        ? null
                        : NetworkImage(currentSeller.avatarUrl!),
                    child: currentSeller.avatarUrl == null
                        ? Icon(
                            Icons.person_outline_rounded,
                            size: 38.r,
                            color: const Color(0xFFF5C518),
                          )
                        : null,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  displayName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (category?.trim().isNotEmpty == true) ...[
                  SizedBox(height: 8.h),
                  Text(
                    category!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                  ),
                ],
                if (city?.trim().isNotEmpty == true) ...[
                  SizedBox(height: 6.h),
                  Text(
                    city!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 12.sp),
                  ),
                ],
                SizedBox(height: 26.h),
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
                SizedBox(height: 24.h),
                Text(
                  AppStringsCatalog09.carReelsAndVideos.tr(context),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                for (final reel in currentSeller.reels)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: reel.posterUrl.isEmpty
                        ? const Icon(
                            Icons.movie_outlined,
                            color: Colors.white70,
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
                      style: const TextStyle(color: Colors.white),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReelsScreen(initialReelSlug: reel.slug),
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
