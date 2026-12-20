class BusinessProfileState {
  const BusinessProfileState({
    required this.profile,
    required this.canCreate,
    required this.businessTypes,
    this.businessTypeGroups = const [],
    required this.cities,
    this.regions = const [],
    required this.userHasBusinessProfile,
    this.userEmail,
    this.userPhone,
    this.notifyInAppDefault = true,
    this.notifyEmailDefault = true,
    this.notifyWhatsappDefault = false,
    required this.actions,
  });

  final BusinessProfile? profile;
  final bool canCreate;
  final List<BusinessOption> businessTypes;
  final List<BusinessTypeGroup> businessTypeGroups;
  final List<BusinessOption> cities;
  final List<BusinessRegionOption> regions;
  final bool? userHasBusinessProfile;
  final String? userEmail;
  final String? userPhone;
  final bool notifyInAppDefault;
  final bool notifyEmailDefault;
  final bool notifyWhatsappDefault;
  final Map<String, dynamic> actions;

  bool get canPublish =>
      _flag(actions['can_publish']) ||
      _flag(profile?.actions['can_publish']) ||
      _flag(actions['can_publish_profile']) ||
      _flag(profile?.fields['can_publish_profile']);

  factory BusinessProfileState.fromJson(Map<String, dynamic> json) {
    if (!json.containsKey('profile')) {
      throw const FormatException('Business profile response is missing');
    }
    final raw = json['profile'];
    final options = _optionalMap(json['create_options']);
    final user = _optionalMap(json['user']);
    final groups = _parseTypeGroups(options['business_type_groups']);
    var flatTypes = _options(options['business_types']);
    if (flatTypes.isEmpty && groups.isNotEmpty) {
      flatTypes = [
        for (final group in groups) ...group.children,
      ];
    }

    final parsedCities = _parseCitiesAndRegions(
      options['cities'],
      options['governorates'] ?? options['regions'],
    );

    final notifyDefaults = _optionalMap(
      options['notify_leads_defaults'] ??
          options['notification_defaults'] ??
          options['lead_notifications'],
    );

    return BusinessProfileState(
      profile: raw == null ? null : BusinessProfile.fromJson(_map(raw)),
      canCreate: _flag(
        json['can_create'] ?? _optionalMap(json['actions'])['can_create'],
      ),
      businessTypes: flatTypes,
      businessTypeGroups: groups,
      cities: parsedCities.cities,
      regions: parsedCities.regions,
      userHasBusinessProfile: user.containsKey('has_business_profile')
          ? _flag(user['has_business_profile'])
          : null,
      userEmail: _nonEmpty(user['email']),
      userPhone: _nonEmpty(user['phone']),
      notifyInAppDefault: notifyDefaults.containsKey('notify_leads_in_app')
          ? _flag(notifyDefaults['notify_leads_in_app'])
          : true,
      notifyEmailDefault: notifyDefaults.containsKey('notify_leads_email')
          ? _flag(notifyDefaults['notify_leads_email'])
          : true,
      notifyWhatsappDefault:
          notifyDefaults.containsKey('notify_leads_whatsapp')
          ? _flag(notifyDefaults['notify_leads_whatsapp'])
          : false,
      actions: _optionalMap(json['actions']),
    );
  }
}

class BusinessTypeGroup {
  const BusinessTypeGroup({
    required this.id,
    required this.name,
    this.slug,
    this.description,
    this.imageUrl,
    this.children = const [],
  });

  final String id;
  final String name;
  final String? slug;
  final String? description;
  final String? imageUrl;
  final List<BusinessOption> children;

  factory BusinessTypeGroup.fromJson(Map<String, dynamic> json) {
    final id = _value(json['id']) ?? _value(json['slug']) ?? '';
    final rawChildren =
        json['children'] ?? json['business_types'] ?? json['types'] ?? json['items'];
    return BusinessTypeGroup(
      id: id,
      name: _value(json['name'] ?? json['label'] ?? json['title']) ?? id,
      slug: _nonEmpty(json['slug']),
      description: _nonEmpty(json['description']),
      imageUrl: _nonEmpty(json['image_url'] ?? json['image']),
      children: _options(rawChildren),
    );
  }
}

