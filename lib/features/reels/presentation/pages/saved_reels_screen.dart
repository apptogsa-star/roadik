import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/data/saved_reels_api.dart';
import 'package:roadik/features/reels/presentation/widgets/saved_reels_content.dart';
import 'package:roadik/features/reels/services/reel_thumbnail_service.dart';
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
      ReelThumbnailService.instance.seedFromFeedReels(response.items);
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
        _error = error is Exception ? error.toString() : error.toString();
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
          _items = _items
              .where((element) => element.slug != reel.slug)
              .toList();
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
  Widget build(BuildContext context) => SavedReelsContent(
    authenticated: AppPreferences().isLoggedIn,
    loading: _loading,
    loadingMore: _loadingMore,
    hasMore: _hasMore,
    items: _items,
    error: _error,
    workingSlugs: _working,
    onRefresh: _load,
    onRetry: (next) => _load(next: next),
    onLoadMore: () => _load(next: true),
    onUnsave: _unsave,
  );
}
