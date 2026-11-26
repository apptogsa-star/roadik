import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:roadik/features/reels/domain/reel_social_demo.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_report_sheet.dart';
import 'package:roadik/features/support/data/support_api.dart';
import 'package:roadik/injection_container.dart';
import 'package:video_player/video_player.dart';
import '../../services/reel_cache_service.dart';

class SnappyVerticalPageScrollPhysics extends PageScrollPhysics {
  final int Function()? getActiveIndex;
  final double transitionThreshold;

  const SnappyVerticalPageScrollPhysics({
    super.parent,
    this.getActiveIndex,
    this.transitionThreshold = 0.04,
  });

  @override
  SnappyVerticalPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SnappyVerticalPageScrollPhysics(
      parent: buildParent(ancestor),
      getActiveIndex: getActiveIndex,
      transitionThreshold: transitionThreshold,
    );
  }

  @override
  double get minFlingVelocity => 50.0;

  @override
  double get dragStartDistanceMotionThreshold => 2.0;

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
        mass: 0.45,
        stiffness: 120.0,
        ratio: 1.15,
      );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // If out of bounds and headed away from bounds, defer to parent
    if ((velocity <= 0.0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0.0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }

    final double viewport = position.viewportDimension;
    if (viewport <= 0.0) {
      return super.createBallisticSimulation(position, velocity);
    }

    final Tolerance tolerance = toleranceFor(position);
    final double currentPixels = position.pixels;
    final double page = currentPixels / viewport;

    // Determine the base starting reel index
    final int baseIndex =
        getActiveIndex != null ? getActiveIndex!() : page.round();
    final double basePage = baseIndex.toDouble();
    final double dragDelta = page - basePage; // Positive = dragged towards next reel

    double targetPage = basePage;

    // 1. Fling check (fast flick gesture)
    if (velocity < -minFlingVelocity) {
      targetPage = basePage - 1.0;
    } else if (velocity > minFlingVelocity) {
      targetPage = basePage + 1.0;
    } else {
      // 2. Slow drag threshold check: 6% of screen height for ultra-responsive snap
      if (dragDelta >= transitionThreshold) {
        targetPage = basePage + 1.0;
      } else if (dragDelta <= -transitionThreshold) {
        targetPage = basePage - 1.0;
      } else {
        // Less than 6% drag without fling: snap back to current reel
        targetPage = basePage;
      }
    }

    // STRICT SINGLE-REEL RULE:
    // Can NEVER jump across multiple videos (strictly at most ±1 reel from basePage)
    final double minAllowedPage =
        (position.minScrollExtent / viewport).floorToDouble();
    final double maxAllowedPage =
        (position.maxScrollExtent / viewport).ceilToDouble();

    final double lowerBound =
        (basePage - 1.0).clamp(minAllowedPage, maxAllowedPage);
    final double upperBound =
        (basePage + 1.0).clamp(minAllowedPage, maxAllowedPage);

    targetPage = targetPage.clamp(lowerBound, upperBound);

    final double targetPixels = targetPage * viewport;

    if (targetPixels != currentPixels) {
      return ScrollSpringSimulation(
        spring,
        currentPixels,
        targetPixels,
        velocity,
        tolerance: tolerance,
      );
    }
    return null;
  }
}

class TikTokStyleReelPlayer extends StatefulWidget {
  final List<ReelVideoItem> reels;
  final int initialIndex;
  final ValueChanged<int>? onPageChanged;
  final Future<ReelSocialResult?> Function(ReelVideoItem, ReelSocialAction)?
  onSocialAction;

