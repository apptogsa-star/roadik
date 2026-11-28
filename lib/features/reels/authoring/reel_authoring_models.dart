enum ReelContentKind { general, commercial, service }

enum ReelMediaType { photos, video }

class ReelCatalogOption {
  const ReelCatalogOption({
    required this.id,
    required this.label,
    this.slug,
    this.bodyType,
    this.yearRange,
    this.startYear,
    this.endYear,
    this.summary,
    this.engine,
    this.transmission,
    this.transmissionLabel,
  });

  final Object id;
  final String label;
  final String? slug;
  final String? bodyType;
  final String? yearRange;
  final int? startYear;
  final int? endYear;
  final String? summary;
  final String? engine;
  final String? transmission;
  final String? transmissionLabel;

  factory ReelCatalogOption.fromJson(Map<String, dynamic> json) {
    final id = json['id'] ?? json['value'] ?? json['year'];
    if (id is! String && id is! num) {
      throw const FormatException('Vehicle option ID is missing');
    }
    return ReelCatalogOption(
      id: id,
      label: (json['name'] ?? json['label'] ?? json['title'] ?? id).toString(),
      slug: _optionalString(json['slug']),
      bodyType: _optionalString(json['body_type']),
      yearRange: _optionalString(json['year_range']),
      startYear: _optionalInt(json['start_year']),
      endYear: _optionalInt(json['end_year']),
      summary: _optionalString(json['summary']),
      engine: _optionalString(json['engine']),
      transmission: _optionalString(json['transmission']),
      transmissionLabel: _optionalString(json['transmission_label']),
    );
  }
}

class ReelDraftInput {
  const ReelDraftInput({
    required this.kind,
    required this.mediaType,
    this.caption = '',
    this.photoTokens = const [],
    this.videoToken,
    this.categoryId,
    this.makeId,
    this.modelId,
    this.generationId,
    this.trimId,
    this.year,
    this.mileageBand,
    this.price,
  });

  final ReelContentKind kind;
  final ReelMediaType mediaType;
  final String caption;
  final List<String> photoTokens;
  final String? videoToken;
  final Object? categoryId;
  final Object? makeId;
  final Object? modelId;
  final Object? generationId;
  final Object? trimId;
  final Object? year;
  final String? mileageBand;
  final String? price;

  Map<String, dynamic> toJson() {
    if (mediaType == ReelMediaType.photos &&
        (photoTokens.isEmpty || videoToken != null)) {
      throw ArgumentError('Photo reels require photos only');
    }
    if (mediaType == ReelMediaType.video &&
        (videoToken == null || photoTokens.isNotEmpty)) {
      throw ArgumentError('Video reels require one video only');
    }
    if (kind == ReelContentKind.service &&
        (categoryId == null ||
            makeId != null ||
            modelId != null ||
            generationId != null ||
            trimId != null ||
            year != null ||
            mileageBand != null ||
            price != null)) {
      throw ArgumentError(
        'Service reels require a category without vehicle fields',
      );
    }
    if (kind == ReelContentKind.general &&
        (categoryId != null ||
            makeId != null ||
            modelId != null ||
            generationId != null ||
            trimId != null ||
            year != null ||
            mileageBand != null ||
            price != null)) {
      throw ArgumentError('General reels cannot include listing fields');
    }
    if (kind == ReelContentKind.commercial &&
        categoryId == null &&
        makeId == null) {
      throw ArgumentError('Vehicle reels require a category or make');
    }

    return {
      'media_type': mediaType.name,
      if (mediaType == ReelMediaType.photos) 'photo_media_tokens': photoTokens,
      if (mediaType == ReelMediaType.video) 'video_media_token': videoToken,
      'caption': caption.trim(),
      if (categoryId != null) 'category_id': categoryId,
      if (makeId != null) 'vehicle_make_id': makeId,
      if (modelId != null) 'vehicle_model_id': modelId,
      if (generationId != null) 'vehicle_generation_id': generationId,
      if (trimId != null) 'vehicle_trim_id': trimId,
      if (year != null) 'year': year,
      if (mileageBand != null) 'mileage_band': mileageBand,
      if (price != null && price!.trim().isNotEmpty) 'price': price!.trim(),
    };
  }
}

class ManagedReel {
  const ManagedReel({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;

  Map<String, dynamic> get actions => _optionalMap(data['actions']);
  bool get canPublish => actions['can_publish'] == true;
  bool get canEdit => actions['can_edit'] == true;
  bool get canDelete => actions['can_delete'] == true;

  factory ManagedReel.fromData(dynamic data) {
    final body = _requiredMap(data);
    final reel = _requiredMap(body['reel'] is Map ? body['reel'] : body);
    final id = reel['id'] ?? reel['slug'];
    if (id == null || id.toString().trim().isEmpty) {
      throw const FormatException('Reel ID is missing');
    }
    return ManagedReel(id: id.toString(), data: reel);
  }
}

Map<String, dynamic> _requiredMap(dynamic data) {
  if (data is Map) return Map<String, dynamic>.from(data);
  throw const FormatException('Invalid reel response');
}

Map<String, dynamic> _optionalMap(dynamic data) =>
    data is Map ? Map<String, dynamic>.from(data) : const {};

String? _optionalString(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int? _optionalInt(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '');
