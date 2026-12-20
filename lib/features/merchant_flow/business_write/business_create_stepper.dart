import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/location/presentation/location_permission_prompt.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_state.dart';
import 'package:roadik/features/map/data/map_filter_locations_asset.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';

import 'business_brand_image_cropper.dart';
import 'business_create_draft_store.dart';
import 'business_create_step_brand_review.dart';
import 'business_create_step_details.dart';
import 'business_create_step_location_contact.dart';
import 'business_create_step_type.dart';
import 'business_write_api.dart';
import 'business_write_error_widgets.dart';

class BusinessCreateStepper extends StatefulWidget {
  const BusinessCreateStepper({
    super.key,
    required this.api,
    required this.state,
    required this.onSaved,
    this.onScrollToTop,
  });

  final BusinessWriteApi api;
  final BusinessProfileState state;
  final Future<void> Function() onSaved;
  final VoidCallback? onScrollToTop;

  @override
  State<BusinessCreateStepper> createState() => _BusinessCreateStepperState();
}

class _BusinessCreateStepperState extends State<BusinessCreateStepper> {
  static const int _totalSteps = 4;
  static const int _maxLogoBytes = 5 * 1024 * 1024;
  static const int _maxCoverBytes = 8 * 1024 * 1024;

  int _step = 0; // 0..3

  // Step 1
  String? _selectedGroupId;
  String? _selectedTypeId;
  late final TextEditingController _taglineController = TextEditingController();

  // Step 2
  late final TextEditingController _nameController = TextEditingController();
  late final TextEditingController _descriptionController =
      TextEditingController();

  // Step 3
  List<BusinessRegionOption> _regions = const [];
  String? _selectedRegionId;
  String? _selectedCityId;
  late final TextEditingController _addressController = TextEditingController();
  late final TextEditingController _placeSearchController =
      TextEditingController();
  late final TextEditingController _phoneController = TextEditingController();
  late final TextEditingController _whatsappController =
      TextEditingController();
  double? _latitude;
  double? _longitude;
  bool _pinManuallySet = false;
  bool _geocoding = false;
  String? _geocodeStatus;
  List<BusinessGeocodeSuggestion> _suggestions = const [];
  Timer? _searchDebounce;
  int _searchSeq = 0;

  late bool _notifyInApp = widget.state.notifyInAppDefault;
  late bool _notifyEmail = widget.state.notifyEmailDefault;
  late bool _notifyWhatsapp = widget.state.notifyWhatsappDefault;

  // Step 4
  String? _logoPath;
  String? _coverPath;

  bool _submitting = false;
  String? _stepError;
  Timer? _draftSaveDebounce;
  bool _restoredFromDraft = false;
  bool _submittedSuccessfully = false;
  bool _suppressDraftSave = false;

  String? get _userEmail {
    if (widget.state.userEmail != null && widget.state.userEmail!.isNotEmpty) {
      return widget.state.userEmail;
    }
    try {
      final profState = context.read<ProfileCubit>().state;
      if (profState is ProfileLoaded) {
        final email = profState.user.email.trim();
        if (email.isNotEmpty) return email;
      }
    } catch (_) {}
    try {
      final authState = context.read<AuthCubit>().state;
      if (authState is Authenticated) {
        final email = authState.user.email.trim();
        if (email.isNotEmpty) return email;
      }
    } catch (_) {}
    if (AppPreferences().isLoggedIn) {
      final cached = AppPreferences().email?.trim();
      if (cached != null && cached.isNotEmpty) return cached;
    }
    return null;
  }

  String? get _userPhone {
    if (widget.state.userPhone != null && widget.state.userPhone!.isNotEmpty) {
      return widget.state.userPhone;
    }
    try {
      final profState = context.read<ProfileCubit>().state;
      if (profState is ProfileLoaded) {
        final phone = profState.user.phone.trim();
        if (phone.isNotEmpty) return phone;
      }
    } catch (_) {}
    try {
      final authState = context.read<AuthCubit>().state;
      if (authState is Authenticated) {
        final phone = authState.user.phone.trim();
        if (phone.isNotEmpty) return phone;
      }
    } catch (_) {}
    if (AppPreferences().isLoggedIn) {
      final cached = AppPreferences().phone?.trim();
      if (cached != null && cached.isNotEmpty) return cached;
    }
    return null;
  }