  const TikTokStyleReelPlayer({
    super.key,
    required this.reels,
    this.initialIndex = 0,
    this.onPageChanged,
    this.onSocialAction,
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
  bool _isCaptionExpanded = false;
  AppLifecycleState _lifecycleState = AppLifecycleState.resumed;

  // Track liked reels & following status
  final Set<String> _likedReels = {};
  final ReelFollowDemoState _followedAuthors = ReelFollowDemoState();
  final Set<String> _bookmarkedReels = {};
  final Set<String> _followingBusinesses = {};
  final Set<String> _pendingSocialActions = {};
  final Map<String, int> _liveLikeCounts = {};
  final Map<String, int> _commentCountDeltas = {};

  // Double-tap heart animation controller
  late AnimationController _heartAnimCtrl;
  late Animation<double> _heartScaleAnim;
  bool _showCenterHeart = false;
  Offset _heartPosition = Offset.zero;

  // Rotating audio disc animation
  late AnimationController _discAnimCtrl;

  final Set<String> _viewedReelSlugs = {};

  void _recordView(int index) {
    if (index < 0 || index >= widget.reels.length) return;
    final reel = widget.reels[index];
    final slug = reel.backendReference ?? reel.id;
    if (slug.isEmpty || _viewedReelSlugs.contains(slug)) return;
    _viewedReelSlugs.add(slug);

    if (sl.isRegistered<FeedApi>()) {
      sl<FeedApi>().recordView(slug);
    }
  }

  @override
  void initState() {
    super.initState();
    _seedLiveSocialState(widget.reels);
    WidgetsBinding.instance.addObserver(this);
    _currentIndex = widget.initialIndex.clamp(0, widget.reels.length - 1);
    _pageController = PageController(initialPage: _currentIndex);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _recordView(_currentIndex);
    });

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
  void didUpdateWidget(covariant TikTokStyleReelPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reels.length < widget.reels.length) {
      _seedLiveSocialState(widget.reels.skip(oldWidget.reels.length));
    }
  }

  void _seedLiveSocialState(Iterable<ReelVideoItem> reels) {
    for (final reel in reels) {
      if (reel.initiallyLiked) _likedReels.add(reel.id);
      if (reel.initiallySaved) _bookmarkedReels.add(reel.id);
      if (reel.initiallyFollowing && reel.businessSlug != null) {
        _followingBusinesses.add(reel.businessSlug!);
      }
    }
  }

  Future<void> _applySocialAction(
    ReelVideoItem reel,
    ReelSocialAction action,
  ) async {
    if (!reel.isLiveFeedItem) {
      setState(() {
        switch (action) {
          case ReelSocialAction.like:
            if (!_likedReels.remove(reel.id)) _likedReels.add(reel.id);
          case ReelSocialAction.save:
            if (!_bookmarkedReels.remove(reel.id)) {
              _bookmarkedReels.add(reel.id);
            }
          case ReelSocialAction.follow:
            _followedAuthors.toggle(reel.authorName);
        }
      });
      return;
    }
    final handler = widget.onSocialAction;
    final key = '${reel.id}:${action.name}';
    if (handler == null || !_pendingSocialActions.add(key)) return;
    try {
      final result = await handler(reel, action);
      if (!mounted || result == null) return;
      setState(() {
        switch (action) {
          case ReelSocialAction.like:
            if (result.active) {
              _likedReels.add(reel.id);
            } else {
              _likedReels.remove(reel.id);
            }
            if (result.count != null) _liveLikeCounts[reel.id] = result.count!;
          case ReelSocialAction.save:
            if (result.active) {
              _bookmarkedReels.add(reel.id);
            } else {
              _bookmarkedReels.remove(reel.id);
            }
          case ReelSocialAction.follow:
            final business = reel.businessSlug;
            if (business == null) break;
            if (result.active) {
              _followingBusinesses.add(business);
            } else {
              _followingBusinesses.remove(business);
            }
        }
      });
    } catch (error) {
      if (!mounted) return;
      AppToast.showError(context, error.toString());
    } finally {
      _pendingSocialActions.remove(key);
    }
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
    setState(() {
      _currentIndex = index;
      _isCaptionExpanded = false;
    });
    widget.onPageChanged?.call(index);
    _recordView(index);
    // Silent scroll without intrusive tick vibration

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
    if (reel.isLiveFeedItem) {
      if (!_likedReels.contains(reel.id)) {
        _applySocialAction(reel, ReelSocialAction.like);
      }
    } else {
      _likedReels.add(reel.id);
    }
    setState(() {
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
          // Vertical Reels PageView (Ultra-Smooth Snappy TikTok Swipe)
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            physics: SnappyVerticalPageScrollPhysics(
              parent: const BouncingScrollPhysics(),
              getActiveIndex: () => _currentIndex,
              transitionThreshold: 0.04,
            ),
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
                        if (reel.videoUrl.isEmpty && reel.photoUrls.length > 1)
                          PageView.builder(
                            key: ValueKey('reel-photos-${reel.id}'),
                            scrollDirection: Axis.horizontal,
                            itemCount: reel.photoUrls.length,
                            itemBuilder: (context, photoIndex) =>
                                _buildThumbnail(reel.photoUrls[photoIndex]),
                          )
                        else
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
                              label: Text(
                                AppStrings.failedToPlayReelTryAgain.tr(context),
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

                  // 6. Action Rail (End-aligned: Right in LTR, Left in RTL)
                  PositionedDirectional(
                    bottom: MediaQuery.paddingOf(context).bottom + 66.h,
                    end: 12.w,
                    child: _buildActionRail(reel),
                  ),

                  // 7. Bottom Creator & Car Details Overlay (Start-aligned: Left in LTR, Right in RTL)
                  PositionedDirectional(
                    bottom: MediaQuery.paddingOf(context).bottom + 60.h,
                    start: 16.w,
                    end: 80.w,
                    child: _buildBottomDetails(reel),
                  ),

                  // 8. Full-width Prominent Bottom CTA (Directly above Bottom Nav Bar)
                  PositionedDirectional(
                    bottom: MediaQuery.paddingOf(context).bottom + 8.h,
                    start: 16.w,
                    end: 16.w,
                    child: _buildBottomCtaButton(reel),
                  ),

                  // 9. Progress Scrubbing Bar (Slim scrubber at bottom)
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
        ],
      ),
    );
  }

