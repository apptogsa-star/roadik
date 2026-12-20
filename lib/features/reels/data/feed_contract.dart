import 'feed_reel_models.dart';

export 'feed_reel_models.dart';

class FeedQuery {
  const FeedQuery({
    this.locale = 'ar',
    this.tab = 'for_you',
    this.perPage = 10,
    this.reel,
    this.business,
    this.seller,
    this.search,
    this.category,
    this.intent,
    this.near = false,
    this.latitude,
    this.longitude,
    this.make,
    this.model,
    this.modelId,
    this.generation,
    this.generationId,
    this.trim,
    this.trimId,
    this.year,
    this.cursor,
    this.cycle,
  });

  final String locale;
  final String tab;
  final int perPage;
  final String? reel;
  final String? business;
  final String? seller;
  final String? search;
  final String? category;
  final String? intent;
  final bool near;
  final double? latitude;
  final double? longitude;
  final String? make;
  final String? model;
  final int? modelId;
  final String? generation;
  final int? generationId;
  final String? trim;
  final int? trimId;
  final int? year;
  final String? cursor;
  final int? cycle;

  bool get isAccountScoped => _has(business) || _has(seller);

  Map<String, String> get locationHeaders {
    final lat = latitude;
    final lng = longitude;
    if (!near ||
        lat == null ||
        lng == null ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      return const {};
    }
    return {'X-Device-Lat': lat.toString(), 'X-Device-Lng': lng.toString()};
  }

  Map<String, dynamic> toParameters() => {
    ..._filters(),
    'tab': tab,
    'per_page': perPage.clamp(4, 30),
    if (_has(reel)) 'reel': reel!.trim(),
    if (_has(cursor) && cycle != null) ...{
      'cursor': cursor!.trim(),
      'cycle': cycle,
    },
  };

  Map<String, dynamic> toDiscoveryParameters({
    int page = 1,
    int perPage = 20,
  }) => {
    ..._filters(),
    'page': page < 1 ? 1 : page,
    'per_page': perPage.clamp(1, 50),
  };

  Map<String, dynamic> _filters() => {
    'locale': locale,
    if (_has(business)) 'business': business!.trim(),
    if (_has(seller)) 'seller': seller!.trim(),
    if (_has(search)) 'search': search!.trim(),
    if (_has(category)) 'category': category!.trim(),
    if (_has(intent)) 'intent': intent!.trim(),
    if (near) 'near': 1,
    if (_has(make)) 'make': make!.trim(),
    if (modelId != null)
      'model_id': modelId
    else if (_has(model))
      'model': model!.trim(),
    if (generationId != null)
      'generation_id': generationId
    else if (_has(generation))
      'generation': generation!.trim(),
    if (trimId != null)
      'trim_id': trimId
    else if (_has(trim))
      'trim': trim!.trim(),
    if (year != null) 'year': year,
  };

  static bool _has(String? value) => value?.trim().isNotEmpty == true;
}

class FeedPage {
  const FeedPage({
    required this.items,
    required this.tab,
    required this.tabs,
    required this.hasMore,
    this.nextCursor,
    this.nextCycle,
    this.startReelSlug,
  });

  final List<FeedReel> items;
  final String tab;
  final List<String> tabs;
  final bool hasMore;
  final String? nextCursor;
  final int? nextCycle;
  final String? startReelSlug;

  bool get hasLoadableNextPage =>
      hasMore && nextCursor?.isNotEmpty == true && nextCycle != null;

  factory FeedPage.fromData(Map<String, dynamic> data) {
    final rawItems = data['items'];
    final rawTabs = data['tabs'];
    return FeedPage(
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (item) => FeedReel.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      tab: _string(data['tab']) ?? 'for_you',
      tabs: rawTabs is List
          ? rawTabs.map((tab) => tab.toString()).toList()
          : const ['for_you', 'following'],
      hasMore: data['has_more'] == true,
      nextCursor: _string(data['next_cursor']),
      nextCycle: _integer(data['next_cycle']),
      startReelSlug: _string(data['start_reel_slug']),
    );
  }
}

String? _string(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int? _integer(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '');
