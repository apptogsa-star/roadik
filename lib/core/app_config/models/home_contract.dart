class HomePayload {
  final int schemaVersion;
  final List<HomeSection> sections;
  final HomeLayoutContract? contract;

  const HomePayload({
    required this.schemaVersion,
    required this.sections,
    required this.contract,
  });

  factory HomePayload.fromJson(Map<String, dynamic> json) {
    final root = _asMap(json);
    final data = root['data'] is Map ? _asMap(root['data']) : root;
    final mobileLayout = _asMap(data['mobile_layout']);
    final rawSections = data['sections'] is List
        ? data['sections'] as List
        : mobileLayout['sections'] is List
        ? mobileLayout['sections'] as List
        : const [];
    final contractValue = data['mobile_layout_contract'];
    final contract = contractValue is Map
        ? HomeLayoutContract.fromJson(_asMap(contractValue))
        : null;
    final sectionLimit = contract == null || contract.maxSections <= 0
        ? 20
        : contract.maxSections;
    final sections = rawSections
        .whereType<Map>()
        .map((section) => HomeSection.fromJson(_asMap(section)))
        .take(sectionLimit)
        .toList(growable: false);

    return HomePayload(
      schemaVersion: _intValue(
        data['schema_version'] ?? mobileLayout['schema_version'],
        1,
      ),
      sections: sections,
      contract: contract,
    );
  }
}

class HomeSection {
  final String id;
  final String type;
  final int order;
  final String title;
  final String subtitle;
  final String viewAllLabel;
  final String displayMode;
  final String layout;
  final Map<String, dynamic> data;

  const HomeSection({
    required this.id,
    required this.type,
    required this.order,
    required this.title,
    required this.subtitle,
    required this.viewAllLabel,
    required this.displayMode,
    required this.layout,
    required this.data,
  });

  factory HomeSection.fromJson(Map<String, dynamic> json) {
    return HomeSection(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      order: int.tryParse(json['order']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      viewAllLabel: json['view_all_label']?.toString() ?? '',
      displayMode: json['display_mode']?.toString() ?? '',
      layout: json['layout']?.toString() ?? '',
      data: json['data'] is Map ? _asMap(json['data']) : <String, dynamic>{},
    );
  }

  List<HomeSectionItem> get items {
    final rawItems = data['items'];
    if (rawItems is List) {
      return rawItems
          .whereType<Map>()
          .map((item) => HomeSectionItem.fromJson(_asMap(item)))
          .toList();
    }
    return const [];
  }

  String effectiveDisplayMode(HomeLayoutContract? contract) {
    final allowed = contract?.displayModes[type] ?? const <String>[];
    if (displayMode.isNotEmpty && allowed.contains(displayMode)) {
      return displayMode;
    }
    if (allowed.isNotEmpty) return allowed.first;
    return switch (type) {
      'slider' ||
      'reels_rail' ||
      'sale_reels' ||
      'featured_businesses' => 'carousel',
      'category_chips' => 'chips',
      'nearby_businesses' => 'list',
      'quick_actions' => 'row',
      _ => displayMode,
    };
  }
}

class HomeSectionItem {
  final Map<String, dynamic> raw;
  final String actionType;
  final String actionValue;
  final Map<String, dynamic>? deepLink;
  final Map<String, dynamic>? link;

  const HomeSectionItem({
    required this.raw,
    required this.actionType,
    required this.actionValue,
    required this.deepLink,
    required this.link,
  });

  factory HomeSectionItem.fromJson(Map<String, dynamic> json) {
    return HomeSectionItem(
      raw: json,
      actionType: json['action_type']?.toString() ?? _inferActionType(json),
      actionValue: json['action_value']?.toString() ?? _inferActionValue(json),
      deepLink: json['deep_link'] is Map ? _asMap(json['deep_link']) : null,
      link: json['link'] is Map ? _asMap(json['link']) : null,
    );
  }

  static String _inferActionType(Map<String, dynamic> json) {
    final buttonUrl = json['button_url']?.toString();
    if (buttonUrl == null || buttonUrl.isEmpty) {
      return '';
    }
    final uri = Uri.tryParse(buttonUrl);
    final segments = uri?.pathSegments ?? const <String>[];
    if (segments.contains('products')) return 'product';
    if (segments.contains('categories')) return 'category';
    if (segments.contains('brands') || segments.contains('stores')) {
      return 'brand';
    }
    if (buttonUrl.startsWith('http')) return 'external_link';
    return '';
  }

  static String _inferActionValue(Map<String, dynamic> json) {
    final direct = json['action_value']?.toString();
    if (direct != null && direct.isNotEmpty) {
      return direct;
    }
    final buttonUrl = json['button_url']?.toString();
    if (buttonUrl == null || buttonUrl.isEmpty) {
      return '';
    }
    final uri = Uri.tryParse(buttonUrl);
    final segments = uri?.pathSegments ?? const <String>[];
    if (segments.isNotEmpty) {
      return segments.last;
    }
    return buttonUrl;
  }
}

class HomeLayoutContract {
  final int schemaVersion;
  final int maxSections;
  final List<String> sectionTypes;
  final Map<String, List<String>> displayModes;
  final Map<String, List<String>> sectionApiDataKeys;
  final Map<String, dynamic> sectionDefinitions;

  const HomeLayoutContract({
    this.schemaVersion = 1,
    this.maxSections = 20,
    required this.sectionTypes,
    required this.displayModes,
    this.sectionApiDataKeys = const {},
    this.sectionDefinitions = const {},
  });

  factory HomeLayoutContract.fromJson(Map<String, dynamic> json) {
    final rawDisplayModes = json['display_modes'] is Map
        ? json['display_modes'] as Map
        : const {};
    final rawDataKeys = json['section_api_data_keys'] is Map
        ? json['section_api_data_keys'] as Map
        : const {};
    final rawDefinitions = json['section_definitions'] is Map
        ? _asMap(json['section_definitions'])
        : <String, dynamic>{};
    return HomeLayoutContract(
      schemaVersion: _intValue(json['schema_version'], 1),
      maxSections: _intValue(json['max_sections'], 20),
      sectionTypes: (json['section_types'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      displayModes: rawDisplayModes.map(
        (key, value) => MapEntry(
          key.toString(),
          value is List
              ? value.map((item) => item.toString()).toList()
              : <String>[],
        ),
      ),
      sectionApiDataKeys: rawDataKeys.map(
        (key, value) => MapEntry(
          key.toString(),
          value is List
              ? value.map((item) => item.toString()).toList()
              : <String>[],
        ),
      ),
      sectionDefinitions: rawDefinitions,
    );
  }
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

int _intValue(dynamic value, int fallback) => value is num
    ? value.toInt()
    : int.tryParse(value?.toString() ?? '') ?? fallback;
