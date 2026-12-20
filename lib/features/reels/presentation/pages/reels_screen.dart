import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/data/feed_reel_adapter.dart';
import 'package:roadik/features/reels/presentation/reel_social_coordinator.dart';
import 'package:roadik/injection_container.dart';
import '../widgets/tiktok_style_reel_player.dart';
import '../../services/reel_cache_service.dart';
import '../../services/reel_thumbnail_service.dart';




class ReelsScreen extends StatefulWidget {
  final int initialIndex;
  final FeedApi? feedApi;
  final String? initialReelSlug;
  final FeedQuery? initialFilters;
  final String? scopeTitle;
  final int deepLinkNonce;
  final bool isActive;
  final bool embedded;

  const ReelsScreen({
    super.key,
    this.initialIndex = 0,
    this.feedApi,
    this.initialReelSlug,
    this.initialFilters,
    this.scopeTitle,
    this.deepLinkNonce = 0,
    this.isActive = true,
    this.embedded = false,
  });

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  late final FeedApi _feedApi = widget.feedApi ?? sl<FeedApi>();
  List<FeedReel> _items = const [];
  FeedPage? _page;
  String _tab = 'for_you';
  String? _error;
  bool _loading = true;
  bool _loadingMore = false;
  final Map<String, bool> _followingByBusiness = {};

