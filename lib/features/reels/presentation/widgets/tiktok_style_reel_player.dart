import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:roadik/features/reels/domain/reel_social_demo.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_report_sheet.dart';
import 'package:video_player/video_player.dart';
import '../../services/reel_cache_service.dart';

class TikTokStyleReelPlayer extends StatefulWidget {
  final List<ReelVideoItem> reels;
  final int initialIndex;

  const TikTokStyleReelPlayer({
    super.key,
    required this.reels,
    this.initialIndex = 0,
  });

  static Future<void> open(
    BuildContext context, {
    required List<ReelVideoItem> reels,
    int initialIndex = 0,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TikTokStyleReelPlayer(reels: reels, initialIndex: initialIndex),
      ),
    );
  }

  @override
  State<TikTokStyleReelPlayer> createState() => _TikTokStyleReelPlayerState();
}

class _TikTokStyleReelPlayerState extends State<TikTokStyleReelPlayer>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late PageController _pageController;
  final ReelCacheService _cacheService = ReelCacheService();
  int _currentIndex = 0;
  bool _commentsOpen = false;
  AppLifecycleState _lifecycleState = AppLifecycleState.resumed;

  // Track liked reels & following status
  final Set<String> _likedReels = {};
  final ReelFollowDemoState _followedAuthors = ReelFollowDemoState();
  final Set<String> _bookmarkedReels = {};

  // Double-tap heart animation controller
  late AnimationController _heartAnimCtrl;
  late Animation<double> _heartScaleAnim;
  bool _showCenterHeart = false;
  Offset _heartPosition = Offset.zero;

  // Rotating audio disc animation
  late AnimationController _discAnimCtrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentIndex = widget.initialIndex.clamp(0, widget.reels.length - 1);
    _pageController = PageController(initialPage: _currentIndex);

    _heartAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _heartScaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.3,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.3,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 20,
      ),
    ]).animate(_heartAnimCtrl);

    _discAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.reels.any((reel) => reel.hasAudio)) {
      _discAnimCtrl.repeat();
    }

    // Initialize TikTok-style pre-cacher sliding window
    _cacheService.updateActiveIndex(
      currentIndex: _currentIndex,
      reels: widget.reels,
      onControllerReady: () {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _heartAnimCtrl.dispose();
    _discAnimCtrl.dispose();
    _cacheService.disposeAll();
    super.dispose();
  }

  Widget _buildThumbnail(String source) {
    final uri = Uri.tryParse(source);
    final isRemote =
        uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
    final errorPlaceholder = Container(
      color: Colors.black26,
      alignment: Alignment.center,
      child: const Icon(
        Icons.play_circle_outline_rounded,
        color: Colors.white70,
      ),
    );

    return isRemote
        ? Image.network(
            source,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => errorPlaceholder,
          )
        : Image.asset(
            source,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => errorPlaceholder,
          );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycleState = state;
    _cacheService.setPlaybackEnabled(
      state == AppLifecycleState.resumed && !_commentsOpen,
    );
  }

  Future<void> _togglePlayback(VideoPlayerController? controller) async {
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (mounted) setState(() {});
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
    HapticFeedback.selectionClick();

    // Trigger sliding window: keeps previous, current, and pre-caches next video!
    _cacheService.updateActiveIndex(
      currentIndex: index,
      reels: widget.reels,
      onControllerReady: () {
        if (mounted) setState(() {});
      },
    );
  }

  void _onDoubleTap(TapDownDetails details, ReelVideoItem reel) {
    HapticFeedback.mediumImpact();
    setState(() {
      _likedReels.add(reel.id);
      _heartPosition = details.localPosition;
      _showCenterHeart = true;
    });

    _heartAnimCtrl.forward(from: 0.0).then((_) {
      if (mounted) {
        setState(() => _showCenterHeart = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Vertical Reels PageView (TikTok Swipe)
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: widget.reels.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              final reel = widget.reels[index];
              final controller = _cacheService.getController(index);
              final isCurrent = index == _currentIndex;

              return Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onDoubleTapDown: (details) => _onDoubleTap(details, reel),
                    onTap: () => _togglePlayback(controller),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // 1. Poster Thumbnail Layer (Zero Black Void)
                        _buildThumbnail(reel.thumbnailUrl),

                        // 2. Active Video Player Layer (Cross-faded smoothly, only when error-free)
                        if (controller != null &&
                            controller.value.isInitialized &&
                            !controller.value.hasError)
                          SizedBox.expand(
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: controller.value.size.width,
                                height: controller.value.size.height,
                                child: VideoPlayer(controller),
                              ),
                            ),
                          ),

                        // 3. Dark Vignette Overlays for Maximum Text Legibility
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.4),
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.85),
                                ],
                                stops: const [0.0, 0.15, 0.65, 1.0],
                              ),
                            ),
                          ),
                        ),

                        // 4. Center Play/Pause indicator if paused
                        if (controller != null &&
                            controller.value.isInitialized &&
                            !controller.value.isPlaying)
                          Center(
                            child: Container(
                              padding: EdgeInsets.all(16.r),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 48.r,
                              ),
                            ),
                          ),

                        if (isCurrent && _cacheService.hasError(index))
                          Center(
                            child: FilledButton.icon(
                              onPressed: () => _cacheService.retryIndex(
                                index: index,
                                reels: widget.reels,
                                onControllerReady: () {
                                  if (mounted) setState(() {});
                                },
                              ),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text(
                                'تعذر تشغيل الريل · حاول مجددًا',
                              ),
                            ),
                          ),

                        // 5. TikTok Center Double-Tap Pop Heart Animation
                        if (_showCenterHeart && isCurrent)
                          Positioned(
                            left: _heartPosition.dx - 50.r,
                            top: _heartPosition.dy - 50.r,
                            child: ScaleTransition(
                              scale: _heartScaleAnim,
                              child: Icon(
                                Icons.favorite_rounded,
                                color: AppColors.roadikRed,
                                size: 100.r,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // 6. Action Rail on the LEFT (TikTok Style for RTL)
                  Positioned(
                    bottom: MediaQuery.paddingOf(context).bottom + 80.h,
                    left: 12.w,
                    child: _buildActionRail(reel),
                  ),

                  // 7. Bottom Creator & Car Details Overlay on the RIGHT
                  Positioned(
                    bottom: MediaQuery.paddingOf(context).bottom + 24.h,
                    right: 16.w,
                    left: 76.w,
                    child: _buildBottomDetails(reel),
                  ),

                  // 8. Progress Scrubbing Bar (Slim scrubber at bottom)
                  if (controller != null && controller.value.isInitialized)
                    Positioned(
                      bottom: MediaQuery.paddingOf(context).bottom,
                      left: 0,
                      right: 0,
                      child: VideoProgressIndicator(
                        controller,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: AppColors.roadikRed,
                          bufferedColor: Colors.white30,
                          backgroundColor: Colors.white12,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // Top Header (Immersive Reel Category without back button)
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(width: 44.r),
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: Colors.white24, width: 0.8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.video_library_rounded,
                              color: AppColors.roadikYellow,
                              size: 14.r,
                            ),
                            SizedBox(width: 6.w),
                            Flexible(
                              child: Text(
                                'ريلز عالم السيارات',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    key: const ValueKey('reel-more-menu'),
                    tooltip: AppStrings.more.tr(context),
                    icon: Icon(
                      Icons.more_horiz_rounded,
                      color: Colors.white,
                      size: 24.r,
                    ),
                    color: const Color(0xFF20232B),
                    onSelected: (action) {
                      if (action == 'report') {
                        _showReportSheet();
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'report',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.flag_outlined,
                              color: AppColors.roadikRed,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              AppStrings.reportReel.tr(context),
                              style: const TextStyle(color: Colors.white),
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
        ],
      ),
    );
  }

  // Vertical Action Rail (TikTok / Instagram Reel Sidebar)
  Widget _buildActionRail(ReelVideoItem reel) {
    final isLiked = _likedReels.contains(reel.id);
    final isFollowed = _followedAuthors.isFollowing(reel.authorName);
    final isBookmarked = _bookmarkedReels.contains(reel.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Author Avatar with Follow Badge
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: 48.r,
              height: 48.r,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.8),
              ),
              child: _buildThumbnail(reel.thumbnailUrl),
            ),
            Positioned(
              bottom: -10.h,
              child: SizedBox(
                width: 28.r,
                height: 28.r,
                child: IconButton(
                  key: ValueKey('follow-author-${reel.authorName}'),
                  tooltip:
                      (isFollowed ? AppStrings.unfollowReel : AppStrings.follow)
                          .tr(context),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    setState(() => _followedAuthors.toggle(reel.authorName));
                  },
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(minWidth: 28.r, minHeight: 28.r),
                  style: IconButton.styleFrom(
                    backgroundColor: isFollowed
                        ? const Color(0xFF10B981)
                        : AppColors.roadikRed,
                    foregroundColor: Colors.white,
                  ),
                  icon: Icon(
                    isFollowed ? Icons.check_rounded : Icons.add,
                    size: 16.r,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 18.h),

        // 2. Like Button (Heart with Bounce)
        _buildRailButton(
          icon: isLiked
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          color: isLiked ? AppColors.roadikRed : Colors.white,
          label: '${reel.likesCount + (isLiked ? 1 : 0)}',
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              if (isLiked) {
                _likedReels.remove(reel.id);
              } else {
                _likedReels.add(reel.id);
              }
            });
          },
        ),
        SizedBox(height: 16.h),

        // 3. Comments Button
        _buildRailButton(
          icon: Icons.chat_bubble_rounded,
          color: Colors.white,
          label: '${reel.commentsCount}',
          onTap: () => _showCommentsSheet(reel),
        ),
        SizedBox(height: 16.h),

        // 4. Bookmark / Save Button
        _buildRailButton(
          icon: isBookmarked
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          color: isBookmarked ? AppColors.roadikYellow : Colors.white,
          label: 'حفظ',
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              if (isBookmarked) {
                _bookmarkedReels.remove(reel.id);
              } else {
                _bookmarkedReels.add(reel.id);
              }
            });
          },
        ),
        SizedBox(height: 16.h),

        // 5. Share Button
        _buildRailButton(
          key: const ValueKey('reel-share-button'),
          icon: Icons.share_rounded,
          color: Colors.white,
          label: '${reel.sharesCount}',
          onTap: () => _showShareSheet(reel),
        ),
        SizedBox(height: 20.h),

        // 6. TikTok Rotating Audio Vinyl Disc
        if (reel.hasAudio)
          RotationTransition(
            turns: _discAnimCtrl,
            child: Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
                border: Border.all(color: Colors.grey.shade800, width: 6.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 14.r,
                  height: 14.r,
                  decoration: const BoxDecoration(
                    color: AppColors.roadikRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showReportSheet() async {
    final draft = await showModalBottomSheet<ReelReportDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (_) => const ReelReportSheet(),
    );
    if (draft == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.demoReportSubmitted.tr(context))),
    );
  }

  Future<void> _showShareSheet(ReelVideoItem reel) async {
    final shareLink = Uri.https('www.goroadik.com', '/feed', {
      'reel': reel.id,
    }).toString();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 18.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.shareReel.tr(context),
                style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 4.h),
              Text(
                AppStrings.demoDataNotice.tr(context),
                style: TextStyle(fontSize: 11.sp, color: Colors.grey),
              ),
              SizedBox(height: 8.h),
              SelectableText(shareLink, style: TextStyle(fontSize: 12.sp)),
              SizedBox(height: 8.h),
              ListTile(
                key: const ValueKey('copy-reel-link'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.copy_rounded),
                title: Text(AppStrings.copyReelLink.tr(context)),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: shareLink));
                  if (!mounted || !sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.reelLinkCopied.tr(context)),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRailButton({
    Key? key,
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return IconButton(
      key: key,
      onPressed: onTap,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints(minWidth: 46.w, minHeight: 46.h),
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 30.r),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.8),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Bottom Details Overlay (Author, Description, Tags, Audio Track)
  Widget _buildBottomDetails(ReelVideoItem reel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Author Handle with Blue Badge
        Row(
          children: [
            Expanded(
              child: Text(
                '@${reel.authorName.replaceAll(' ', '_')}',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.9),
                      blurRadius: 6,
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 6.w),
            Icon(
              Icons.verified_rounded,
              color: const Color(0xFF1E88E5),
              size: 16.r,
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  reel.authorCategory,
                  style: TextStyle(color: Colors.white, fontSize: 10.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),

        // Caption Title
        Text(
          reel.title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 13.sp,
            height: 1.35,
            shadows: [
              Shadow(color: Colors.black.withValues(alpha: 0.9), blurRadius: 6),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 6.h),

        // Hashtags
        Text(
          '#روديك #${reel.brandName.replaceAll(' ', '_')} #عالم_السيارات #صيانة',
          style: TextStyle(
            color: AppColors.roadikYellow,
            fontSize: 11.5.sp,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(color: Colors.black.withValues(alpha: 0.9), blurRadius: 6),
            ],
          ),
        ),
        SizedBox(height: 8.h),

        // Audio Track Bar (TikTok Music Scroller)
        Row(
          children: [
            Icon(
              reel.hasAudio
                  ? Icons.music_note_rounded
                  : Icons.volume_off_rounded,
              color: Colors.white70,
              size: 14.r,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                reel.audioTitle,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11.sp,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.8),
                      blurRadius: 4,
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            if (reel.phoneUrl != null) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      LeadContactCoordinator.instance.startPhoneContact(
                        context: context,
                        isDemo: reel.isDemoData,
                        targetType: LeadTargetType.reel,
                        targetReference: reel.backendReference,
                        phoneUrl: reel.phoneUrl!,
                        counterpartyName: reel.authorName,
                        contextLabel: reel.title,
                      ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    minimumSize: Size(0, 38.h),
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                  ),
                  icon: Icon(Icons.call_rounded, size: 16.r),
                  label: Text('اتصال', style: TextStyle(fontSize: 11.sp)),
                ),
              ),
              SizedBox(width: 8.w),
            ],
            Expanded(
              child: FilledButton.icon(
                onPressed: () => LeadContactCoordinator.instance.startChat(
                  context: context,
                  isDemo: reel.isDemoData,
                  targetType: LeadTargetType.reel,
                  targetReference: reel.backendReference,
                  counterpartyName: reel.authorName,
                  contextLabel: reel.title,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.roadikRed,
                  minimumSize: Size(0, 38.h),
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                ),
                icon: Icon(Icons.forum_rounded, size: 16.r),
                label: Text('محادثة', style: TextStyle(fontSize: 11.sp)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Interactive Comments Bottom Sheet
  Future<void> _showCommentsSheet(ReelVideoItem reel) async {
    _commentsOpen = true;
    await _cacheService.setPlaybackEnabled(false);
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ReelCommentsBottomSheet(reel: reel),
    );
    _commentsOpen = false;
    if (mounted) {
      await _cacheService.setPlaybackEnabled(
        _lifecycleState == AppLifecycleState.resumed,
      );
    }
  }
}

// ----------------------------------------------------------------------
// COMMENTS BOTTOM SHEET
// ----------------------------------------------------------------------
class _ReelCommentsBottomSheet extends StatefulWidget {
  final ReelVideoItem reel;
  const _ReelCommentsBottomSheet({required this.reel});

  @override
  State<_ReelCommentsBottomSheet> createState() =>
      _ReelCommentsBottomSheetState();
}

class _ReelCommentsBottomSheetState extends State<_ReelCommentsBottomSheet> {
  final TextEditingController _commentCtrl = TextEditingController();
  final List<Map<String, String>> _comments = [
    {
      'author': 'أحمد السعيد',
      'text':
          'ما شاء الله الشغل ممتاز والصوت نقي جداً! وين مكان الورشة بالتحديد؟',
      'time': 'منذ ساعتين',
      'likes': '24',
    },
    {
      'author': 'محمود فوزي',
      'text': 'هل متوفر قطع الغيار لنفس الموديل ولا لازم حجز مسبق؟',
      'time': 'منذ 5 ساعات',
      'likes': '9',
    },
    {
      'author': 'كريم هاني',
      'text':
          'خدمة المساعدة على الطريق مجربها وجات في 12 دقيقة، ممتازين جداً 👏',
      'time': 'منذ يوم',
      'likes': '15',
    },
  ];

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _addComment() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _comments.insert(0, {
        'author': 'أنت (مستخدم روديك)',
        'text': text,
        'time': 'الآن',
        'likes': '0',
      });
      _commentCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        children: [
          // Drag handle
          SizedBox(height: 8.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(height: 12.h),

          // Header
          Text(
            'التعليقات (${_comments.length})',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
          ),
          SizedBox(height: 8.h),
          Divider(
            height: 1,
            color: isDark ? Colors.white12 : Colors.grey.shade200,
          ),

          // Comments List
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.all(16.r),
              itemCount: _comments.length,
              separatorBuilder: (_, __) => SizedBox(height: 16.h),
              itemBuilder: (context, index) {
                final c = _comments[index];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 16.r,
                      backgroundColor: AppColors.roadikYellow.withValues(
                        alpha: 0.2,
                      ),
                      child: Text(
                        c['author']![0],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                c['author']!,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                c['time']!,
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10.sp,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            c['text']!,
                            style: TextStyle(fontSize: 12.sp, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 14.r,
                      color: Colors.grey,
                    ),
                  ],
                );
              },
            ),
          ),

          // Input field
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF262626) : Colors.grey.shade100,
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.white12 : Colors.grey.shade300,
                ),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentCtrl,
                      decoration: InputDecoration(
                        hintText: 'أضف تعليقاً على هذا الريل...',
                        hintStyle: TextStyle(fontSize: 12.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.send_rounded,
                      color: AppColors.roadikRed,
                    ),
                    onPressed: _addComment,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