  bool get _hasAccountPhone => _userPhone != null;

  String get _draftOwnerKey =>
      (widget.state.userEmail ??
              AppPreferences().email ??
              widget.state.userPhone ??
              AppPreferences().phone ??
              '')
          .trim()
          .toLowerCase();

  List<TextEditingController> get _draftControllers => [
    _taglineController,
    _nameController,
    _descriptionController,
    _addressController,
    _phoneController,
    _whatsappController,
  ];

  BusinessCreateDraft _buildDraftSnapshot() => BusinessCreateDraft(
    owner: _draftOwnerKey,
    step: _step,
    selectedGroupId: _selectedGroupId,
    selectedTypeId: _selectedTypeId,
    tagline: _taglineController.text,
    name: _nameController.text,
    description: _descriptionController.text,
    selectedRegionId: _selectedRegionId,
    selectedCityId: _selectedCityId,
    address: _addressController.text,
    phone: _phoneController.text,
    whatsapp: _whatsappController.text,
    latitude: _latitude,
    longitude: _longitude,
    pinManuallySet: _pinManuallySet,
    notifyInApp: _notifyInApp,
    notifyEmail: _notifyEmail,
    notifyWhatsapp: _notifyWhatsapp,
    logoPath: _logoPath,
    coverPath: _coverPath,
  );

  void _saveDraftNow() {
    if (_suppressDraftSave || _submittedSuccessfully) return;
    _draftSaveDebounce?.cancel();
    unawaited(BusinessCreateDraftStore.save(_buildDraftSnapshot()));
  }

