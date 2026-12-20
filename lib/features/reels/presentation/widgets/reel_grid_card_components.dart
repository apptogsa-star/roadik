import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/reels/services/reel_thumbnail_service.dart';
import 'package:shimmer/shimmer.dart';

typedef ReelIntentBadge = ({String label, Color bgColor});

/// Resolves the localized intent pill (`للبيع`, `للإيجار`, `خدمة`) for a reel card.
ReelIntentBadge? resolveReelIntentBadge({
  required String? intent,
  required String categoryText,
  required String titleText,
  required bool isArabic,
}) {
  final raw = (intent ?? '').trim().toLowerCase();
  if (raw.isNotEmpty) {
    if (raw == 'service' || raw == 'services') {
      return (
        label: isArabic ? 'خدمة' : 'Service',
        bgColor: const Color(0xCC047857),
      );
    }
    if (raw == 'rental' || raw == 'rent' || raw == 'for_rent') {
      return (
        label: isArabic ? 'للإيجار' : 'For rent',
        bgColor: const Color(0xB318181B),
      );
    }
    if (raw == 'sale' ||
        raw == 'for_sale' ||
        raw == 'commercial' ||
        raw == 'sell' ||
        raw == 'buy') {
      return (
        label: isArabic ? 'للبيع' : 'For sale',
        bgColor: const Color(0xB318181B),
      );
    }
  }

  final combined = '$categoryText $titleText'.toLowerCase();
  if (combined.contains('خدم') ||
      combined.contains('صيان') ||
      combined.contains('ورش') ||
      combined.contains('غسيل') ||
      combined.contains('تلميع') ||
      combined.contains('service')) {
    return (
      label: isArabic ? 'خدمة' : 'Service',
      bgColor: const Color(0xCC047857),
    );
  }
  if (combined.contains('إيجار') ||
      combined.contains('ايجار') ||
      combined.contains('rent')) {
    return (
      label: isArabic ? 'للإيجار' : 'For rent',
      bgColor: const Color(0xB318181B),
    );
  }
  if (combined.contains('بيع') ||
      combined.contains('معارض') ||
      combined.contains('جديدة') ||
      combined.contains('مستعمل') ||
      combined.contains('سيارات') ||
      combined.contains('dealership') ||
      combined.contains('sale')) {
    return (
      label: isArabic ? 'للبيع' : 'For sale',
      bgColor: const Color(0xB318181B),
    );
  }

  return null;
}

/// Renders a reel card cover from [posterUrl], or asynchronously extracts and caches
/// a lightweight first frame JPEG when [posterUrl] is empty and [videoUrl] is remote.
/// While loading (or if extraction fails), displays an elegant branded fallback using
/// the business logo (or Roadik emblem) with a subtle shimmer while active.
class ReelCardCoverImage extends StatefulWidget {
  const ReelCardCoverImage({
    super.key,
    required this.posterUrl,
    required this.slug,
    this.videoUrl,
    this.businessLogoUrl,
    this.fallbackAssetPath,
  });

  final String posterUrl;
  final String slug;
  final String? videoUrl;
  final String? businessLogoUrl;
  final String? fallbackAssetPath;

  @override
  State<ReelCardCoverImage> createState() => _ReelCardCoverImageState();
}

class _ReelCardCoverImageState extends State<ReelCardCoverImage> {
  String? _extractedPath;
  String? _resolvedPosterUrl;
  String? _resolvedLogoUrl;
  bool _isExtracting = false;
  String? _activeCacheKey;
  bool _resolveStarted = false;

