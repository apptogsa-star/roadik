import 'dart:convert';
import 'dart:io';

import 'package:roadik/config/shared_preference/shared_preference.dart';

class BusinessCreateDraft {
  const BusinessCreateDraft({
    required this.owner,
    required this.step,
    this.selectedGroupId,
    this.selectedTypeId,
    this.tagline = '',
    this.name = '',
    this.description = '',
    this.selectedRegionId,
    this.selectedCityId,
    this.address = '',
    this.phone = '',
    this.whatsapp = '',
    this.platformContactPhone = '',
    this.latitude,
    this.longitude,
    this.pinManuallySet = false,
    this.notifyInApp,
    this.notifyEmail,
    this.notifyWhatsapp,
    this.logoPath,
    this.coverPath,
  });

  final String owner;
  final int step;
  final String? selectedGroupId;
  final String? selectedTypeId;
  final String tagline;
  final String name;
  final String description;
  final String? selectedRegionId;
  final String? selectedCityId;
  final String address;
  final String phone;
  final String whatsapp;
  final String platformContactPhone;
  final double? latitude;
  final double? longitude;
  final bool pinManuallySet;
  final bool? notifyInApp;
  final bool? notifyEmail;
  final bool? notifyWhatsapp;
  final String? logoPath;
  final String? coverPath;

  bool get hasMeaningfulContent =>
      step > 0 ||
      (selectedGroupId?.isNotEmpty ?? false) ||
      (selectedTypeId?.isNotEmpty ?? false) ||
      tagline.trim().isNotEmpty ||
      name.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      (selectedRegionId?.isNotEmpty ?? false) ||
      (selectedCityId?.isNotEmpty ?? false) ||
      address.trim().isNotEmpty ||
      phone.trim().isNotEmpty ||
      whatsapp.trim().isNotEmpty ||
      platformContactPhone.trim().isNotEmpty ||
      latitude != null ||
      longitude != null ||
      (logoPath?.isNotEmpty ?? false) ||
      (coverPath?.isNotEmpty ?? false);

  Map<String, dynamic> toJson() => {
    'owner': owner,
    'step': step,
    'selected_group_id': selectedGroupId,
    'selected_type_id': selectedTypeId,
    'tagline': tagline,
    'name': name,
    'description': description,
    'selected_region_id': selectedRegionId,
    'selected_city_id': selectedCityId,
    'address': address,
    'phone': phone,
    'whatsapp': whatsapp,
    'platform_contact_phone': platformContactPhone,
    'latitude': latitude,
    'longitude': longitude,
    'pin_manually_set': pinManuallySet,
    'notify_in_app': notifyInApp,
    'notify_email': notifyEmail,
    'notify_whatsapp': notifyWhatsapp,
    'logo_path': logoPath,
    'cover_path': coverPath,
  };

  static BusinessCreateDraft? fromJson(Map<String, dynamic> json) {
    String? nonEmpty(dynamic v) {
      final s = v?.toString().trim();
      return s == null || s.isEmpty ? null : s;
    }

    double? parseDouble(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');

    String? existingFile(dynamic v) {
      final p = nonEmpty(v);
      if (p == null) return null;
      try {
        return File(p).existsSync() ? p : null;
      } catch (_) {
        return null;
      }
    }

    final rawStep = json['step'];
    final step = rawStep is int
        ? rawStep
        : int.tryParse(rawStep?.toString() ?? '') ?? 0;

    return BusinessCreateDraft(
      owner: json['owner']?.toString().trim().toLowerCase() ?? '',
      step: step.clamp(0, 3),
      selectedGroupId: nonEmpty(json['selected_group_id']),
      selectedTypeId: nonEmpty(json['selected_type_id']),
      tagline: json['tagline']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      selectedRegionId: nonEmpty(json['selected_region_id']),
      selectedCityId: nonEmpty(json['selected_city_id']),
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      whatsapp: json['whatsapp']?.toString() ?? '',
      platformContactPhone: json['platform_contact_phone']?.toString() ?? '',
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      pinManuallySet: json['pin_manually_set'] == true,
      notifyInApp: json['notify_in_app'] is bool
          ? json['notify_in_app'] as bool
          : null,
      notifyEmail: json['notify_email'] is bool
          ? json['notify_email'] as bool
          : null,
      notifyWhatsapp: json['notify_whatsapp'] is bool
          ? json['notify_whatsapp'] as bool
          : null,
      logoPath: existingFile(json['logo_path']),
      coverPath: existingFile(json['cover_path']),
    );
  }
}

class BusinessCreateDraftStore {
  const BusinessCreateDraftStore._();

  static const String _storageKey = 'business_create_draft_v1';

  static BusinessCreateDraft? load({required String owner}) {
    final raw = AppPreferences().getString(_storageKey);
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final draft = BusinessCreateDraft.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      if (draft == null || !draft.hasMeaningfulContent) return null;
      final normalizedOwner = owner.trim().toLowerCase();
      if (draft.owner.isNotEmpty &&
          normalizedOwner.isNotEmpty &&
          draft.owner != normalizedOwner) {
        return null;
      }
      return draft;
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(BusinessCreateDraft draft) async {
    if (!draft.hasMeaningfulContent) {
      await clear();
      return;
    }
    await AppPreferences().setString(_storageKey, jsonEncode(draft.toJson()));
  }

  static Future<void> clear() async {
    await AppPreferences().remove(_storageKey);
  }
}
