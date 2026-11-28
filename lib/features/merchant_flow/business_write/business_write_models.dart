class BusinessProfileState {
  const BusinessProfileState({
    required this.profile,
    required this.canCreate,
    required this.businessTypes,
    required this.cities,
    required this.userHasBusinessProfile,
    required this.actions,
  });

  final BusinessProfile? profile;
  final bool canCreate;
  final List<BusinessOption> businessTypes;
  final List<BusinessOption> cities;
  final bool? userHasBusinessProfile;
  final Map<String, dynamic> actions;

  bool get canPublish =>
      _flag(actions['can_publish']) || _flag(profile?.actions['can_publish']);

  factory BusinessProfileState.fromJson(Map<String, dynamic> json) {
    if (!json.containsKey('profile')) {
      throw const FormatException('Business profile response is missing');
    }
    final raw = json['profile'];
    final options = _optionalMap(json['create_options']);
    final user = _optionalMap(json['user']);
    return BusinessProfileState(
      profile: raw == null ? null : BusinessProfile.fromJson(_map(raw)),
      canCreate: _flag(
        json['can_create'] ?? _optionalMap(json['actions'])['can_create'],
      ),
      businessTypes: _options(options['business_types']),
      cities: _options(options['cities']),
      userHasBusinessProfile: user.containsKey('has_business_profile')
          ? _flag(user['has_business_profile'])
          : null,
      actions: _optionalMap(json['actions']),
    );
  }
}

class BusinessProfile {
  const BusinessProfile({
    required this.id,
    required this.name,
    required this.status,
    required this.fields,
    required this.actions,
  });

  final String id;
  final String name;
  final String status;
  final Map<String, dynamic> fields;
  final Map<String, dynamic> actions;

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    final id = _value(json['id']);
    if (id == null) throw const FormatException('Business ID is missing');
    return BusinessProfile(
      id: id,
      name: _value(json['name']) ?? '',
      status: _value(json['status']) ?? '',
      fields: json,
      actions: _optionalMap(json['actions']),
    );
  }
}

class BusinessOption {
  const BusinessOption({required this.id, required this.name});
  final String id;
  final String name;

  factory BusinessOption.fromJson(Map<String, dynamic> json) {
    final id = _value(json['id']);
    if (id == null) throw const FormatException('Option ID is missing');
    return BusinessOption(
      id: id,
      name: _value(json['name'] ?? json['label']) ?? id,
    );
  }
}

class BusinessBranchList {
  const BusinessBranchList({required this.branches, required this.cities});
  final List<BusinessBranch> branches;
  final List<BusinessOption> cities;

  factory BusinessBranchList.fromJson(Map<String, dynamic> json) {
    final raw = json['branches'];
    if (raw is! List) throw const FormatException('Branch list is missing');
    return BusinessBranchList(
      branches: raw.map((item) => BusinessBranch.fromJson(_map(item))).toList(),
      cities: _options(json['cities']),
    );
  }
}

class BusinessBranch {
  const BusinessBranch({
    required this.id,
    required this.name,
    required this.cityId,
    required this.isPrimary,
    required this.fields,
  });
  final String id;
  final String name;
  final String? cityId;
  final bool isPrimary;
  final Map<String, dynamic> fields;

  factory BusinessBranch.fromResponse(Map<String, dynamic> json) =>
      BusinessBranch.fromJson(_map(json['branch'] ?? json));

  factory BusinessBranch.fromJson(Map<String, dynamic> json) {
    final id = _value(json['id']);
    if (id == null) throw const FormatException('Branch ID is missing');
    return BusinessBranch(
      id: id,
      name: _value(json['name']) ?? '',
      cityId: _value(json['city_id'] ?? _optionalMap(json['city'])['id']),
      isPrimary: _flag(json['is_primary']),
      fields: json,
    );
  }
}

class BusinessGeocode {
  const BusinessGeocode({
    this.latitude,
    this.longitude,
    this.suggestions = const [],
  });
  final double? latitude;
  final double? longitude;
  final List<BusinessGeocodeSuggestion> suggestions;

  factory BusinessGeocode.fromJson(Map<String, dynamic> json) {
    final suggestions = json['suggestions'];
    if (suggestions != null && suggestions is! List) {
      throw const FormatException('Geocode suggestions are invalid');
    }
    return BusinessGeocode(
      latitude: _double(json['latitude']),
      longitude: _double(json['longitude']),
      suggestions: suggestions is List
          ? suggestions
                .map((item) => BusinessGeocodeSuggestion.fromJson(_map(item)))
                .toList()
          : const [],
    );
  }
}

class BusinessGeocodeSuggestion {
  const BusinessGeocodeSuggestion({
    required this.label,
    this.latitude,
    this.longitude,
  });
  final String label;
  final double? latitude;
  final double? longitude;

  factory BusinessGeocodeSuggestion.fromJson(Map<String, dynamic> json) =>
      BusinessGeocodeSuggestion(
        label:
            _value(json['label'] ?? json['name'] ?? json['place_name']) ?? '',
        latitude: _double(json['latitude']),
        longitude: _double(json['longitude']),
      );
}

class BusinessVerification {
  const BusinessVerification({
    required this.status,
    required this.documents,
    required this.progress,
    required this.actions,
  });
  final String status;
  final List<BusinessDocument> documents;
  final Map<String, dynamic> progress;
  final Map<String, dynamic> actions;

  bool get canSubmit => _flag(progress['can_submit']);
  bool get canUpload => _flag(actions['can_upload']);

  factory BusinessVerification.fromJson(Map<String, dynamic> json) {
    final raw = json['documents'] ?? json['checklist'] ?? json['data'];
    final list = raw is List ? raw : const [];
    return BusinessVerification(
      status: _value(json['status']) ?? '',
      documents: list
          .whereType<Map>()
          .map(
            (item) =>
                BusinessDocument.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      progress: _optionalMap(json['progress']),
      actions: _optionalMap(json['actions']),
    );
  }
}

class BusinessDocument {
  const BusinessDocument({
    required this.slug,
    required this.label,
    required this.status,
  });
  final String slug;
  final String label;
  final String status;

  factory BusinessDocument.fromJson(Map<String, dynamic> json) {
    final slug = _value(json['slug'] ?? json['document_type']);
    if (slug == null) throw const FormatException('Document slug is missing');
    return BusinessDocument(
      slug: slug,
      label: _value(json['label'] ?? json['name']) ?? slug,
      status: _value(json['status']) ?? '',
    );
  }
}

Map<String, dynamic> _map(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  throw const FormatException('Invalid business response');
}

Map<String, dynamic> _optionalMap(dynamic raw) =>
    raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

List<BusinessOption> _options(dynamic raw) {
  if (raw == null) return const [];
  if (raw is! List) throw const FormatException('Invalid business options');
  return raw.map((item) => BusinessOption.fromJson(_map(item))).toList();
}

String? _value(dynamic raw) => raw?.toString();
bool _flag(dynamic raw) =>
    raw == true || raw == 1 || raw == '1' || raw == 'true';
double? _double(dynamic raw) =>
    raw is num ? raw.toDouble() : double.tryParse(raw?.toString() ?? '');