  bool get _isAccountScoped => widget.initialFilters?.isAccountScoped == true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadFirstPage());
  }

  @override
  void didUpdateWidget(covariant ReelsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final slug = widget.initialReelSlug?.trim();
    final slugChanged = widget.initialReelSlug != oldWidget.initialReelSlug;
    final nonceChanged = widget.deepLinkNonce != oldWidget.deepLinkNonce;
    if ((slugChanged || nonceChanged) && slug != null && slug.isNotEmpty) {
      setState(() {
        _tab = 'for_you';
        _items = const [];
        _page = null;
      });
      _loadFirstPage();
    }
  }

  Future<void> _loadFirstPage() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final locale = Localizations.localeOf(context).languageCode;
    try {
      if (ReelSocialCoordinator.instance.hasPendingAction &&
          AppPreferences().isLoggedIn) {
        await ReelSocialCoordinator.instance.resume(_feedApi);
      }
      final page = await _feedApi.getFeed(
        _query(
          locale: locale,
          reel: _tab == 'for_you' ? widget.initialReelSlug : null,
        ),
      );
      if (!mounted || (!_isAccountScoped && page.tab != _tab)) return;
      ReelThumbnailService.instance.seedFromFeedReels(page.items);
      setState(() {
        _page = page;
        _items = page.items;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is DioException
            ? ApiResponseParser.exceptionFromDio(error).message
            : error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    final current = _page;
    if (_loadingMore || current == null || !current.hasLoadableNextPage) {
      return;
    }
    setState(() => _loadingMore = true);
    try {
      final page = await _feedApi.getFeed(
        _query(
          locale: Localizations.localeOf(context).languageCode,
          cursor: current.nextCursor,
          cycle: current.nextCycle,
        ),
      );
      if (!mounted || (!_isAccountScoped && page.tab != _tab)) return;
      ReelThumbnailService.instance.seedFromFeedReels(page.items);
      final seen = _items.map((item) => item.slug).toSet();
      setState(() {
        _items = [
          ..._items,
          ...page.items.where((item) => seen.add(item.slug)),
        ];
        _page = page.nextCursor == current.nextCursor
            ? FeedPage(
                items: page.items,
                tab: page.tab,
                tabs: page.tabs,
                hasMore: false,
              )
            : page;
      });
    } catch (_) {
      // Background pagination failure when offline is silent, matching TikTok & Instagram
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _switchTab(String tab) {
    if (tab == _tab) return;
    setState(() {
      _tab = tab;
      _items = const [];
      _page = null;
    });
    _loadFirstPage();
  }

  FeedQuery _query({
    required String locale,
    String? reel,
    String? cursor,
    int? cycle,
  }) {
    final filters = widget.initialFilters;
    return FeedQuery(
      locale: locale,
      tab: _tab,
      perPage: 30,
      reel: reel,
      business: filters?.business,
      seller: filters?.seller,
      cursor: cursor,
      cycle: cycle,
      search: filters?.search,
      category: filters?.category,
      intent: filters?.intent,
      near: filters?.near ?? false,
      latitude: filters?.latitude,
      longitude: filters?.longitude,
      make: filters?.make,
      model: filters?.model,
      modelId: filters?.modelId,
      generation: filters?.generation,
      generationId: filters?.generationId,
      trim: filters?.trim,
      trimId: filters?.trimId,
      year: filters?.year,
    );
  }

  Future<ReelSocialResult?> _handleSocialAction(
    ReelVideoItem reel,
    ReelSocialAction action,
  ) async {
    if (!AppPreferences().isLoggedIn) {
      ReelSocialCoordinator.instance.defer(
        reelSlug: reel.backendReference ?? reel.id,
        action: action,
        businessSlug: reel.businessSlug,
        wasFollowing: reel.initiallyFollowing,
      );
      if (mounted) Navigator.of(context).pushNamed(AppRoutes.login);
      return null;
    }
    final slug = reel.backendReference ?? reel.id;
    final FeedToggleResult result;
    switch (action) {
      case ReelSocialAction.like:
        result = await _feedApi.toggleLike(slug);
      case ReelSocialAction.save:
        result = await _feedApi.toggleSave(slug);
      case ReelSocialAction.follow:
        final business = reel.businessSlug;
        if (business == null || !reel.canFollowProvider) return null;
        final wasFollowing =
            _followingByBusiness[business] ?? reel.initiallyFollowing;
        result = await _feedApi.setFollowing(
          businessSlug: business,
          follow: !wasFollowing,
        );
        if (result.active != null) {
          _followingByBusiness[business] = result.active!;
        }
    }
    if (result.active == null) {
      throw StateError('Server did not return the updated action state');
    }
    return ReelSocialResult(active: result.active!, count: result.count);
  }

  String _tabLabel(BuildContext context, String tab) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final normalized = tab.trim().toLowerCase().replaceAll(
      RegExp(r'[\s\-_]+'),
      '_',
    );
    if (normalized == 'for_you' ||
        normalized == 'foryou' ||
        normalized == 'for you') {
      return isAr ? 'لك' : 'For You';
    }
    if (normalized == 'following') {
      return isAr ? 'المتابعون' : 'Following';
    }
    return tab;
  }

  @override
  Widget build(BuildContext context) => _buildReelsPage(context);


  // --- Merged from reels_screen_header.part.dart ---
Widget _buildTopHeader() {
    final tabs = _page?.tabs ?? const ['for_you', 'following'];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        child: SizedBox(
          height: 44.h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Back Button (Start: Right in RTL Arabic, Left in LTR; hidden on main tab)
              if (!widget.embedded && Navigator.of(context).canPop())
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: EdgeInsets.all(7.r),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 16.r,
                      ),
                    ),
                  ),
                ),

              // Roadik Logo:
              // When standalone with back button: placed at opposite end (Left in RTL)
              // Otherwise: placed at Start
              Align(
                alignment: (!widget.embedded && Navigator.of(context).canPop())
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Transform.translate(
                  offset: Offset(0, -3.h),
                  child: Image.asset(
                    'assets/images/branding/roadik_logo_yellow.png',
                    height: 26.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // Center Header:
              // - When scoped to a specific business or seller (TikTok profile reels):
              //   hide "For You / Following" tabs and display the scoped account title.
              // - Otherwise: TikTok-style segment tabs «لك» | «المتابعون».
              if (_isAccountScoped)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 56.w),
                  child: Text(
                    _scopedHeaderTitle(context),
                    key: const ValueKey('feed-scope-title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.85),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final tab in tabs.where(
                      (t) => t == 'for_you' || t == 'following',
                    )) ...[
                      GestureDetector(
                        key: ValueKey('feed-tab-$tab'),
                        onTap: () => _switchTab(tab),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 2.h,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _tabLabel(context, tab),
                                style: TextStyle(
                                  color: _tab == tab
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.6),
                                  fontSize: _tab == tab ? 15.sp : 14.sp,
                                  fontWeight: _tab == tab
                                      ? FontWeight.w900
                                      : FontWeight.w600,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(alpha: 0.8),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 3.h),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: _tab == tab ? 22.w : 0,
                                height: 2.5.h,
                                decoration: BoxDecoration(
                                  color: _tab == tab
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(2.r),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _scopedHeaderTitle(BuildContext context) {
    final explicit = widget.scopeTitle?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final fromItem = _items.isNotEmpty ? _items.first.sellerName.trim() : '';
    if (fromItem.isNotEmpty) return fromItem;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? 'الريلز' : 'Reels';
  }

  // --- Merged from reels_screen_shimmer.part.dart ---
Widget _buildReelShimmer(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomShimmer.rectangular(
              height: double.infinity,
              width: double.infinity,
            ),
          ),
          // Action Rail Shimmer (End-aligned: Left in RTL Arabic, Right in LTR)
          PositionedDirectional(
            end: 12.w,
            bottom: bottomPadding + 66.h,
            child: Column(
              children: [
                CustomShimmer.circular(radius: 22.r),
                SizedBox(height: 16.h),
                CustomShimmer.circular(radius: 20.r),
                SizedBox(height: 16.h),
                CustomShimmer.circular(radius: 20.r),
                SizedBox(height: 16.h),
                CustomShimmer.circular(radius: 20.r),
                SizedBox(height: 16.h),
                CustomShimmer.circular(radius: 20.r),
              ],
            ),
          ),
          // Bottom Creator & Car Details Overlay Shimmer (Start-aligned: Right in RTL Arabic, Left in LTR)
          PositionedDirectional(
            start: 16.w,
            end: 80.w,
            bottom: bottomPadding + 60.h,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomShimmer.rectangular(height: 16.h, width: 140.w),
                SizedBox(height: 8.h),
                CustomShimmer.rectangular(height: 12.h, width: 220.w),
                SizedBox(height: 6.h),
                CustomShimmer.rectangular(height: 12.h, width: 180.w),
              ],
            ),
          ),
          // Bottom CTA Button Shimmer
          PositionedDirectional(
            start: 16.w,
            end: 16.w,
            bottom: bottomPadding + 8.h,
            child: CustomShimmer.rectangular(
              height: 44.h,
              shapeBorder: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Merged from reels_screen_content.part.dart ---
Widget _buildReelsPage(BuildContext context) {
    final items = _items.map(feedReelToPlayerItem).toList();
    final startSlug = _page?.startReelSlug ?? widget.initialReelSlug;
    final startIndex = startSlug == null
        ? widget.initialIndex
        : _items.indexWhere(
            (item) => item.slug == startSlug || item.reference == startSlug,
          );
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (items.isNotEmpty)
            TikTokStyleReelPlayer(
              key: ValueKey(
                'feed-player-$_tab-${startSlug ?? ''}-${widget.deepLinkNonce}',
              ),
              reels: items,
              initialIndex: startIndex < 0 ? 0 : startIndex,
              isActive: widget.isActive,
              onSocialAction: _handleSocialAction,
              onPageChanged: (index) {
                if (index >= items.length - 3) _loadMore();
              },
            )
          else
            _loading
                ? _buildReelShimmer(context)
                : Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_error == null) ...[
                            Container(
                              width: 72.r,
                              height: 72.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF141720),
                                border: Border.all(
                                  color: const Color(0xFF262C3A),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                _tab == 'following'
                                    ? Icons.person_add_alt_1_rounded
                                    : Icons.video_library_outlined,
                                color: AppColors.roadikYellow,
                                size: 34.r,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              _tab == 'following'
                                  ? AppStringsCatalog06.feedEmptyFollowing.tr(
                                      context,
                                    )
                                  : AppStringsCatalog02.noReelsForFilter.tr(
                                      context,
                                    ),
                              key: const ValueKey('feed-empty-state'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                            ),
                            if (_tab == 'following') ...[
                              SizedBox(height: 16.h),
                              ElevatedButton(
                                onPressed: () => _switchTab('for_you'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).colorScheme.primary,
                                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20.w,
                                    vertical: 10.h,
                                  ),
                                ),
                                child: Text(
                                  Localizations.localeOf(
                                            context,
                                          ).languageCode ==
                                          'ar'
                                      ? 'استكشف ريلز لك'
                                      : 'Explore For You',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ] else ...[
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                            SizedBox(height: 12.h),
                            TextButton(
                              key: const ValueKey('feed-retry-button'),
                              onPressed: _loadFirstPage,
                              child: Text(
                                AppStringsCatalog04.retry.tr(context),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
          Positioned(top: 0, left: 0, right: 0, child: _buildTopHeader()),
          if (_loadingMore)
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                ),
                clipBehavior: Clip.antiAlias,
                child: const CustomShimmer.rectangular(height: 4),
              ),
            ),
        ],
      ),
    );
  }

}
