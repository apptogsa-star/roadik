import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/network/api_response_parser.dart';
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
import 'package:roadik/features/reels/presentation/widgets/snappy_vertical_page_scroll_physics.dart';
import 'package:roadik/injection_container.dart';
import 'package:video_player/video_player.dart';
import 'reel_comments_bottom_sheet.dart';
import '../../services/reel_cache_service.dart';
import '../../services/reel_thumbnail_service.dart';

export 'snappy_vertical_page_scroll_physics.dart';


class TikTokStyleReelPlayer extends StatefulWidget {
  static const bool showBottomCta = false;

  final List<ReelVideoItem> reels;
  final int initialIndex;
  final bool isActive;
  final ReelCacheService? cacheService;
  final ValueChanged<int>? onPageChanged;
  final Future<ReelSocialResult?> Function(ReelVideoItem, ReelSocialAction)?
  onSocialAction;

  const TikTokStyleReelPlayer({
    super.key,
    required this.reels,
    this.initialIndex = 0,
    this.isActive = true,
    this.cacheService,
    this.onPageChanged,
    this.onSocialAction,
  });

  static Future<void> open(
    BuildContext context, {
    required List<ReelVideoItem> reels,
    int initialIndex = 0,
  }) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          TikTokStyleReelPlayer(reels: reels, initialIndex: initialIndex),
    ),
  );

  @override
  State<TikTokStyleReelPlayer> createState() => _TikTokStyleReelPlayerState();
}