  @override
  void initState() {
    super.initState();
    _applySyncCacheHit();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_resolveStarted) {
      _resolveStarted = true;
      _resolveVideoThumbnailIfNeeded(
        locale: Localizations.maybeLocaleOf(context)?.languageCode ?? 'ar',
      );
    }
  }

  @override
  void didUpdateWidget(covariant ReelCardCoverImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.posterUrl != widget.posterUrl ||
        oldWidget.videoUrl != widget.videoUrl ||
        oldWidget.slug != widget.slug) {
      _cancelActiveIfNeeded();
      _extractedPath = null;
      _resolvedPosterUrl = null;
      _resolvedLogoUrl = null;
      _isExtracting = false;
      _resolveStarted = true;
      _applySyncCacheHit();
      _resolveVideoThumbnailIfNeeded(
        locale: Localizations.maybeLocaleOf(context)?.languageCode ?? 'ar',
      );
    }
  }

  @override
  void dispose() {
    _cancelActiveIfNeeded();
    super.dispose();
  }

  void _cancelActiveIfNeeded() {
    final key = _activeCacheKey;
    if (_isExtracting && key != null) {
      ReelThumbnailService.instance.cancelPending(key);
    }
    _activeCacheKey = null;
  }

  bool _applySyncCacheHit() {
    if (widget.posterUrl.trim().isNotEmpty) return true;
    final videoUrl = widget.videoUrl?.trim() ?? '';
    final slug = widget.slug.trim();
    final cacheKey = slug.isNotEmpty ? slug : videoUrl;
    if (cacheKey.isEmpty) return true;

    final syncCover = ReelThumbnailService.instance.getCachedCoverSync(
      cacheKey,
    );
    if (syncCover != null) {
      _extractedPath = syncCover.localFilePath;
      _resolvedPosterUrl = syncCover.remotePosterUrl;
      _resolvedLogoUrl = syncCover.businessLogoUrl;
      _isExtracting = false;
      return true;
    }
    return false;
  }

  void _resolveVideoThumbnailIfNeeded({required String locale}) {
    if (_applySyncCacheHit()) return;

    final videoUrl = widget.videoUrl?.trim() ?? '';
    final slug = widget.slug.trim();
    final cacheKey = slug.isNotEmpty ? slug : videoUrl;
    if (cacheKey.isEmpty) return;

    if (ReelThumbnailService.instance.isInFailureCooldown(cacheKey)) {
      _isExtracting = false;
      return;
    }

    if (videoUrl.startsWith('http')) {
      _isExtracting = true;
      _activeCacheKey = cacheKey;
      ReelThumbnailService.instance
          .getThumbnailPath(cacheKey: cacheKey, videoUrl: videoUrl)
          .then((path) {
            if (!mounted || _activeCacheKey != cacheKey) return;
            setState(() {
              _extractedPath = path;
              _isExtracting = false;
              _activeCacheKey = null;
            });
          });
      return;
    }

    // For `/home` rail items that omit `video_url` and `thumbnail_url`,
    // resolve the reel's poster/video frame via batch DiscoveryApi / FeedApi.
    if (slug.isNotEmpty && ReelThumbnailService.instance.canResolveBySlug) {
      _isExtracting = true;
      _activeCacheKey = slug;
      ReelThumbnailService.instance
          .resolveCoverBySlug(slug: slug, locale: locale)
          .then((res) {
            if (!mounted || _activeCacheKey != slug) return;
            setState(() {
              _extractedPath = res?.localFilePath;
              _resolvedPosterUrl = res?.remotePosterUrl;
              _resolvedLogoUrl = res?.businessLogoUrl;
              _isExtracting = false;
              _activeCacheKey = null;
            });
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawPoster = widget.posterUrl.trim();
    final poster = rawPoster.isNotEmpty
        ? rawPoster
        : (_resolvedPosterUrl?.trim() ?? '');
    Widget content;

    if (poster.startsWith('http')) {
      content = CachedNetworkImage(
        key: ValueKey('net:$poster'),
        imageUrl: poster,
        fit: BoxFit.cover,
        memCacheWidth: 360,
        fadeInDuration: const Duration(milliseconds: 180),
        placeholder: (_, _) => _fallbackTile(loading: true),
        errorWidget: (_, _, _) => _fallbackTile(loading: false),
      );
    } else if (poster.isNotEmpty) {
      content = Image.asset(
        poster,
        key: ValueKey('asset:$poster'),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackTile(loading: false),
      );
    } else if (_extractedPath != null) {
      content = Image.file(
        File(_extractedPath!),
        key: ValueKey('file:$_extractedPath'),
        fit: BoxFit.cover,
        cacheWidth: 360,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _fallbackTile(loading: false),
      );
    } else if (widget.fallbackAssetPath != null &&
        widget.videoUrl?.startsWith('http') != true) {
      content = Image.asset(
        widget.fallbackAssetPath!,
        key: ValueKey('fallback:${widget.fallbackAssetPath}'),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackTile(loading: false),
      );
    } else {
      content = _fallbackTile(
        key: ValueKey('placeholder:${_isExtracting ? 'loading' : 'idle'}'),
        loading: _isExtracting,
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        fit: StackFit.expand,
        children: [
          ...previousChildren,
          if (currentChild != null) currentChild,
        ],
      ),
      child: content,
    );
  }

  Widget _fallbackTile({Key? key, required bool loading}) {
    final logoUrl =
        (widget.businessLogoUrl?.trim().isNotEmpty == true
            ? widget.businessLogoUrl!.trim()
            : _resolvedLogoUrl?.trim()) ??
        '';
    final hasBusinessLogo = logoUrl.startsWith('http');

    return Container(
      key: key,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1C212E), Color(0xFF11151F)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (loading)
            Shimmer.fromColors(
              baseColor: const Color(0xFF1A1F2B),
              highlightColor: const Color(0xFF293042),
              period: const Duration(milliseconds: 1400),
              child: const ColoredBox(color: Color(0xFF1A1F2B)),
            ),
          Center(
            child: Container(
              width: 44.r,
              height: 44.r,
              padding: hasBusinessLogo ? EdgeInsets.zero : EdgeInsets.all(9.r),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                  width: 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: hasBusinessLogo
                  ? Opacity(
                      opacity: loading ? 0.72 : 0.85,
                      child: CachedNetworkImage(
                        imageUrl: logoUrl,
                        fit: BoxFit.cover,
                        memCacheWidth: 128,
                        placeholder: (_, _) => _roadikEmblem(),
                        errorWidget: (_, _, _) => _roadikEmblem(),
                      ),
                    )
                  : _roadikEmblem(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roadikEmblem() {
    return Image.asset(
      AppAssets.roadikEmblemWhite,
      fit: BoxFit.contain,
      color: Colors.white.withValues(alpha: 0.30),
      errorBuilder: (_, _, _) => Icon(
        Icons.play_circle_outline_rounded,
        color: Colors.white30,
        size: 22.r,
      ),
    );
  }
}

/// Shared Explore-style reel grid card: top intent/sold pill + metric pill in one row,
/// full-bleed cover/extracted first-frame, and 2-line title at the bottom.
class ExploreStyleReelGridCard extends StatelessWidget {
  const ExploreStyleReelGridCard({
    super.key,
    required this.posterUrl,
    required this.slug,
    required this.title,
    required this.metricIcon,
    required this.metricLabel,
    required this.onTap,
    this.videoUrl,
    this.businessLogoUrl,
    this.intent,
    this.categoryText = '',
    this.isSold = false,
    this.priceLabel,
    this.fallbackAssetPath,
  });

  final String posterUrl;
  final String slug;
  final String? videoUrl;
  final String? businessLogoUrl;
  final String title;
  final IconData metricIcon;
  final String metricLabel;
  final String? intent;
  final String categoryText;
  final bool isSold;
  final String? priceLabel;
  final String? fallbackAssetPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final intentInfo = isSold
        ? (
            label: isArabic ? 'مُباع' : 'Sold',
            bgColor: AppColors.roadikRed.withValues(alpha: 0.90),
          )
        : resolveReelIntentBadge(
            intent: intent,
            categoryText: categoryText,
            titleText: title,
            isArabic: isArabic,
          );

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ReelCardCoverImage(
              posterUrl: posterUrl,
              slug: slug,
              videoUrl: videoUrl,
              businessLogoUrl: businessLogoUrl,
              fallbackAssetPath: fallbackAssetPath,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.28, 0.55, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.24),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 5.h,
              left: 5.w,
              right: 5.w,
              child: Row(
                mainAxisAlignment: intentInfo != null
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.end,
                children: [
                  if (intentInfo != null)
                    Flexible(
                      flex: 3,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: intentInfo.bgColor,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          intentInfo.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8.5.sp,
                            fontWeight: FontWeight.w600,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  if (intentInfo != null && metricLabel.isNotEmpty)
                    SizedBox(width: 4.w),
                  if (metricLabel.isNotEmpty)
                    Flexible(
                      flex: 2,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 5.5.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(metricIcon, color: Colors.white, size: 9.sp),
                              SizedBox(width: 2.5.w),
                              Text(
                                metricLabel,
                                maxLines: 1,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8.5.sp,
                                  fontWeight: FontWeight.w600,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (title.trim().isNotEmpty ||
                (priceLabel?.trim().isNotEmpty ?? false))
              Positioned(
                bottom: 6.h,
                left: 6.w,
                right: 6.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (priceLabel?.trim().isNotEmpty ?? false) ...[
                      Text(
                        priceLabel!.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.roadikYellow,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          shadows: const [
                            Shadow(
                              color: Colors.black87,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      if (title.trim().isNotEmpty) SizedBox(height: 2.h),
                    ],
                    if (title.trim().isNotEmpty)
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.bold,
                          height: 1.15,
                          shadows: const [
                            Shadow(
                              color: Colors.black87,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