  // Vertical Action Rail (Matching goroadik.com/feed exact Web Icons & Metrics)
  Widget _buildActionRail(ReelVideoItem reel) {
    final isLiked = _likedReels.contains(reel.id);
    final isBookmarked = _bookmarkedReels.contains(reel.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Like / Favorite Button (goroadik.com Star Icon with exact count metrics)
        () {
          final likeCount = reel.isLiveFeedItem
              ? (_liveLikeCounts[reel.id] ?? reel.likesCount)
              : (reel.likesCount + (isLiked ? 1 : 0));
          return _buildRailButton(
            key: ValueKey('reel-like-button-${reel.id}'),
            svgAsset: isLiked
                ? AppAssets.reelLikeFilled
                : AppAssets.reelLikeOutline,
            iconSize: 24.r,
            color: isLiked ? const Color(0xFFFACC15) : const Color(0xFFFFFFFF),
            label: likeCount > 0 ? '$likeCount' : null,
            labelColor: isLiked ? const Color(0xFFFACC15) : const Color(0xE0FFFFFF),
            onTap: () {
              HapticFeedback.lightImpact();
              _applySocialAction(reel, ReelSocialAction.like);
            },
          );
        }(),
        SizedBox(height: 12.h),

        // 2. Comments Button
        _buildRailButton(
          key: ValueKey('reel-comments-button-${reel.id}'),
          svgAsset: AppAssets.reelComment,
          iconSize: 24.r,
          color: Colors.white,
          label: '${reel.commentsCount + (_commentCountDeltas[reel.id] ?? 0)}',
          onTap: () => _showCommentsSheet(reel),
        ),
        SizedBox(height: 12.h),

        // 3. Share Button (goroadik.com Heroicons Share)
        _buildRailButton(
          key: const ValueKey('reel-share-button'),
          svgAsset: AppAssets.reelShare,
          iconSize: 24.r,
          color: Colors.white,
          label: reel.sharesCount > 0 ? '${reel.sharesCount}' : null,
          onTap: () => _showShareSheet(reel),
        ),
        SizedBox(height: 12.h),

        // 4. Bookmark / Save Button (goroadik.com Heroicons Bookmark - Silent tap)
        _buildRailButton(
          key: ValueKey('reel-bookmark-button-${reel.id}'),
          svgAsset: isBookmarked
              ? AppAssets.reelSaveFilled
              : AppAssets.reelSaveOutline,
          iconSize: 24.r,
          color: isBookmarked ? const Color(0xFFFBBF24) : Colors.white,
          onTap: () {
            _applySocialAction(reel, ReelSocialAction.save);
          },
        ),
        SizedBox(height: 12.h),

        // 5. Report Flag Button (Opens report modal sheet directly on tap - Silent tap)
        _buildRailButton(
          key: const ValueKey('reel-more-menu'),
          svgAsset: AppAssets.reelReport,
          iconSize: 24.r,
          color: Colors.white,
          onTap: () {
            _showReportSheet();
          },
        ),
      ],
    );
  }

  Future<void> _showReportSheet() async {
    final currentReel = widget.reels[_currentIndex];
    if (currentReel.isOwnReel) return;

    final draft = await showModalBottomSheet<ReelReportDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ReelReportSheet(target: ContentReportTarget.reel),
    );
    if (draft == null || !mounted) return;
    final slug = currentReel.backendReference ?? currentReel.id;
    try {
      if (sl.isRegistered<FeedApi>()) {
        final result = await sl<FeedApi>().submitReport(
          target: ContentReportTarget.reel,
          reelSlug: slug,
          reason: draft.effectiveReason,
          note: draft.details,
        );
        if (!mounted) return;
        if (result.success) {
          AppToast.showSuccess(
            context,
            result.message ??
                (currentReel.isDemoData
                    ? AppStrings.demoReportSubmitted.tr(context)
                    : AppStrings.reportSubmitted.tr(context)),
          );
        } else {
          AppToast.showError(
            context,
            result.message ?? AppStrings.error.tr(context),
          );
        }
        return;
      } else if (sl.isRegistered<SupportApi>() && AppPreferences().isLoggedIn) {
        await sl<SupportApi>().createTicket(
          category: 'report',
          subject: 'Report Reel: $slug',
          body: '${draft.effectiveReason}: ${draft.details}',
        );
      }
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          currentReel.isDemoData
              ? AppStrings.demoReportSubmitted.tr(context)
              : AppStrings.reportSubmitted.tr(context),
        ),
      ),
    );
  }

  Future<void> _showShareSheet(ReelVideoItem reel) async {
    final shareLink = reel.shareUrl?.trim().isNotEmpty == true
        ? reel.shareUrl!
        : Uri.https('www.goroadik.com', '/feed', {
            'reel': reel.backendReference ?? reel.id,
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
              if (reel.isDemoData) Text(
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
                  AppToast.showSuccess(
                    context,
                    AppStrings.reelLinkCopied.tr(context),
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
    String? svgAsset,
    IconData? icon,
    double? iconSize,
    required Color color,
    String? label,
    Color? labelColor,
    required VoidCallback onTap,
  }) {
    final size = iconSize ?? 24.r;
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 36.w,
        padding: EdgeInsets.symmetric(vertical: 2.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (svgAsset != null)
              SvgPicture.asset(
                svgAsset,
                width: size,
                height: size,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              )
            else if (icon != null)
              Icon(
                icon,
                color: color,
                size: size,
                shadows: const [
                  Shadow(
                    color: Color(0x8C000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            if (label != null && label.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Text(
                label,
                style: TextStyle(
                  color: labelColor ?? const Color(0xE0FFFFFF),
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                  shadows: const [
                    Shadow(
                      color: Color(0x8C000000),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Bottom Details Overlay (Author in frosted container, compact title/price, single sleek CTA)
  Widget _buildBottomDetails(ReelVideoItem reel) {
    final isFollowed = reel.isLiveFeedItem
        ? _followingBusinesses.contains(reel.businessSlug)
        : _followedAuthors.isFollowing(reel.authorName);
    final caption = reel.title.trim();
    final avatarUrl = reel.sellerAvatarUrl ?? reel.thumbnailUrl;
    final subtitle = [
      if (reel.authorCategory.isNotEmpty) reel.authorCategory,
      if (reel.authorCity?.isNotEmpty == true) reel.authorCity!,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Author Avatar + Author Name + Follow Button + Subtitle
        GestureDetector(
          onTap: reel.isDemoData ||
                  reel.businessSlug?.isNotEmpty == true ||
                  reel.sellerPublicId?.isNotEmpty == true
              ? () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.sellerProfile,
                    arguments: {
                      'public_id': reel.isDemoData
                          ? (reel.backendReference ?? reel.id)
                          : reel.sellerPublicId,
                      if (reel.businessSlug?.isNotEmpty == true)
                        'business_slug': reel.businessSlug,
                      'name': reel.authorName,
                      'category': reel.authorCategory,
                      'phone_url': reel.phoneUrl,
                      'is_demo': reel.isDemoData,
                    },
                  );
                }
              : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: avatarUrl.isNotEmpty
                      ? (avatarUrl.startsWith('http')
                          ? Image.network(
                              avatarUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.storefront_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            )
                          : Image.asset(
                              avatarUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.storefront_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ))
                      : const Icon(
                          Icons.storefront_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                ),
              ),
              SizedBox(width: 8.w),

              // Name + Subtitle (Category/City) Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            reel.authorName,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                              height: 1.2,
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
                        if (reel.shouldShowVerified) ...[
                          SizedBox(width: 4.w),
                          RoadikVerifiedBadge(size: 12.r),
                        ],
                        if (reel.shouldShowFollow) ...[
                          SizedBox(width: 8.w),
                          GestureDetector(
                            key: ValueKey('follow-author-${reel.authorName}'),
                            onTap: () {
                              HapticFeedback.lightImpact();
                              if (!AppPreferences().isLoggedIn && !reel.isDemoData) {
                                Navigator.pushNamed(context, AppRoutes.login);
                                return;
                              }
                              _applySocialAction(reel, ReelSocialAction.follow);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 7.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: isFollowed
                                    ? Colors.black.withValues(alpha: 0.45)
                                    : AppColors.roadikYellow,
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(
                                  color: isFollowed
                                      ? const Color(0xFF10B981)
                                      : AppColors.roadikYellow,
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isFollowed
                                        ? Icons.check_rounded
                                        : Icons.add,
                                    size: 10.r,
                                    color: isFollowed
                                        ? const Color(0xFF10B981)
                                        : Colors.black,
                                  ),
                                  SizedBox(width: 3.w),
                                  Text(
                                    (isFollowed
                                            ? AppStrings.following
                                            : AppStrings.follow)
                                        .tr(context),
                                    style: TextStyle(
                                      color: isFollowed
                                          ? const Color(0xFF10B981)
                                          : Colors.black,
                                      fontSize: 9.5.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (subtitle.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w500,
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
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        // 2. Expandable Caption with "...المزيد" / "أقل"
        if (caption.isNotEmpty) ...[
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: () {
              setState(() {
                _isCaptionExpanded = !_isCaptionExpanded;
              });
            },
            child: Builder(
              builder: (context) {
                final isArabic =
                    Localizations.localeOf(context).languageCode == 'ar';
                final lines = caption.split('\n');
                final isLong = lines.length > 2 || caption.length > 110;
                if (!isLong) {
                  return Text(
                    caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.9),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  );
                }

                String previewText;
                if (_isCaptionExpanded) {
                  previewText = caption;
                } else if (lines.length > 2) {
                  final firstTwo = '${lines[0]}\n${lines[1]}';
                  previewText = firstTwo.length > 105
                      ? '${firstTwo.substring(0, 100).trim()}...'
                      : '${firstTwo.trim()}...';
                } else {
                  previewText = '${caption.substring(0, 105).trim()}...';
                }

                return RichText(
                  text: TextSpan(
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.9),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    children: [
                      TextSpan(text: previewText),
                      const TextSpan(text: ' '),
                      TextSpan(
                        text: _isCaptionExpanded
                            ? (isArabic ? 'أقل' : 'less')
                            : (isArabic ? 'المزيد' : 'more'),
                        style: TextStyle(
                          color: AppColors.roadikYellow,
                          fontWeight: FontWeight.bold,
                          fontSize: 11.5.sp,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  // Full-width Prominent Bottom CTA Bar (Matching goroadik.com/feed exact Web .reel-feed-cta & .reel-feed-cta--guest)
  Widget _buildBottomCtaButton(ReelVideoItem reel) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    if (reel.isOwnReel) {
      return const SizedBox.shrink();
    }

    if (reel.shouldOpenBusiness) {
      return SizedBox(
        width: double.infinity,
        height: 44.h,
        child: ElevatedButton(
          key: ValueKey('reel-business-cta-${reel.id}'),
          onPressed: () => Navigator.pushNamed(
            context,
            AppRoutes.sellerProfile,
            arguments: {
              'business_slug': reel.businessSlug,
              'is_demo': false,
            },
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.roadikYellow,
            foregroundColor: const Color(0xFF18181B),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9999.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
          ),
          child: Text(
            AppStrings.viewBusiness.tr(context),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF18181B),
            ),
          ),
        ),
      );
    }

    // For Guest Users, display the frosted glass full-width pill matching goroadik.com/feed (.reel-feed-cta--guest)
    if (!AppPreferences().isLoggedIn) {
      if (reel.isDemoData && reel.shouldShowContact) {
        // Fall through to show primary CTA in demo test mode
      } else {
        return SizedBox(
          width: double.infinity,
          height: 44.h,
          child: ElevatedButton(
            key: ValueKey('reel-guest-cta-${reel.id}'),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0x1AFFFFFF),
              foregroundColor: Colors.white,
              elevation: 0,
              side: const BorderSide(color: Color(0x80FFFFFF), width: 1.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
            ),
            child: Text(
              isArabic
                  ? 'سجل دخولك للتواصل مع المعلن'
                  : 'Log in to contact advertiser',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        );
      }
    }

    if (reel.shouldShowContact) {
      final hasPhone = reel.phoneUrl != null && reel.phoneUrl!.isNotEmpty;
      final ctaLabel = reel.title.contains('سيار') ||
              reel.authorCategory == 'vehicles' ||
              reel.authorCategory.contains('سيار')
          ? (isArabic ? 'عرض المركبة' : 'View Vehicle')
          : (isArabic ? 'تواصل معنا' : 'Contact Us');

      return SizedBox(
        width: double.infinity,
        height: 44.h,
        child: ElevatedButton(
          key: ValueKey('reel-primary-cta-${reel.id}'),
          onPressed: () {
            if (hasPhone) {
              LeadContactCoordinator.instance.startPhoneContact(
                context: context,
                isDemo: reel.isDemoData,
                targetType: LeadTargetType.reel,
                targetReference: reel.backendReference,
                phoneUrl: reel.phoneUrl!,
                counterpartyName: reel.authorName,
                contextLabel: reel.title,
              );
            } else {
              LeadContactCoordinator.instance.startChat(
                context: context,
                isDemo: reel.isDemoData,
                targetType: LeadTargetType.reel,
                targetReference: reel.backendReference,
                counterpartyName: reel.authorName,
                contextLabel: reel.title,
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.roadikYellow,
            foregroundColor: const Color(0xFF18181B),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9999.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
          ),
          child: Text(
            ctaLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF18181B),
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _showCommentsSheet(ReelVideoItem reel) async {
    _commentsOpen = true;
    await _cacheService.setPlaybackEnabled(false);
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ReelCommentsBottomSheet(
        reel: reel,
        onCommentAdded: () {
          if (mounted) {
            setState(() {
              _commentCountDeltas[reel.id] =
                  (_commentCountDeltas[reel.id] ?? 0) + 1;
            });
          }
        },
      ),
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
// COMMENTS BOTTOM SHEET (Web Parity with goroadik.com/feed)
// ----------------------------------------------------------------------
class _ReelCommentsBottomSheet extends StatefulWidget {
  final ReelVideoItem reel;
  final VoidCallback? onCommentAdded;
  const _ReelCommentsBottomSheet({required this.reel, this.onCommentAdded});

  @override
  State<_ReelCommentsBottomSheet> createState() =>
      _ReelCommentsBottomSheetState();
}

class _ReelCommentsBottomSheetState extends State<_ReelCommentsBottomSheet> {
  final TextEditingController _commentCtrl = TextEditingController();
  final List<ReelCommentItem> _comments = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchComments();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchComments() async {
    final slug = widget.reel.backendReference ?? widget.reel.id;
    if (sl.isRegistered<FeedApi>()) {
      final fetched = await sl<FeedApi>().getComments(slug);
      if (mounted) {
        setState(() {
          _comments.clear();
          _comments.addAll(fetched);
          _isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final currentUserName = AppPreferences().name?.trim().isNotEmpty == true
        ? AppPreferences().name!
        : (isArabic ? 'أنا' : 'Me');

    // 1. Create optimistic local comment immediately
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final optimisticComment = ReelCommentItem(
      id: tempId,
      body: text,
      userName: currentUserName,
      createdAt: DateTime.now(),
    );

    setState(() {
      _isSubmitting = true;
      _comments.insert(0, optimisticComment);
      _commentCtrl.clear();
    });

    // Update the count on the button immediately
    widget.onCommentAdded?.call();

    final slug = widget.reel.backendReference ?? widget.reel.id;
    try {
      if (sl.isRegistered<FeedApi>()) {
        await sl<FeedApi>().postComment(
          reelSlug: slug,
          body: text,
        );
        // Refresh with real server comments so everything is accurate and synced
        if (mounted) {
          await _fetchComments();
        }
      }
    } catch (_) {
      // Definite failure: rollback the optimistic comment
      if (mounted) {
        setState(() => _comments.removeWhere((c) => c.id == tempId));
        AppToast.showError(
          context,
          isArabic
              ? 'تعذر إرسال التعليق. يرجى المحاولة مرة أخرى.'
              : 'Could not post comment. Please try again.',
        );
      }
    }

    if (mounted) setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: c.surface,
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
              color: c.borderLight,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(height: 8.h),

          // Header with Close Button (Matching Web ui-bottom-sheet__header)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _comments.isEmpty
                      ? AppStrings.comments.tr(context)
                      : '${AppStrings.comments.tr(context)} (${_comments.length})',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                    color: c.textPrimary,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, size: 20.r, color: c.textMuted),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Divider(
            height: 1,
            color: c.border,
          ),

          // Comments List or Empty State
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.roadikYellow,
                    ),
                  )
                : _comments.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.w),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 40.sp,
                                color: c.textMuted,
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                isArabic
                                    ? 'لا توجد التعليقات حتى الآن.'
                                    : 'No comments yet.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 13.sp,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.all(16.r),
                        itemCount: _comments.length,
                        separatorBuilder: (_, __) => SizedBox(height: 14.h),
                        itemBuilder: (context, index) {
                          final comment = _comments[index];
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 15.r,
                                backgroundColor:
                                    AppColors.roadikYellow.withValues(alpha: 0.2),
                                child: Text(
                                  comment.userName.isNotEmpty
                                      ? comment.userName[0].toUpperCase()
                                      : 'U',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.sp,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      comment.userName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.5.sp,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      comment.body,
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        height: 1.35,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
          ),

          // Bottom Action: Comment input or Login Prompt for guests
          if (!AppPreferences().isLoggedIn)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: c.inputBg,
                border: Border(
                  top: BorderSide(color: c.border),
                ),
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 42.h,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.login);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.roadikYellow,
                      foregroundColor: const Color(0xFF18181B),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    icon: const Icon(
                      Icons.login_rounded,
                      size: 16,
                      color: Color(0xFF18181B),
                    ),
                    label: Text(
                      isArabic
                          ? 'سجّل الدخول لإضافة تعليق'
                          : 'Sign in to add a comment',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF18181B),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: c.inputBg,
                border: Border(
                  top: BorderSide(
                    color: c.border,
                  ),
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentCtrl,
                        style: TextStyle(color: c.textPrimary, fontSize: 13.sp),
                        decoration: InputDecoration(
                          hintText: isArabic ? 'أضِف تعليقًا...' : 'Add a comment...',
                          hintStyle: TextStyle(
                            fontSize: 12.sp,
                            color: c.textMuted,
                          ),
                          border: InputBorder.none,
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 12.w),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    FilledButton(
                      onPressed: _isSubmitting ? null : _addComment,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.roadikYellow,
                        foregroundColor: const Color(0xFF18181B),
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        isArabic ? 'نشر' : 'Post',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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
