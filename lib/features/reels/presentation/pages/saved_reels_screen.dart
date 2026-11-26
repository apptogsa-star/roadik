import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/data/saved_reels_api.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';
import 'package:roadik/injection_container.dart';

class SavedReelsScreen extends StatefulWidget {
  const SavedReelsScreen({super.key, this.api});

  final SavedReelsApi? api;

  @override
  State<SavedReelsScreen> createState() => _SavedReelsScreenState();
}

class _SavedReelsScreenState extends State<SavedReelsScreen> {
  late final SavedReelsApi _api =
      widget.api ??
      (sl.isRegistered<SavedReelsApi>()
          ? sl<SavedReelsApi>()
          : SavedReelsApi(apiClient: sl<ApiClient>()));
  List<FeedReel> _items = const [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  int _page = 0;
  String? _error;
  final Set<String> _working = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool next = false}) async {
    if (!AppPreferences().isLoggedIn) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
      });
      return;
    }

    final nextPage = next ? _page + 1 : 1;
    setState(() {
      if (next) {
        _loadingMore = true;
      } else {
        _loading = true;
        _error = null;
      }
    });

    try {
      final response = await _api.getSavedReels(page: nextPage);
      if (!mounted) return;
      setState(() {
        _page = nextPage;
        _items = next ? [..._items, ...response.items] : response.items;
        _hasMore = response.hasMore;
        _loading = false;
        _loadingMore = false;
      });
    } on ApiException catch (apiError) {
      if (!mounted) return;
      setState(() {
        _error = apiError.message;
        _loading = false;
        _loadingMore = false;
      });
    } on DioException catch (dioError) {
      if (!mounted) return;
      setState(() {
        _error = ApiResponseParser.exceptionFromDio(dioError).message;
        _loading = false;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is Exception
            ? error.toString()
            : error.toString();
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  Future<void> _unsave(FeedReel reel) async {
    setState(() => _working.add(reel.slug));
    try {
      final ok = !(await _api.toggleSave(reel.slug));
      if (!mounted) return;
      if (ok) {
        setState(() {
          _items = _items.where((element) => element.slug != reel.slug).toList();
        });
      }
    } catch (error) {
      if (mounted) {
        AppToast.showError(context, error.toString());
      }
    } finally {
      if (mounted) setState(() => _working.remove(reel.slug));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authenticated = AppPreferences().isLoggedIn;
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: MainAppbar(
        title: AppStrings.savedReels.tr(context),
        showBottomBorder: true,
      ),
      body: !authenticated
          ? RoadikGuestPlaceholder(
              icon: Icons.bookmark_border_rounded,
              title: AppStrings.savedReels.tr(context),
              message: AppStrings.guestModeMessage.tr(context),
              onLoggedIn: () async {
                if (mounted && AppPreferences().isLoggedIn) await _load();
              },
            )
          : _loading && _items.isEmpty
          ? _buildSavedReelsShimmer()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) ...[
                    Text(
                      _error!,
                      key: const ValueKey('saved-reels-error'),
                      style: TextStyle(color: colors.textSecondary),
                    ),
                    TextButton(
                      key: const ValueKey('saved-reels-retry'),
                      onPressed: () => _load(next: _items.isNotEmpty),
                      child: Text(AppStrings.retry.tr(context)),
                    ),
                  ],
                  if (_error == null && _items.isEmpty)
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
                            AppStrings.savedReels.tr(context),
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 15.sp,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            AppStrings.savedReelsEmptyHint.tr(context),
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
                  for (final reel in _items)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF14171E),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF262C3A)),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 52,
                            height: 68,
                            color: const Color(0xFF0C0E12),
                            child: reel.posterUrl.isEmpty
                                ? const Icon(
                                    Icons.play_circle_fill_rounded,
                                    color: AppColors.roadikYellow,
                                    size: 28,
                                  )
                                : Image.network(
                                    reel.posterUrl,
                                    width: 52,
                                    height: 68,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.play_circle_fill_rounded,
                                      color: AppColors.roadikYellow,
                                      size: 28,
                                    ),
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
                            builder: (_) =>
                                ReelsScreen(initialReelSlug: reel.slug),
                          ),
                        ),
                        trailing: IconButton(
                          key: ValueKey('unsave-${reel.slug}'),
                          onPressed: _working.contains(reel.slug)
                              ? null
                              : () => _unsave(reel),
                          icon: const Icon(
                            Icons.bookmark_rounded,
                            color: AppColors.roadikYellow,
                          ),
                          tooltip: AppStrings.removeBtnLabelText.tr(context),
                        ),
                      ),
                    ),
                  if (_hasMore && _error == null)
                    TextButton(
                      onPressed: _loadingMore ? null : () => _load(next: true),
                      child: Text(AppStrings.more.tr(context)),
                    ),
                  if (_loadingMore)
                    const Center(child: CircularProgressIndicator()),
                ],
              ),
            ),
    );
  }

  Widget _buildSavedReelsShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF14171E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF262C3A)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: const CustomShimmer.rectangular(
                width: 52,
                height: 68,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const CustomShimmer.rectangular(
                      height: 14,
                      width: 140,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const CustomShimmer.rectangular(
                      height: 10,
                      width: 80,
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