class _TikTokStyleReelPlayerState extends State<TikTokStyleReelPlayer>
    with TickerProviderStateMixin, WidgetsBindingObserver, RouteAware {
  late PageController _pageController;
  late final ReelCacheService _cacheService =
      widget.cacheService ?? ReelCacheService();
  int _currentIndex = 0;
  int? _dragStartPage;
  bool _commentsOpen = false;
  bool _routeVisible = true;
  bool _navigatingAway = false;
  bool _userPaused = false;
  bool _isCaptionExpanded = false;
  ModalRoute<void>? _subscribedRoute;
  AppLifecycleState _lifecycleState = AppLifecycleState.resumed;

  // Track liked reels & following status
  final Set<String> _likedReels = {};
  final ReelFollowDemoState _followedAuthors = ReelFollowDemoState();
  final Set<String> _bookmarkedReels = {};
  final Set<String> _followingBusinesses = {};
  final Set<String> _pendingSocialActions = {};
  final Map<String, int> _liveLikeCounts = {};
  final Map<String, int> _commentCountDeltas = {};

  // Double-tap star animation controller
  late AnimationController _starAnimCtrl;
  late Animation<double> _starScaleAnim;
  bool _showCenterStar = false;
  Offset _starPosition = Offset.zero;

  // Rotating audio disc animation
  late AnimationController _discAnimCtrl;

  // TikTok-style Breathing Offline / Buffering Progress Bar Animation
  late AnimationController _breathingAnimCtrl;
  late Animation<double> _breathingOpacityAnim;

  final Set<String> _viewedReelSlugs = {};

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

    _starAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _starScaleAnim = TweenSequence<double>([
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
    ]).animate(_starAnimCtrl);

    _discAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.reels.any((reel) => reel.hasAudio)) {
      _discAnimCtrl.repeat();
    }

    _breathingAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _breathingOpacityAnim = Tween<double>(begin: 0.20, end: 0.85).animate(
      CurvedAnimation(parent: _breathingAnimCtrl, curve: Curves.easeInOut),
    );
    if (!WidgetsBinding.instance.runtimeType.toString().contains('Test') &&
        widget.reels.any((reel) => reel.videoUrl.isNotEmpty)) {
      _breathingAnimCtrl.repeat(reverse: true);
    }

    // Initialize TikTok-style pre-cacher sliding window respecting visibility state
    _cacheService.setPlaybackEnabled(_shouldPlay);
    _cacheService.updateActiveIndex(
      currentIndex: _currentIndex,
      reels: widget.reels,
      onControllerReady: () {
        if (mounted) setState(() {});
      },
    );
  }

  bool get _shouldPlay =>
      widget.isActive &&
      _routeVisible &&
      !_navigatingAway &&
      _lifecycleState == AppLifecycleState.resumed &&
      !_commentsOpen &&
      !_userPaused;

  Future<void> _syncPlaybackState() =>
      _cacheService.setPlaybackEnabled(_shouldPlay);

  Future<void> _pushNamedPaused(
    String routeName, {
    Object? arguments,
  }) async {
    _navigatingAway = true;
    await _syncPlaybackState();
    if (!mounted) return;
    try {
      await Navigator.pushNamed(context, routeName, arguments: arguments);
    } finally {
      _navigatingAway = false;
      if (mounted) {
        await _syncPlaybackState();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is ModalRoute<void> && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        AppNavigator.routeObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      AppNavigator.routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPushNext() {
    _routeVisible = false;
    _syncPlaybackState();
  }

  @override
  void didPopNext() {
    _routeVisible = true;
    _syncPlaybackState();
  }

  @override
  void didUpdateWidget(covariant TikTokStyleReelPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _syncPlaybackState();
    }
    if (oldWidget.reels.length < widget.reels.length) {
      _seedLiveSocialState(widget.reels.skip(oldWidget.reels.length));
      if (!WidgetsBinding.instance.runtimeType.toString().contains('Test') &&
          !_breathingAnimCtrl.isAnimating &&
          widget.reels.any((reel) => reel.videoUrl.isNotEmpty)) {
        _breathingAnimCtrl.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    AppNavigator.routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _starAnimCtrl.dispose();
    _discAnimCtrl.dispose();
    _breathingAnimCtrl.dispose();
    _cacheService.disposeAll();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycleState = state;
    _syncPlaybackState();
  }

  @override
  Widget build(BuildContext context) => _buildPlayer(context);

  // Vertical Action Rail (Matching goroadik.com/feed exact Web Icons & Metrics)

  // Bottom Details Overlay (Author in frosted container, compact title/price, single sleek CTA)

  // Full-width Prominent Bottom CTA Bar (Matching goroadik.com/feed exact Web .reel-feed-cta & .reel-feed-cta--guest)

  void _updatePlayerState(VoidCallback action) => setState(action);


  // --- Merged from tiktok_player_state_actions.part.dart ---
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
      _updatePlayerState(() {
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
      _updatePlayerState(() {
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
      final msg = error is DioException
          ? ApiResponseParser.exceptionFromDio(error).message
          : error.toString();
      AppToast.showError(context, msg);
    } finally {
      _pendingSocialActions.remove(key);
    }
  }

  Future<void> _togglePlayback(
    VideoPlayerController? controller, [
    int? index,
  ]) async {
    if (controller == null || !controller.value.isInitialized) {
      if (index != null && _cacheService.hasError(index)) {
        _cacheService.retryIndex(
          index: index,
          reels: widget.reels,
          onControllerReady: () {
            if (mounted) _updatePlayerState(() {});
          },
        );
      }
      return;
    }
    if (controller.value.isPlaying) {
      _userPaused = true;
      await _syncPlaybackState();
    } else {
      _userPaused = false;
      await _syncPlaybackState();
    }
    if (mounted) _updatePlayerState(() {});
  }

  void _onPageChanged(int index) {
    _updatePlayerState(() {
      _currentIndex = index;
      _userPaused = false;
      _isCaptionExpanded = false;
    });
    _syncPlaybackState();
    widget.onPageChanged?.call(index);
    _recordView(index);
    // Silent scroll without intrusive tick vibration

    // Trigger sliding window: keeps previous, current, and pre-caches next video!
    _cacheService.updateActiveIndex(
      currentIndex: index,
      reels: widget.reels,
      onControllerReady: () {
        if (mounted) _updatePlayerState(() {});
      },
    );
  }

  void _onDoubleTap(TapDownDetails details, ReelVideoItem reel) {
    if (reel.isLiveFeedItem) {
      if (!_likedReels.contains(reel.id)) {
        _applySocialAction(reel, ReelSocialAction.like);
      }
    } else {
      _likedReels.add(reel.id);
    }
    _updatePlayerState(() {
      _starPosition = details.localPosition;
      _showCenterStar = true;
    });

    _starAnimCtrl.forward(from: 0.0).then((_) {
      if (mounted) {
        _updatePlayerState(() => _showCenterStar = false);
      }
    });
  }

  // --- Merged from tiktok_player_render.part.dart ---
Widget _buildPlayer(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Vertical Reels PageView (Ultra-Smooth Snappy TikTok Swipe)
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.axis != Axis.vertical) return false;
              if (notification is ScrollStartNotification &&
                  notification.dragDetails != null) {
                _dragStartPage = _pageController.hasClients
                    ? (_pageController.page?.round() ?? _currentIndex)
                    : _currentIndex;
              } else if (notification is ScrollEndNotification) {
                _dragStartPage = null;
              }
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              physics: SnappyVerticalPageScrollPhysics(
                parent: const BouncingScrollPhysics(),
                getActiveIndex: () => _dragStartPage ?? _currentIndex,
                transitionThreshold: 0.025,
              ),
              itemCount: widget.reels.length,
              onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              final reel = widget.reels[index];
              final controller = _cacheService.getController(index);
              final isCurrent = index == _currentIndex;
              final isInitialized =
                  controller != null && controller.value.isInitialized;
              final isWideOrSquare =
                  isInitialized && controller.value.aspectRatio > 0.65;

              return Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onDoubleTapDown: (details) => _onDoubleTap(details, reel),
                    onTap: () => _togglePlayback(controller, index),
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
                                _buildThumbnail(
                                  reel.photoUrls[photoIndex],
                                  fit: BoxFit.contain,
                                ),
                          )
                        else
                          _buildThumbnail(
                            reel.thumbnailUrl,
                            reelSlug: reel.id,
                            fit: isWideOrSquare ? BoxFit.contain : BoxFit.cover,
                          ),

                        // 2. Active Video Player Layer (Cross-faded smoothly, only when error-free)
                        if (isInitialized && !controller.value.hasError)
                          SizedBox.expand(
                            child: FittedBox(
                              fit: isWideOrSquare
                                  ? BoxFit.contain
                                  : BoxFit.cover,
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

                        // 4. Center Play/Pause or Retry indicator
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
                          )
                        else if (reel.videoUrl.isNotEmpty &&
                            _cacheService.hasError(index))
                          Center(
                            child: Container(
                              padding: EdgeInsets.all(14.r),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.refresh_rounded,
                                color: Colors.white,
                                size: 36.r,
                              ),
                            ),
                          ),


                        // 5. Roadik Center Double-Tap Pop Star Animation
                        if (_showCenterStar && isCurrent)
                          Positioned(
                            left: _starPosition.dx - 50.r,
                            top: _starPosition.dy - 50.r,
                            child: ScaleTransition(
                              scale: _starScaleAnim,
                              child: Icon(
                                Icons.star_rounded,
                                color: AppColors.secondary,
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
                    bottom: MediaQuery.paddingOf(context).bottom +
                        (TikTokStyleReelPlayer.showBottomCta ? 66.h : 20.h),
                    end: 12.w,
                    child: _buildActionRail(reel),
                  ),

                  // 7. Bottom Creator & Car Details Overlay (Start-aligned: Left in LTR, Right in RTL)
                  PositionedDirectional(
                    bottom: MediaQuery.paddingOf(context).bottom +
                        (TikTokStyleReelPlayer.showBottomCta ? 52.h : 14.h),
                    start: 16.w,
                    end: 80.w,
                    child: _buildBottomDetails(reel),
                  ),

                  // 8. Full-width Prominent Bottom CTA (Currently hidden)
                  if (TikTokStyleReelPlayer.showBottomCta)
                    PositionedDirectional(
                      bottom: MediaQuery.paddingOf(context).bottom + 8.h,
                      start: 16.w,
                      end: 16.w,
                      child: _buildBottomCtaButton(reel),
                    ),

                  // 9. Progress Scrubbing Bar (Only for video reels — never shown on photo-only reels)
                  if (reel.videoUrl.isNotEmpty)
                    Positioned(
                      bottom: MediaQuery.paddingOf(context).bottom,
                      left: 0,
                      right: 0,
                      child: (controller != null &&
                              controller.value.isInitialized &&
                              !_cacheService.hasError(index))
                          ? SizedBox(
                              height: 2.h,
                              child: VideoProgressIndicator(
                                controller,
                                allowScrubbing: true,
                                padding: EdgeInsets.zero,
                                colors: const VideoProgressColors(
                                  playedColor: AppColors.roadikRed,
                                  bufferedColor: Colors.white30,
                                  backgroundColor: Colors.white12,
                                ),
                              ),
                            )
                          : _cacheService.hasError(index)
                              ? const SizedBox.shrink()
                              : AnimatedBuilder(
                                  key: const ValueKey('reel-video-loading-bar'),
                                  animation: _breathingOpacityAnim,
                                  builder: (context, _) => Container(
                                    height: 2.h,
                                    color: Colors.white.withValues(
                                      alpha: _breathingOpacityAnim.value,
                                    ),
                                  ),
                                ),
                    ),
                ],
              );
            },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnail(
    String source, {
    String? reelSlug,
    BoxFit fit = BoxFit.cover,
  }) {
    final trimmed = source.trim();
    final uri = Uri.tryParse(trimmed);
    final isRemote =
        uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
    final emptyBackdrop = Container(color: Colors.black);
    final errorPlaceholder = Container(
      color: Colors.black26,
      alignment: Alignment.center,
      child: const Icon(
        Icons.play_circle_outline_rounded,
        color: Colors.white70,
      ),
    );

    if (trimmed.isEmpty) {
      final cachedPath = reelSlug != null && reelSlug.isNotEmpty
          ? ReelThumbnailService.instance.getCachedPathSync(reelSlug)
          : null;
      if (cachedPath != null) {
        return SizedBox.expand(
          child: Image.file(
            File(cachedPath),
            fit: fit,
            errorBuilder: (_, _, _) => emptyBackdrop,
          ),
        );
      }
      return SizedBox.expand(child: emptyBackdrop);
    }

    return SizedBox.expand(
      child: isRemote
          ? Image.network(
              trimmed,
              fit: fit,
              errorBuilder: (_, _, _) => errorPlaceholder,
            )
          : Image.asset(
              trimmed,
              fit: fit,
              errorBuilder: (_, _, _) => errorPlaceholder,
            ),
    );
  }

  // --- Merged from tiktok_player_action_rail.part.dart ---
Widget _buildActionRail(ReelVideoItem reel) {
    final isLiked = _likedReels.contains(reel.id);
    final isBookmarked = _bookmarkedReels.contains(reel.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!(reel.isLiveFeedItem && reel.isOwnReel)) ...[
          // Hide buyer engagement controls from the owner's live reel.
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
              color: isLiked
                  ? AppColors.secondary
                  : const Color(0xFFFFFFFF),
              label: likeCount > 0 ? '$likeCount' : null,
              labelColor: isLiked
                  ? AppColors.secondary
                  : const Color(0xE0FFFFFF),
              onTap: () {
                _applySocialAction(reel, ReelSocialAction.like);
              },
            );
          }(),
          SizedBox(height: 12.h),
        ],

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

        if (!(reel.isLiveFeedItem && reel.isOwnReel)) ...[
          // 4. Bookmark / Save Button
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
        ],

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
                    ? AppStringsCatalog06.demoReportSubmitted.tr(context)
                    : AppStringsCatalog10.reportSubmitted.tr(context)),
          );
        } else {
          AppToast.showError(
            context,
            result.message ?? AppStringsCatalog04.error.tr(context),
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
    AppToast.showSuccess(
      context,
      currentReel.isDemoData
          ? AppStringsCatalog06.demoReportSubmitted.tr(context)
          : AppStringsCatalog10.reportSubmitted.tr(context),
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
                AppStringsCatalog06.shareReel.tr(context),
                style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 4.h),
              if (reel.isDemoData)
                Text(
                  AppStringsCatalog02.demoDataNotice.tr(context),
                  style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                ),
              SizedBox(height: 8.h),
              SelectableText(shareLink, style: TextStyle(fontSize: 12.sp)),
              SizedBox(height: 8.h),
              ListTile(
                key: const ValueKey('copy-reel-link'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.copy_rounded),
                title: Text(AppStringsCatalog06.copyReelLink.tr(context)),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: shareLink));
                  if (!mounted || !sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                  AppToast.showSuccess(
                    context,
                    AppStringsCatalog06.reelLinkCopied.tr(context),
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

  // --- Merged from tiktok_player_bottom_details.part.dart ---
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
          onTap:
              reel.isDemoData ||
                  reel.businessSlug?.isNotEmpty == true ||
                  reel.sellerPublicId?.isNotEmpty == true
              ? () => _pushNamedPaused(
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
                )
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
                              if (!AppPreferences().isLoggedIn &&
                                  !reel.isDemoData) {
                                Navigator.pushNamed(context, AppRoutes.login);
                                return;
                              }
                              _applySocialAction(reel, ReelSocialAction.follow);
                            },
                            child: Builder(
                              builder: (context) {
                                final followBg =
                                    Theme.of(context).colorScheme.primary;
                                final followFg =
                                    ThemeData.estimateBrightnessForColor(
                                          followBg,
                                        ) ==
                                        Brightness.light
                                    ? Colors.black
                                    : Colors.white;
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 7.w,
                                    vertical: 2.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isFollowed
                                        ? Colors.black.withValues(alpha: 0.45)
                                        : followBg,
                                    borderRadius: BorderRadius.circular(10.r),
                                    border: Border.all(
                                      color: isFollowed
                                          ? const Color(0xFF10B981)
                                          : followBg,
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
                                            : followFg,
                                      ),
                                      SizedBox(width: 3.w),
                                      Text(
                                        (isFollowed
                                                ? AppStringsCatalog06.following
                                                : AppStringsCatalog06.follow)
                                            .tr(context),
                                        style: TextStyle(
                                          color: isFollowed
                                              ? const Color(0xFF10B981)
                                              : followFg,
                                          fontSize: 9.5.sp,
                                          fontWeight: FontWeight.bold,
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
              _updatePlayerState(() {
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
                          color: Theme.of(context).colorScheme.primary,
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

  // --- Merged from tiktok_player_bottom_actions.part.dart ---
Widget _buildBottomCtaButton(ReelVideoItem reel) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    if (reel.isOwnReel) {
      return const SizedBox.shrink();
    }

    if (reel.shouldOpenBusiness) {
      return SizedBox(
        width: double.infinity,
        height: 38.h,
        child: ElevatedButton(
          key: ValueKey('reel-business-cta-${reel.id}'),
          onPressed: () => _pushNamedPaused(
            AppRoutes.sellerProfile,
            arguments: {'business_slug': reel.businessSlug, 'is_demo': false},
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9999.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 14.w),
          ),
          child: Text(
            AppStringsCatalog09.viewBusiness.tr(context),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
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
          height: 38.h,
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
              padding: EdgeInsets.symmetric(horizontal: 14.w),
            ),
            child: Text(
              isArabic
                  ? 'سجل دخولك للتواصل مع المعلن'
                  : 'Log in to contact advertiser',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        );
      }
    }

    if (reel.shouldShowContact) {
      final c = AppColors.of(context);
      final btnBg = c.isDark ? AppColors.secondary : c.primary;
      final btnFg = c.isDark ? Colors.black : Colors.white;
      final hasPhone = reel.phoneUrl != null && reel.phoneUrl!.isNotEmpty;
      final ctaLabel =
          reel.title.contains('سيار') ||
              reel.authorCategory == 'vehicles' ||
              reel.authorCategory.contains('سيار')
          ? (isArabic ? 'عرض المركبة' : 'View Vehicle')
          : (isArabic ? 'تواصل معنا' : 'Contact Us');

      return SizedBox(
        width: double.infinity,
        height: 38.h,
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
            backgroundColor: btnBg,
            foregroundColor: btnFg,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9999.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 14.w),
          ),
          child: Text(
            ctaLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: btnFg,
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _showCommentsSheet(ReelVideoItem reel) async {
    _commentsOpen = true;
    await _syncPlaybackState();
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ReelCommentsBottomSheet(
        reel: reel,
        onCommentAdded: () {
          if (mounted) {
            _updatePlayerState(() {
              _commentCountDeltas[reel.id] =
                  (_commentCountDeltas[reel.id] ?? 0) + 1;
            });
          }
        },
      ),
    );
    _commentsOpen = false;
    if (mounted) {
      await _syncPlaybackState();
    }
  }

}