class BusinessRegionOption {
  const BusinessRegionOption({
    required this.id,
    required this.name,
    this.cities = const [],
  });

  final String id;
  final String name;
  final List<BusinessOption> cities;
}

class BusinessProfile {
  const BusinessProfile({
    required this.id,
    required this.name,
    required this.status,
    this.platformContactPhone,
    required this.fields,
    required this.actions,
  });

  final String id;
  final String name;
  final String status;
  final String? platformContactPhone;
  final Map<String, dynamic> fields;
  final Map<String, dynamic> actions;

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    final id = _value(json['id']);
    if (id == null) throw const FormatException('Business ID is missing');
    return BusinessProfile(
      id: id,
      name: _value(json['name']) ?? '',
      status: _value(json['status']) ?? '',
      platformContactPhone: _nonEmpty(json['platform_contact_phone']),
      fields: json,
      actions: _optionalMap(json['actions']),
    );
  }
}

class BusinessOption {
  const BusinessOption({
    required this.id,
    required this.name,
    this.slug,
    this.description,
    this.type,
    this.imageUrl,
    this.regionId,
    this.regionName,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final String? slug;
  final String? description;
  final String? type;
  final String? imageUrl;
  final String? regionId;
  final String? regionName;
  final double? latitude;
  final double? longitude;

  factory BusinessOption.fromJson(
    Map<String, dynamic> json, {
    String? fallbackRegionId,
    String? fallbackRegionName,
  }) {
    final id = _value(json['id']);
    if (id == null) throw const FormatException('Option ID is missing');
    final regionMap = _optionalMap(json['governorate'] ?? json['region']);
    return BusinessOption(
      id: id,
      name: _value(json['name'] ?? json['label']) ?? id,
      slug: _nonEmpty(json['slug']),
      description: _nonEmpty(json['description']),
      type: _nonEmpty(json['type']),
      imageUrl: _nonEmpty(json['image_url'] ?? json['image']),
      regionId:
          _nonEmpty(json['governorate_id'] ?? json['region_id'] ?? regionMap['id']) ??
          fallbackRegionId,
      regionName:
          _nonEmpty(
            json['governorate_name'] ??
                json['region_name'] ??
                (json['governorate'] is String ? json['governorate'] : null) ??
                (json['region'] is String ? json['region'] : null) ??
                regionMap['name'],
          ) ??
          fallbackRegionName,
      latitude: _double(json['latitude'] ?? json['lat']),
      longitude: _double(json['longitude'] ?? json['lng']),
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
    this.canUploadDocuments = false,
    this.pendingReviewNotice,
  });
  final String status;
  final List<BusinessDocument> documents;
  final Map<String, dynamic> progress;
  final Map<String, dynamic> actions;
  final bool canUploadDocuments;
  final String? pendingReviewNotice;

  bool get canSubmit => _flag(progress['can_submit']);
  bool get canUpload => _flag(actions['can_upload']) || canUploadDocuments;

  factory BusinessVerification.fromJson(Map<String, dynamic> json) {
    final inner = json['verification'] is Map
        ? Map<String, dynamic>.from(json['verification'] as Map)
        : json;
    final raw =
        inner['documents'] ??
        inner['checklist'] ??
        json['documents'] ??
        json['checklist'] ??
        inner['data'] ??
        json['data'];
    final list = raw is List ? raw : const [];
    return BusinessVerification(
      status: _value(inner['status'] ?? json['status']) ?? '',
      documents: list
          .whereType<Map>()
          .map(
            (item) =>
                BusinessDocument.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      progress: _optionalMap(inner['progress'] ?? json['progress']),
      actions: _optionalMap(inner['actions'] ?? json['actions']),
      canUploadDocuments: _flag(
        inner['can_upload_documents'] ?? json['can_upload_documents'],
      ),
      pendingReviewNotice: _nonEmpty(
        inner['pending_review_notice'] ?? json['pending_review_notice'],
      ),
    );
  }
}

class BusinessDocumentFile {
  const BusinessDocumentFile({
    required this.id,
    required this.name,
    this.url,
    this.mimeType,
    this.isPdf = false,
    this.size,
  });

  final String id;
  final String name;
  final String? url;
  final String? mimeType;
  final bool isPdf;
  final int? size;

  String? get formattedSize {
    final bytes = size;
    if (bytes == null || bytes <= 0) return null;
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    final kb = (bytes / 1024).ceil();
    return '$kb KB';
  }

  factory BusinessDocumentFile.fromJson(Map<String, dynamic> json) {
    final id = _value(json['id']) ?? '';
    final mime = _nonEmpty(json['mime_type']);
    final url = _nonEmpty(json['url'] ?? json['preview_url']);
    final name =
        _nonEmpty(json['name'] ?? json['file_name']) ??
        (url != null ? Uri.tryParse(url)?.pathSegments.last : null) ??
        'document';
    final isPdf =
        _flag(json['is_pdf']) ||
        (mime?.toLowerCase().contains('pdf') == true) ||
        name.toLowerCase().endsWith('.pdf');
    final rawSize = json['size'];
    final size = rawSize is int
        ? rawSize
        : int.tryParse(rawSize?.toString() ?? '');
    return BusinessDocumentFile(
      id: id,
      name: name,
      url: url,
      mimeType: mime,
      isPdf: isPdf,
      size: size,
    );
  }
}

class BusinessDocument {
  const BusinessDocument({
    required this.slug,
    required this.label,
    required this.status,
    this.description,
    this.isRequired = false,
    this.uploaded = false,
    this.locked = false,
    this.canManage = true,
    this.canAdd = true,
    this.canReplace = true,
    this.uploadMode = 'image',
    this.uploadModeLabel,
    this.cropPreset,
    this.maxFiles = 1,
    this.maxFilesizeKb,
    this.accept,
    this.acceptsImages = true,
    this.acceptsPdf = false,
    this.requiresCrop = false,
    this.fileCount = 0,
    this.remainingSlots = 1,
    this.files = const [],
    this.previewUrl,
    this.mimeType,
    this.isPdf = false,
  });

  final String slug;
  final String label;
  final String status;
  final String? description;
  final bool isRequired;
  final bool uploaded;
  final bool locked;
  final bool canManage;
  final bool canAdd;
  final bool canReplace;
  final String uploadMode;
  final String? uploadModeLabel;
  final String? cropPreset;
  final int maxFiles;
  final int? maxFilesizeKb;
  final String? accept;
  final bool acceptsImages;
  final bool acceptsPdf;
  final bool requiresCrop;
  final int fileCount;
  final int remainingSlots;
  final List<BusinessDocumentFile> files;
  final String? previewUrl;
  final String? mimeType;
  final bool isPdf;

  bool get isMultiFile => maxFiles > 1;
  bool get isAtMaxFiles => isMultiFile && remainingSlots <= 0;
  bool get isPdfOnly => uploadMode == 'pdf' || (acceptsPdf && !acceptsImages);

  factory BusinessDocument.fromJson(Map<String, dynamic> json) {
    final typeMap = _optionalMap(json['type']);
    final slug = _value(
      json['slug'] ?? json['document_type'] ?? typeMap['slug'],
    );
    if (slug == null) throw const FormatException('Document slug is missing');

    final rawFiles = json['files'];
    final files = rawFiles is List
        ? rawFiles
              .whereType<Map>()
              .map(
                (item) => BusinessDocumentFile.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <BusinessDocumentFile>[];

    final uploadedFlag = _flag(json['uploaded']) || files.isNotEmpty;
    final rawStatus = _value(json['status'] ?? typeMap['status']);
    final status = rawStatus ?? (uploadedFlag ? 'uploaded' : 'missing');
    final isRequired = typeMap.containsKey('is_required')
        ? _flag(typeMap['is_required'])
        : _flag(json['is_required']);
    final locked = _flag(json['locked']);

    final uploadMode =
        _nonEmpty(typeMap['upload_mode'] ?? json['upload_mode'])
            ?.toLowerCase() ??
        'image';
    final maxFilesRaw = typeMap['max_files'] ?? json['max_files'];
    final parsedMaxFiles = maxFilesRaw is int
        ? maxFilesRaw
        : int.tryParse(maxFilesRaw?.toString() ?? '');
    final maxFiles = (parsedMaxFiles != null && parsedMaxFiles > 0)
        ? parsedMaxFiles
        : 1;

    final maxKbRaw = typeMap['max_filesize_kb'] ?? json['max_filesize_kb'];
    final maxFilesizeKb = maxKbRaw is int
        ? maxKbRaw
        : int.tryParse(maxKbRaw?.toString() ?? '');

    final fileCountRaw = json['file_count'];
    final parsedFileCount = fileCountRaw is int
        ? fileCountRaw
        : int.tryParse(fileCountRaw?.toString() ?? '');
    final fileCount =
        parsedFileCount ?? (files.isNotEmpty ? files.length : (uploadedFlag ? 1 : 0));

    final remainingRaw = json['remaining_slots'];
    final parsedRemaining = remainingRaw is int
        ? remainingRaw
        : int.tryParse(remainingRaw?.toString() ?? '');
    final remainingSlots =
        parsedRemaining ?? (maxFiles - fileCount).clamp(0, maxFiles);

    final canManage = json.containsKey('can_manage')
        ? _flag(json['can_manage'])
        : !locked;
    final canReplace = json.containsKey('can_replace')
        ? _flag(json['can_replace'])
        : (canManage && maxFiles <= 1);
    final canAdd = json.containsKey('can_add')
        ? _flag(json['can_add'])
        : (canManage && (maxFiles <= 1 || remainingSlots > 0));

    final acceptsImages = typeMap.containsKey('accepts_images')
        ? _flag(typeMap['accepts_images'])
        : uploadMode != 'pdf';
    final acceptsPdf = typeMap.containsKey('accepts_pdf')
        ? _flag(typeMap['accepts_pdf'])
        : (uploadMode == 'pdf' || uploadMode == 'image_or_pdf');
    final requiresCrop = typeMap.containsKey('requires_crop')
        ? _flag(typeMap['requires_crop'])
        : uploadMode == 'cropped_image';

    final previewUrl =
        _nonEmpty(json['preview_url']) ??
        (files.isNotEmpty ? files.first.url : null);
    final mimeType =
        _nonEmpty(json['mime_type']) ??
        (files.isNotEmpty ? files.first.mimeType : null);
    final isPdf =
        _flag(json['is_pdf']) ||
        (files.isNotEmpty && files.first.isPdf) ||
        (mimeType?.toLowerCase().contains('pdf') == true);

    return BusinessDocument(
      slug: slug,
      label:
          _value(
            json['label'] ??
                json['name'] ??
                typeMap['name'] ??
                typeMap['label'],
          ) ??
          slug,
      status: status,
      description: _nonEmpty(typeMap['description'] ?? json['description']),
      isRequired: isRequired,
      uploaded:
          uploadedFlag ||
          status == 'uploaded' ||
          status == 'approved' ||
          status == 'pending',
      locked: locked,
      canManage: canManage,
      canAdd: canAdd,
      canReplace: canReplace,
      uploadMode: uploadMode,
      uploadModeLabel: _nonEmpty(
        typeMap['upload_mode_label'] ?? json['upload_mode_label'],
      ),
      cropPreset: _nonEmpty(typeMap['crop_preset'] ?? json['crop_preset']),
      maxFiles: maxFiles,
      maxFilesizeKb: maxFilesizeKb,
      accept: _nonEmpty(typeMap['accept'] ?? json['accept']),
      acceptsImages: acceptsImages,
      acceptsPdf: acceptsPdf,
      requiresCrop: requiresCrop,
      fileCount: fileCount,
      remainingSlots: remainingSlots,
      files: files,
      previewUrl: previewUrl,
      mimeType: mimeType,
      isPdf: isPdf,
    );
  }
}

List<BusinessTypeGroup> _parseTypeGroups(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((item) => BusinessTypeGroup.fromJson(_map(item)))
      .toList(growable: false);
}

({List<BusinessOption> cities, List<BusinessRegionOption> regions})
_parseCitiesAndRegions(dynamic rawCities, dynamic rawRegions) {
  final regionNamesById = <String, String>{};
  final regionsOut = <BusinessRegionOption>[];

  if (rawRegions is List) {
    for (final entry in rawRegions.whereType<Map>()) {
      final map = _map(entry);
      final id = _value(map['id'] ?? map['slug'] ?? map['name']) ?? '';
      final name = _value(map['name'] ?? map['label']) ?? id;
      if (id.isNotEmpty) regionNamesById[id] = name;
      final nestedCities = map['cities'];
      if (nestedCities is List) {
        final parsed = nestedCities
            .whereType<Map>()
            .map(
              (c) => BusinessOption.fromJson(
                _map(c),
                fallbackRegionId: id,
                fallbackRegionName: name,
              ),
            )
            .toList(growable: false);
        if (parsed.isNotEmpty) {
          regionsOut.add(BusinessRegionOption(id: id, name: name, cities: parsed));
        }
      }
    }
  }

  final citiesOut = <BusinessOption>[];
  if (rawCities is Map) {
    for (final entry in rawCities.entries) {
      final regKey = entry.key.toString();
      final regName = regionNamesById[regKey] ?? regKey;
      final list = entry.value is List ? entry.value as List : const [];
      final groupCities = list
          .whereType<Map>()
          .map(
            (c) => BusinessOption.fromJson(
              _map(c),
              fallbackRegionId: regKey,
              fallbackRegionName: regName,
            ),
          )
          .toList(growable: false);
      citiesOut.addAll(groupCities);
      if (groupCities.isNotEmpty &&
          !regionsOut.any((r) => r.id == regKey || r.name == regName)) {
        regionsOut.add(
          BusinessRegionOption(id: regKey, name: regName, cities: groupCities),
        );
      }
    }
  } else if (rawCities is List) {
    for (final item in rawCities.whereType<Map>()) {
      final option = BusinessOption.fromJson(_map(item));
      final resolvedRegionName =
          option.regionName ??
          (option.regionId != null ? regionNamesById[option.regionId!] : null);
      citiesOut.add(
        resolvedRegionName == option.regionName
            ? option
            : BusinessOption(
                id: option.id,
                name: option.name,
                slug: option.slug,
                description: option.description,
                type: option.type,
                imageUrl: option.imageUrl,
                regionId: option.regionId,
                regionName: resolvedRegionName,
                latitude: option.latitude,
                longitude: option.longitude,
              ),
      );
    }
  } else if (regionsOut.isNotEmpty) {
    for (final reg in regionsOut) {
      citiesOut.addAll(reg.cities);
    }
  }

  if (regionsOut.isEmpty && citiesOut.any((c) => c.regionName != null)) {
    final grouped = <String, List<BusinessOption>>{};
    for (final city in citiesOut) {
      final key = city.regionName ?? city.regionId ?? '';
      if (key.isEmpty) continue;
      grouped.putIfAbsent(key, () => []).add(city);
    }
    for (final entry in grouped.entries) {
      regionsOut.add(
        BusinessRegionOption(
          id: entry.value.first.regionId ?? entry.key,
          name: entry.key,
          cities: entry.value,
        ),
      );
    }
  }

  return (cities: citiesOut, regions: regionsOut);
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
String? _nonEmpty(dynamic raw) {
  final text = raw?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

bool _flag(dynamic raw) =>
    raw == true || raw == 1 || raw == '1' || raw == 'true';
double? _double(dynamic raw) =>
    raw is num ? raw.toDouble() : double.tryParse(raw?.toString() ?? '');