  void _scheduleDraftSave() {
    if (_suppressDraftSave || _submittedSuccessfully) return;
    _draftSaveDebounce?.cancel();
    _draftSaveDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted || _suppressDraftSave || _submittedSuccessfully) return;
      unawaited(BusinessCreateDraftStore.save(_buildDraftSnapshot()));
    });
  }

  void _restoreDraft() {
    final draft = BusinessCreateDraftStore.load(owner: _draftOwnerKey);
    if (draft == null) return;

    _suppressDraftSave = true;
    try {
      // Validate saved group/type against currently available backend options.
      String? validGroupId;
      String? validTypeId;
      if (widget.state.businessTypeGroups.isNotEmpty) {
        for (final group in widget.state.businessTypeGroups) {
          if (draft.selectedGroupId == group.id) {
            validGroupId = group.id;
          }
          if (draft.selectedTypeId != null &&
              group.children.any((c) => c.id == draft.selectedTypeId)) {
            validGroupId = group.id;
            validTypeId = draft.selectedTypeId;
          }
        }
      } else if (draft.selectedTypeId != null &&
          widget.state.businessTypes.any((t) => t.id == draft.selectedTypeId)) {
        validTypeId = draft.selectedTypeId;
      }

      String? validCityId;
      if (draft.selectedCityId != null &&
          widget.state.cities.any((c) => c.id == draft.selectedCityId)) {
        validCityId = draft.selectedCityId;
      }
      String? validRegionId = draft.selectedRegionId;
      if (_regions.isNotEmpty) {
        if (validRegionId != null &&
            !_regions.any((r) => r.id == validRegionId)) {
          validRegionId = null;
        }
        if (validRegionId == null && validCityId != null) {
          for (final r in _regions) {
            if (r.cities.any((c) => c.id == validCityId)) {
              validRegionId = r.id;
              break;
            }
          }
        }
      }

      _selectedGroupId = validGroupId;
      _selectedTypeId = validTypeId;
      _taglineController.text = draft.tagline;
      _nameController.text = draft.name;
      _descriptionController.text = draft.description;
      _selectedRegionId = validRegionId;
      _selectedCityId = validCityId;
      _addressController.text = draft.address;
      _phoneController.text = draft.phone;
      _whatsappController.text = draft.whatsapp;
      _latitude = draft.latitude;
      _longitude = draft.longitude;
      _pinManuallySet = draft.pinManuallySet;
      if (draft.notifyInApp != null) _notifyInApp = draft.notifyInApp!;
      if (draft.notifyEmail != null) _notifyEmail = draft.notifyEmail!;
      if (draft.notifyWhatsapp != null) _notifyWhatsapp = draft.notifyWhatsapp!;
      _logoPath = draft.logoPath;
      _coverPath = draft.coverPath;

      // Clamp restored step so user never lands past an incomplete prerequisite.
      var restoredStep = draft.step.clamp(0, _totalSteps - 1);
      if (restoredStep >= 1 && _selectedTypeId == null) {
        restoredStep = 0;
      } else if (restoredStep >= 2 && _nameController.text.trim().isEmpty) {
        restoredStep = 1;
      } else if (restoredStep >= 3 &&
          (_selectedCityId == null ||
              (_phoneController.text.trim().isEmpty &&
                  _whatsappController.text.trim().isEmpty))) {
        restoredStep = 2;
      }
      _step = restoredStep;
      _restoredFromDraft = true;
    } finally {
      _suppressDraftSave = false;
    }
  }

  void _resetDraft() {
    _draftSaveDebounce?.cancel();
    _suppressDraftSave = true;
    setState(() {
      _step = 0;
      _stepError = null;
      _selectedGroupId = null;
      _selectedTypeId = null;
      _taglineController.clear();
      _nameController.clear();
      _descriptionController.clear();
      _selectedRegionId = null;
      _selectedCityId = null;
      _addressController.clear();
      _placeSearchController.clear();
      _phoneController.clear();
      _whatsappController.clear();
      _latitude = null;
      _longitude = null;
      _pinManuallySet = false;
      _geocodeStatus = null;
      _suggestions = const [];
      _notifyInApp = widget.state.notifyInAppDefault;
      _notifyEmail = widget.state.notifyEmailDefault;
      _notifyWhatsapp = widget.state.notifyWhatsappDefault;
      _logoPath = null;
      _coverPath = null;
      _restoredFromDraft = false;
    });
    _suppressDraftSave = false;
    unawaited(BusinessCreateDraftStore.clear());
    widget.onScrollToTop?.call();
  }

  @override
  void initState() {
    super.initState();
    _regions = widget.state.regions;
    _restoreDraft();
    for (final c in _draftControllers) {
      c.addListener(_scheduleDraftSave);
    }
    if (_regions.isEmpty && widget.state.cities.isNotEmpty) {
      unawaited(_hydrateRegionsFromAsset());
    }
  }

  @override
  void didUpdateWidget(covariant BusinessCreateStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.regions != widget.state.regions &&
        widget.state.regions.isNotEmpty) {
      setState(() => _regions = widget.state.regions);
    }
  }

  Future<void> _hydrateRegionsFromAsset() async {
    try {
      final catalog = await MapFilterLocationsAsset.load();
      if (!mounted) return;
      final bySlug = <String, BusinessOption>{};
      final byName = <String, BusinessOption>{};
      for (final c in widget.state.cities) {
        if (c.slug != null && c.slug!.isNotEmpty) {
          bySlug[c.slug!.toLowerCase()] = c;
        }
        byName[c.name.trim().toLowerCase()] = c;
      }

      final mappedIds = <String>{};
      final nextRegions = <BusinessRegionOption>[];
      for (final reg in catalog.regions) {
        final matchedCities = <BusinessOption>[];
        for (final assetCity in reg.cities) {
          final match =
              bySlug[assetCity.slug.toLowerCase()] ??
              byName[assetCity.name.trim().toLowerCase()];
          if (match != null && mappedIds.add(match.id)) {
            matchedCities.add(match);
          }
        }
        if (matchedCities.isNotEmpty) {
          nextRegions.add(
            BusinessRegionOption(
              id: reg.name,
              name: reg.name,
              cities: matchedCities,
            ),
          );
        }
      }
      if (nextRegions.isEmpty) return;
      final remaining = widget.state.cities
          .where((c) => !mappedIds.contains(c.id))
          .toList(growable: false);
      if (remaining.isNotEmpty) {
        final isAr = Localizations.localeOf(context).languageCode == 'ar';
        nextRegions.add(
          BusinessRegionOption(
            id: '_other',
            name: isAr ? 'مناطق أخرى' : 'Other areas',
            cities: remaining,
          ),
        );
      }
      setState(() {
        _regions = nextRegions;
        if (_selectedCityId != null && _selectedRegionId == null) {
          for (final r in nextRegions) {
            if (r.cities.any((c) => c.id == _selectedCityId)) {
              _selectedRegionId = r.id;
              break;
            }
          }
        }
      });
    } catch (_) {
      // If local asset is unavailable, flat district selection remains intact.
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _draftSaveDebounce?.cancel();
    if (!_submittedSuccessfully) {
      unawaited(BusinessCreateDraftStore.save(_buildDraftSnapshot()));
    }
    for (final c in _draftControllers) {
      c.removeListener(_scheduleDraftSave);
    }
    _taglineController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _placeSearchController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  List<BusinessOption> get _citiesForSelectedRegion {
    if (_regions.isEmpty) return widget.state.cities;
    final region = _regions.cast<BusinessRegionOption?>().firstWhere(
      (r) => r?.id == _selectedRegionId,
      orElse: () => null,
    );
    return region?.cities ?? const [];
  }

  String get _selectedTypeName {
    for (final group in widget.state.businessTypeGroups) {
      for (final child in group.children) {
        if (child.id == _selectedTypeId) return child.name;
      }
    }
    for (final type in widget.state.businessTypes) {
      if (type.id == _selectedTypeId) return type.name;
    }
    return '';
  }

  String get _locationSummaryLabel {
    final regionName = _regions
        .cast<BusinessRegionOption?>()
        .firstWhere((r) => r?.id == _selectedRegionId, orElse: () => null)
        ?.name;
    final cityName = widget.state.cities
        .cast<BusinessOption?>()
        .firstWhere((c) => c?.id == _selectedCityId, orElse: () => null)
        ?.name;
    if (regionName != null && cityName != null && regionName != cityName) {
      return '$regionName · $cityName';
    }
    return cityName ?? regionName ?? '';
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    final seq = ++_searchSeq;
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      if (_suggestions.isNotEmpty) setState(() => _suggestions = const []);
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final res = await widget.api.geocode(
          trimmed,
          cityId: _selectedCityId,
          suggest: true,
        );
        if (mounted &&
            seq == _searchSeq &&
            _placeSearchController.text.trim().length >= 2) {
          setState(() => _suggestions = res.suggestions);
        }
      } catch (_) {}
    });
  }

  Future<void> _centerMapOnCity(BusinessOption city) async {
    try {
      final query = city.regionName != null && city.regionName!.isNotEmpty
          ? '${city.name}, ${city.regionName}'
          : city.name;
      final res = await widget.api.geocode(
        query,
        cityId: city.id,
        suggest: false,
      );
      if (!mounted || _pinManuallySet || _selectedCityId != city.id) return;
      if (res.latitude != null && res.longitude != null) {
        setState(() {
          _latitude = res.latitude;
          _longitude = res.longitude;
        });
      }
    } catch (_) {
      // Silently ignore geocode throttling or offline state during city selection.
    }
  }

  Future<void> _geocodeQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    setState(() {
      _geocoding = true;
      _geocodeStatus = isAr
          ? 'جارٍ تحديد العنوان على الخريطة...'
          : 'Locating address on map...';
      _suggestions = const [];
    });
    try {
      final res = await widget.api.geocode(
        trimmed,
        cityId: _selectedCityId,
        suggest: false,
      );
      if (!mounted) return;
      if (res.latitude != null && res.longitude != null) {
        setState(() {
          _latitude = res.latitude;
          _longitude = res.longitude;
          _pinManuallySet = true;
          _geocodeStatus = isAr
              ? 'تم تحديد العنوان. اضبط الدبوس إذا احتاج الموقع لتعديل بسيط.'
              : 'Address pinned. Adjust the pin if needed.';
        });
        _saveDraftNow();
      } else {
        setState(() {
          _geocodeStatus = isAr
              ? 'تعذر العثور على إحداثيات لهذا العنوان.'
              : 'No coordinates found for this address.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _geocodeStatus = businessErrorText(error, context: context),
        );
      }
    } finally {
      if (mounted) setState(() => _geocoding = false);
    }
  }

  Future<void> _useMyLocation() async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    setState(() {
      _geocoding = true;
      _geocodeStatus = isAr
          ? 'جارٍ تحديد موقعك الحالي...'
          : 'Getting your current location...';
    });
    try {
      final access = await LocationPermissionPrompt.request(
        context,
        request: LocationRequest.userRefresh,
      );
      if (!mounted) return;
      final loc = access.location;
      if (access.status == LocationAccessStatus.available &&
          loc != null &&
          loc.isValid) {
        setState(() {
          _latitude = loc.latitude;
          _longitude = loc.longitude;
          _pinManuallySet = true;
          _geocodeStatus = isAr
              ? 'تم تحديد موقعك على الخريطة.'
              : 'Your location has been pinned.';
        });
        _saveDraftNow();
      } else {
        setState(() {
          _geocodeStatus = isAr
              ? 'تعذر الوصول لموقعك، يمكنك وضع الدبوس يدويًا على الخريطة.'
              : 'Could not read your location; set the pin manually.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _geocodeStatus = isAr
              ? 'تعذر تحديد الموقع الحالي.'
              : 'Unable to determine current location.';
        });
      }
    } finally {
      if (mounted) setState(() => _geocoding = false);
    }
  }

  Future<void> _pickBrandImage({required bool isLogo}) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    String? croppedPath;
    try {
      croppedPath = await BusinessBrandImageCropper.pickAndCrop(
        context,
        isLogo: isLogo,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stepError = isAr
            ? 'تعذر قراءة الصورة المختارة، يرجى اختيار صورة أخرى.'
            : 'Could not load the selected image, please choose another.';
      });
      widget.onScrollToTop?.call();
      return;
    }
    if (croppedPath == null || !mounted) return;
    final bytes = await File(croppedPath).length();
    final maxBytes = isLogo ? _maxLogoBytes : _maxCoverBytes;
    if (bytes > maxBytes) {
      if (!mounted) return;
      final limitMb = isLogo ? 5 : 8;
      setState(() {
        _stepError = isAr
            ? 'حجم الصورة يتجاوز الحد المسموح ($limitMb ميجابايت)'
            : 'Image size exceeds $limitMb MB limit';
      });
      widget.onScrollToTop?.call();
      return;
    }
    setState(() {
      _stepError = null;
      if (isLogo) {
        _logoPath = croppedPath;
      } else {
        _coverPath = croppedPath;
      }
    });
    _saveDraftNow();
  }

  bool _validateCurrentStep() {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (_step == 0) {
      if (_selectedTypeId == null || _selectedTypeId!.isEmpty) {
        setState(() {
          _stepError = isAr
              ? 'اختر نوع النشاط التجاري للمتابعة.'
              : 'Choose your business type to continue.';
        });
        widget.onScrollToTop?.call();
        return false;
      }
    } else if (_step == 1) {
      if (_nameController.text.trim().isEmpty) {
        setState(() {
          _stepError = isAr
              ? 'يرجى إدخال اسم النشاط التجاري للمتابعة.'
              : 'Please enter your business name to continue.';
        });
        widget.onScrollToTop?.call();
        return false;
      }
    } else if (_step == 2) {
      if (_selectedCityId == null || _selectedCityId!.isEmpty) {
        setState(() {
          _stepError = _regions.isNotEmpty && _selectedRegionId == null
              ? (isAr
                    ? 'اختر المحافظة والمنطقة للمتابعة.'
                    : 'Choose governorate and district to continue.')
              : (isAr
                    ? 'اختر المنطقة للمتابعة.'
                    : 'Choose a district to continue.');
        });
        widget.onScrollToTop?.call();
        return false;
      }
      if (_phoneController.text.trim().isEmpty &&
          _whatsappController.text.trim().isEmpty) {
        setState(() {
          _stepError = isAr
              ? 'أضف رقم هاتف أو رقم واتساب حتى يتمكن العملاء من الاتصال بك.'
              : 'Add a phone number or WhatsApp number so customers can contact you.';
        });
        widget.onScrollToTop?.call();
        return false;
      }
    }
    if (_stepError != null) setState(() => _stepError = null);
    return true;
  }

  void _nextStep() {
    if (!_validateCurrentStep()) return;
    if (_step < _totalSteps - 1) {
      setState(() {
        _step++;
        _stepError = null;
      });
      _saveDraftNow();
      widget.onScrollToTop?.call();
    }
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() {
        _step--;
        _stepError = null;
      });
      _saveDraftNow();
      widget.onScrollToTop?.call();
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _stepError = null;
    });
    try {
      final phone = _phoneController.text.trim();
      final whatsapp = _whatsappController.text.trim();
      final address = _addressController.text.trim();
      final tagline = _taglineController.text.trim();
      final description = _descriptionController.text.trim();

      final fields = <String, dynamic>{
        'name': _nameController.text.trim(),
        if (description.isNotEmpty) 'description': description,
        if (tagline.isNotEmpty) 'tagline': tagline,
        'business_type_id': _selectedTypeId,
        'branch_city_id': _selectedCityId,
        if (phone.isNotEmpty) ...{
          'branch_phone': phone,
          'branch_phone_country_iso2': 'EG',
        },
        if (whatsapp.isNotEmpty) ...{
          'branch_whatsapp': whatsapp,
          'branch_whatsapp_country_iso2': 'EG',
        },
        if (phone.isNotEmpty || whatsapp.isNotEmpty)
          'branch_country_iso2': 'EG',
        if (address.isNotEmpty) 'branch_address': address,
        if (_latitude != null) 'branch_latitude': _latitude,
        if (_longitude != null) 'branch_longitude': _longitude,
        'notify_leads_in_app': _notifyInApp,
        'notify_leads_email': _notifyEmail,
        'notify_leads_whatsapp': _hasAccountPhone ? _notifyWhatsapp : false,
      };

      await widget.api.createProfile(
        fields,
        logoPath: _logoPath,
        coverPath: _coverPath,
      );
      _submittedSuccessfully = true;
      _draftSaveDebounce?.cancel();
      await BusinessCreateDraftStore.clear();
      if (mounted) await widget.onSaved();
    } catch (error) {
      if (mounted) {
        setState(() => _stepError = businessErrorText(error, context: context));
        widget.onScrollToTop?.call();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  InputDecoration _inputDeco({
    required String label,
    IconData? icon,
    String? hint,
  }) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      labelStyle: TextStyle(color: c.textSecondary, fontSize: 12.sp),
      hintStyle: TextStyle(color: c.textMuted, fontSize: 11.sp),
      filled: true,
      fillColor: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
      prefixIcon: icon != null
          ? Icon(icon, color: c.textSecondary, size: 16.sp)
          : null,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(color: accent, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final stepTitles = isAr
        ? const ['النوع', 'التفاصيل', 'الموقع', 'العلامة']
        : const ['Type', 'Details', 'Location', 'Brand'];

    String formatContact(String raw) {
      final t = raw.trim();
      if (t.isEmpty) return '';
      return t.startsWith('+') ? t : '+20 $t';
    }

    final contactDisplay = _phoneController.text.trim().isNotEmpty
        ? formatContact(_phoneController.text)
        : formatContact(_whatsappController.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepperProgressHeader(
          currentStep: _step,
          titles: stepTitles,
          onTapCompleted: (idx) {
            if (idx < _step && !_submitting) {
              setState(() {
                _step = idx;
                _stepError = null;
              });
              _saveDraftNow();
              widget.onScrollToTop?.call();
            }
          },
        ),
        if (_restoredFromDraft) ...[
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.10 : 0.06),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(Icons.history_rounded, size: 15.sp, color: accent),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    isAr
                        ? 'تم استعادة بياناتك المحفوظة'
                        : 'Saved draft restored',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('business-draft-reset'),
                  style: TextButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: accent,
                  ),
                  onPressed: _submitting ? null : _resetDraft,
                  child: Text(
                    isAr ? 'بدء من جديد' : 'Start over',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: 12.h),
        if (_step == 0)
          BusinessCreateStepType(
            groups: widget.state.businessTypeGroups,
            flatTypes: widget.state.businessTypes,
            selectedGroupId: _selectedGroupId,
            selectedTypeId: _selectedTypeId,
            taglineController: _taglineController,
            errorText: _stepError,
            inputDecoration: _inputDeco,
            onSelectGroup: (group) {
              setState(() {
                _selectedGroupId = group.id;
                if (!group.children.any((t) => t.id == _selectedTypeId)) {
                  _selectedTypeId = null;
                }
                _stepError = null;
              });
              _saveDraftNow();
            },
            onSelectType: (option) {
              setState(() {
                _selectedTypeId = option.id;
                _stepError = null;
              });
              _saveDraftNow();
            },
          )
        else if (_step == 1)
          BusinessCreateStepDetails(
            nameController: _nameController,
            descriptionController: _descriptionController,
            errorText: _stepError,
            inputDecoration: _inputDeco,
          )
        else if (_step == 2)
          BusinessCreateStepLocationContact(
            regions: _regions,
            citiesForSelectedRegion: _citiesForSelectedRegion,
            selectedRegionId: _selectedRegionId,
            selectedCityId: _selectedCityId,
            errorText: _stepError,
            inputDecoration: _inputDeco,
            onRegionChanged: (regId) {
              setState(() {
                _selectedRegionId = regId;
                final allowed = _citiesForSelectedRegion;
                if (!allowed.any((c) => c.id == _selectedCityId)) {
                  _selectedCityId = null;
                }
                _stepError = null;
              });
              _saveDraftNow();
            },
            onCityChanged: (cityId) {
              setState(() {
                _selectedCityId = cityId;
                _stepError = null;
                if (!_pinManuallySet && cityId != null) {
                  final match = widget.state.cities
                      .cast<BusinessOption?>()
                      .firstWhere((c) => c?.id == cityId, orElse: () => null);
                  if (match?.latitude != null && match?.longitude != null) {
                    _latitude = match!.latitude;
                    _longitude = match.longitude;
                  } else if (match != null) {
                    unawaited(_centerMapOnCity(match));
                  }
                }
              });
              _saveDraftNow();
            },
            addressController: _addressController,
            placeSearchController: _placeSearchController,
            onSearchChanged: _onSearchChanged,
            onSearchSubmit: () => _geocodeQuery(_placeSearchController.text),
            suggestions: _suggestions,
            onSelectSuggestion: (s) {
              setState(() {
                _placeSearchController.text = s.label;
                if (_addressController.text.trim().isEmpty) {
                  _addressController.text = s.label;
                }
                if (s.latitude != null && s.longitude != null) {
                  _latitude = s.latitude;
                  _longitude = s.longitude;
                  _pinManuallySet = true;
                  _geocodeStatus = isAr
                      ? 'تم تحديد الموقع على الخريطة.'
                      : 'Location pinned on map.';
                }
                _suggestions = const [];
              });
            },
            onPlacePinFromAddress: () {
              final q = _addressController.text.trim().isNotEmpty
                  ? _addressController.text.trim()
                  : _locationSummaryLabel;
              if (q.isEmpty) {
                setState(() {
                  _geocodeStatus = isAr
                      ? 'اختر المنطقة أو اكتب عنوان الشارع أولاً.'
                      : 'Select a district or enter a street address first.';
                });
                return;
              }
              _geocodeQuery(q);
            },
            onUseMyLocation: _useMyLocation,
            latitude: _latitude,
            longitude: _longitude,
            onCoordinatesChanged: (lat, lng) {
              setState(() {
                _latitude = lat;
                _longitude = lng;
                _pinManuallySet = true;
              });
              _saveDraftNow();
            },
            geocoding: _geocoding,
            geocodeStatus: _geocodeStatus,
            phoneController: _phoneController,
            whatsappController: _whatsappController,
            notifyInApp: _notifyInApp,
            notifyEmail: _notifyEmail,
            notifyWhatsapp: _notifyWhatsapp,
            userEmail: _userEmail,
            hasAccountPhone: _hasAccountPhone,
            onNotifyInAppChanged: (v) {
              setState(() => _notifyInApp = v);
              _saveDraftNow();
            },
            onNotifyEmailChanged: (v) {
              setState(() => _notifyEmail = v);
              _saveDraftNow();
            },
            onNotifyWhatsappChanged: (v) {
              setState(() => _notifyWhatsapp = v);
              _saveDraftNow();
            },
          )
        else ...[
          if (_stepError != null) ...[
            InlineError(_stepError!),
            SizedBox(height: 10.h),
          ],
          BusinessCreateStepBrandReview(
            logoPath: _logoPath,
            coverPath: _coverPath,
            onPickLogo: () => _pickBrandImage(isLogo: true),
            onPickCover: () => _pickBrandImage(isLogo: false),
            onRemoveLogo: () {
              setState(() => _logoPath = null);
              _saveDraftNow();
            },
            onRemoveCover: () {
              setState(() => _coverPath = null);
              _saveDraftNow();
            },
            selectedTypeName: _selectedTypeName,
            specialty: _taglineController.text.trim(),
            businessName: _nameController.text.trim(),
            locationLabel: _locationSummaryLabel,
            contactNumber: contactDisplay,
          ),
        ],
        SizedBox(height: 22.h),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 46.h,
                child: OutlinedButton(
                  key: const ValueKey('business-stepper-back'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.textPrimary,
                    side: BorderSide(color: c.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  onPressed: _submitting
                      ? null
                      : _step == 0
                      ? () => Navigator.of(context).maybePop()
                      : _prevStep,
                  child: Text(
                    _step == 0
                        ? (isAr ? 'إلغاء' : 'Cancel')
                        : (isAr ? 'رجوع' : 'Back'),
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 46.h,
                child: ElevatedButton(
                  key: ValueKey(
                    _step == _totalSteps - 1
                        ? 'business-create-submit'
                        : 'business-stepper-next',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _submitting
                      ? null
                      : _step == _totalSteps - 1
                      ? _submit
                      : _nextStep,
                  child: _submitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: isDark ? Colors.black : Colors.white,
                          ),
                        )
                      : Text(
                          _step == _totalSteps - 1
                              ? (isAr
                                    ? 'إنشاء الملف التجاري'
                                    : 'Create Business profile')
                              : (isAr ? 'متابعة' : 'Continue'),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepperProgressHeader extends StatelessWidget {
  const _StepperProgressHeader({
    required this.currentStep,
    required this.titles,
    required this.onTapCompleted,
  });

  final int currentStep;
  final List<String> titles;
  final ValueChanged<int> onTapCompleted;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    const completedGreen = Color(0xFF10B981);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          for (int i = 0; i < titles.length; i++) ...[
            Expanded(
              child: GestureDetector(
                onTap: i < currentStep ? () => onTapCompleted(i) : null,
                child: Column(
                  children: [
                    Container(
                      width: 24.r,
                      height: 24.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < currentStep
                            ? completedGreen
                            : i == currentStep
                            ? accent
                            : Colors.transparent,
                        border: Border.all(
                          color: i < currentStep
                              ? completedGreen
                              : i == currentStep
                              ? accent
                              : c.border,
                          width: 1.4,
                        ),
                      ),
                      child: Center(
                        child: i < currentStep
                            ? Icon(
                                Icons.check_rounded,
                                size: 14.sp,
                                color: Colors.white,
                              )
                            : Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                  color: i == currentStep
                                      ? (isDark ? Colors.black : Colors.white)
                                      : c.textMuted,
                                ),
                              ),
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      titles[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9.5.sp,
                        fontWeight: i == currentStep
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: i <= currentStep ? c.textPrimary : c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < titles.length - 1)
              Container(
                width: 8.w,
                height: 1.5,
                margin: EdgeInsets.only(bottom: 14.h),
                color: i < currentStep ? completedGreen : c.border,
              ),
          ],
        ],
      ),
    );
  }
}
