import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/location/domain/device_location_repository.dart';
import 'package:roadik/core/location/presentation/location_permission_prompt.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'business_map_pin_picker.dart';
import 'business_write_api.dart';
import '../presentation/widgets/business_branch_overview_card.dart';
import '../presentation/widgets/business_branch_card.dart';
import 'business_write_common_widgets.dart';
import 'business_write_error_widgets.dart';


class BusinessBranchesScreen extends StatefulWidget {
  const BusinessBranchesScreen({super.key, required this.api});
  final BusinessWriteApi api;
  @override
  State<BusinessBranchesScreen> createState() => _BusinessBranchesScreenState();
}

class _BusinessBranchesScreenState extends State<BusinessBranchesScreen> {
  BusinessBranchList? _list;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.api.getBranches();
      if (mounted) setState(() => _list = list);
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit(BusinessBranch? branch) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BranchFormScreen(
          api: widget.api,
          branch: branch,
          cities: _list!.cities,
        ),
      ),
    );
    if (changed == true && mounted) await _load();
  }

  Future<void> _delete(BusinessBranch branch) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(AppStringsCatalog08.deleteBranchConfirm.tr(dialog)),
        content: Text(branch.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppStringsCatalog08.cancelAction.tr(dialog)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(AppStringsCatalog08.deleteAction.tr(dialog)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.api.deleteBranch(branch.id);
      if (mounted) await _load();
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    }
  }

  @override
  Widget build(BuildContext context) => _buildBranchesScreen(context);
}


extension _BusinessBranchesScreenUi on _BusinessBranchesScreenState {
  Widget _buildBranchesScreen(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.of(context).surface,
      appBar: MainAppbar(
        title: AppStringsCatalog06.businessBranches.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      floatingActionButton: _list == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              onPressed: () => _edit(null),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                AppStringsCatalog08.addBranch.tr(context),
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
              ),
            ),
      body: _loading && _list == null
          ? _buildBranchesShimmer(isDark)
          : _error != null && _list == null
          ? BusinessError(message: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                children: [
                  if (_error != null)
                    BusinessError(message: _error!, onRetry: _load),

                  // Header Overview Card
                  BusinessBranchOverviewCard(
                    branchCount: _list?.branches.length ?? 0,
                    isDark: isDark,
                  ),

                  if (_list != null && _list!.branches.isEmpty)
                    Container(
                      padding: EdgeInsets.all(28.r),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141720) : Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF262C3A)
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.storefront_outlined,
                            size: 48.sp,
                            color: isDark ? Colors.white24 : Colors.black26,
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            AppStringsCatalog08.noBranches.tr(context),
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black87,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Branch Cards
                  if (_list != null)
                    for (final branch in _list!.branches) ...[
                      BusinessBranchCard(
                        branch: branch,
                        isDark: isDark,
                        showDelete: _list!.branches.length > 1,
                        onEdit: () => _edit(branch),
                        onDelete: () => _delete(branch),
                      ),
                    ],
                  SizedBox(height: 60.h),
                ],
              ),
            ),
    );
  }

  Widget _buildBranchesShimmer(bool isDark) {
    final baseColor = isDark
        ? const Color(0xFF141720)
        : const Color(0xFFE4E7EC);
    final highlightColor = isDark
        ? const Color(0xFF262C3A)
        : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Container(
            height: 70.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          SizedBox(height: 14.h),
          for (int i = 0; i < 3; i++) ...[
            Container(
              height: 90.h,
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class BranchFormScreen extends StatefulWidget {
  const BranchFormScreen({
    super.key,
    required this.api,
    required this.branch,
    required this.cities,
    this.locationRepository,
  });
  final BusinessWriteApi api;
  final BusinessBranch? branch;
  final List<BusinessOption> cities;
  final DeviceLocationRepository? locationRepository;
  @override
  State<BranchFormScreen> createState() => BranchFormScreenState();
}

class BranchFormScreenState extends State<BranchFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _whatsapp;
  late final TextEditingController _address;
  late final TextEditingController _placeSearch;
  late final String _countryIso2;
  String? _cityId;
  double? _latitude;
  double? _longitude;
  bool _pinManuallySet = false;
  bool _primary = false;
  bool _working = false;
  bool _geocoding = false;
  String? _geocodeStatus;
  List<BusinessGeocodeSuggestion> _suggestions = const [];
  Timer? _searchDebounce;
  int _searchSeq = 0;

  void _updateBranchFormState(VoidCallback update) => setState(update);
  String? _error;

  @override
  void initState() {
    super.initState();
    final data = widget.branch?.fields ?? const <String, dynamic>{};
    _name = TextEditingController(text: data['name']?.toString() ?? '');
    _phone = TextEditingController(
      text: formatEgyptNationalPhoneInput(data['phone']?.toString()),
    );
    _whatsapp = TextEditingController(
      text: formatEgyptNationalPhoneInput(data['whatsapp']?.toString()),
    );
    final rawCountry = data['country_iso2']?.toString().trim().toUpperCase();
    _countryIso2 = (rawCountry != null && rawCountry.isNotEmpty)
        ? rawCountry
        : 'EG';
    _address = TextEditingController(text: data['address']?.toString() ?? '');
    _placeSearch = TextEditingController();
    _cityId = widget.branch?.cityId;
    _primary = widget.branch?.isPrimary ?? false;
    _latitude = double.tryParse(data['latitude']?.toString() ?? '');
    _longitude = double.tryParse(data['longitude']?.toString() ?? '');
    _pinManuallySet = _latitude != null && _longitude != null;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    for (final controller in [
      _name,
      _phone,
      _whatsapp,
      _address,
      _placeSearch,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _selectedCityName {
    final city = widget.cities.cast<BusinessOption?>().firstWhere(
      (c) => c?.id == _cityId,
      orElse: () => null,
    );
    if (city == null) return '';
    if (city.regionName != null &&
        city.regionName!.isNotEmpty &&
        city.regionName != city.name) {
      return '${city.name}, ${city.regionName}';
    }
    return city.name;
  }

  void _onCityChanged(String? value) {
    setState(() {
      _cityId = value;
      _error = null;
      if (!_pinManuallySet && value != null) {
        final match = widget.cities.cast<BusinessOption?>().firstWhere(
          (c) => c?.id == value,
          orElse: () => null,
        );
        if (match?.latitude != null && match?.longitude != null) {
          _latitude = match!.latitude;
          _longitude = match.longitude;
        } else if (match != null) {
          unawaited(_centerMapOnCity(match));
        }
      }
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
      if (!mounted || _pinManuallySet || _cityId != city.id) return;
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
          cityId: _cityId,
          suggest: true,
        );
        if (mounted &&
            seq == _searchSeq &&
            _placeSearch.text.trim().length >= 2) {
          setState(() => _suggestions = res.suggestions);
        }
      } catch (_) {}
    });
  }

  void _selectSuggestion(BusinessGeocodeSuggestion suggestion) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    setState(() {
      _placeSearch.text = suggestion.label;
      if (_address.text.trim().isEmpty) {
        _address.text = suggestion.label;
      }
      if (suggestion.latitude != null && suggestion.longitude != null) {
        _latitude = suggestion.latitude;
        _longitude = suggestion.longitude;
        _pinManuallySet = true;
        _geocodeStatus = isAr
            ? 'تم تحديد الموقع على الخريطة.'
            : 'Location pinned on map.';
      }
      _suggestions = const [];
    });
  }

  void _placePinFromAddress() {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final query = _address.text.trim().isNotEmpty
        ? _address.text.trim()
        : _selectedCityName;
    if (query.isEmpty) {
      setState(() {
        _geocodeStatus = isAr
            ? 'اختر المدينة أو اكتب عنوان الشارع أولاً.'
            : 'Select a city or enter a street address first.';
      });
      return;
    }
    _geocodeQuery(query);
  }

  Future<void> _geocodeQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    setState(() {
      _geocoding = true;
      _error = null;
      _geocodeStatus = isAr
          ? 'جارٍ تحديد العنوان على الخريطة...'
          : 'Locating address on map...';
      _suggestions = const [];
    });
    try {
      final result = await widget.api.geocode(
        trimmed,
        cityId: _cityId,
        suggest: false,
      );
      if (!mounted) return;
      if (result.latitude == null || result.longitude == null) {
        setState(() {
          _geocodeStatus = isAr
              ? 'تعذر العثور على إحداثيات لهذا العنوان.'
              : 'No coordinates found for this address.';
        });
      } else {
        setState(() {
          _latitude = result.latitude;
          _longitude = result.longitude;
          _pinManuallySet = true;
          _geocodeStatus = isAr
              ? 'تم تحديد العنوان. اضبط الدبوس إذا احتاج الموقع لتعديل بسيط.'
              : 'Address pinned. Adjust the pin if needed.';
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
      _error = null;
      _geocodeStatus = isAr
          ? 'جارٍ تحديد موقعك الحالي...'
          : 'Getting your current location...';
    });
    try {
      final access = await LocationPermissionPrompt.request(
        context,
        repository: widget.locationRepository,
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

  Future<void> _save() async {
    if (_working || !_form.currentState!.validate()) return;
    if (_cityId == null) {
      final isAr = Localizations.localeOf(context).languageCode == 'ar';
      setState(
        () => _error = isAr ? 'يرجى اختيار المدينة.' : 'Choose a city.',
      );
      return;
    }
    setState(() {
      _working = true;
      _error = null;
    });
    final fields = <String, dynamic>{
      'name': _name.text.trim(),
      'city_id': _cityId,
      'phone': _phone.text.trim(),
      'whatsapp': _whatsapp.text.trim(),
      'country_iso2': _countryIso2,
      'address': _address.text.trim(),
      'is_primary': _primary,
      if (_latitude != null) 'latitude': _latitude,
      if (_longitude != null) 'longitude': _longitude,
    };
    try {
      if (widget.branch == null) {
        await widget.api.createBranch(fields);
      } else {
        await widget.api.updateBranch(widget.branch!.id, fields);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) => _buildBranchFormScreen(context);
}


extension _BusinessBranchFormUi on BranchFormScreenState {
  InputDecoration _branchSearchDeco(BuildContext context, RoadikThemeColors c) {
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return InputDecoration(
      labelText: isAr
          ? 'ابحث عن مكان أو عنوان...'
          : 'Search for a place or address...',
      isDense: true,
      labelStyle: TextStyle(color: c.textSecondary, fontSize: 12.sp),
      filled: true,
      fillColor: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
      prefixIcon: Icon(Icons.search_rounded, color: c.textSecondary, size: 16.sp),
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

  Widget _buildBranchFormScreen(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: MainAppbar(
        title:
            (widget.branch == null
                    ? AppStringsCatalog08.addBranch
                    : AppStringsCatalog08.editBranch)
                .tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16.w,
            16.h,
            16.w,
            MediaQuery.paddingOf(context).bottom + 24.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            if (_error != null) InlineError(_error!),

            TextFormField(
              key: const ValueKey('branch-name-input'),
              controller: _name,
              decoration: buildFieldDeco(
                context: context,
                label: AppStringsCatalog08.branchName.tr(context),
                icon: Icons.storefront_outlined,
                isDark: isDark,
              ),
              validator: (value) => value?.trim().isEmpty == true
                  ? AppStringsCatalog01.requiredField.tr(context)
                  : null,
            ),
            SizedBox(height: 12.h),

            CustomDropdown<String>(
              key: const ValueKey('branch-city-dropdown'),
              value: widget.cities.any((city) => city.id == _cityId)
                  ? _cityId
                  : null,
              hint: AppStringsCatalog01.city.tr(context),
              sheetTitle: AppStringsCatalog01.city.tr(context),
              prefixIcon: Icons.location_city_outlined,
              isSearchable: true,
              searchHint: isArabic ? 'ابحث عن مدينة...' : 'Search city...',
              fillColor: isDark
                  ? const Color(0xFF141720)
                  : const Color(0xFFF7F8FA),
              borderColor: isDark
                  ? const Color(0xFF262C3A)
                  : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(12.r),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 12.h,
              ),
              roadikItems: [
                for (final city in widget.cities)
                  RoadikDropdownItem<String>(value: city.id, label: city.name),
              ],
              onChanged: _onCityChanged,
            ),
            SizedBox(height: 12.h),

            BusinessPhoneWithCountryPrefix(
              fieldKey: const ValueKey('branch-phone-input'),
              controller: _phone,
              label: AppStringsCatalog08.phoneLabel.tr(context),
              hint: isArabic ? 'أدخل رقم الهاتف' : 'Enter phone number',
              icon: Icons.phone_outlined,
              colors: c,
            ),
            SizedBox(height: 12.h),

            BusinessPhoneWithCountryPrefix(
              fieldKey: const ValueKey('branch-whatsapp-input'),
              controller: _whatsapp,
              label: AppStringsCatalog08.whatsappLabel.tr(context),
              hint: isArabic ? 'أدخل رقم الهاتف' : 'Enter phone number',
              icon: Icons.chat_bubble_outline_rounded,
              colors: c,
            ),
            SizedBox(height: 12.h),

            TextFormField(
              key: const ValueKey('branch-address-input'),
              controller: _address,
              minLines: 1,
              maxLines: 2,
              decoration: buildFieldDeco(
                context: context,
                label: AppStringsCatalog08.address.tr(context),
                icon: Icons.pin_drop_outlined,
                hint: isArabic
                    ? 'المبنى والشارع وأقرب معلم'
                    : 'Building, street, and nearby landmark',
                isDark: isDark,
              ),
            ),
            SizedBox(height: 12.h),

            Text(
              isArabic ? 'موقع الخريطة' : 'Map location',
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('branch-place-search'),
                    controller: _placeSearch,
                    onChanged: _onSearchChanged,
                    onSubmitted: (_) => _geocodeQuery(_placeSearch.text),
                    style: TextStyle(fontSize: 12.5.sp, color: c.textPrimary),
                    decoration: _branchSearchDeco(context, c),
                  ),
                ),
                SizedBox(width: 8.w),
                SizedBox(
                  height: 40.h,
                  child: OutlinedButton(
                    key: const ValueKey('branch-place-search-submit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accent,
                      side: BorderSide(color: accent),
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    onPressed: (_working || _geocoding)
                        ? null
                        : () => _geocodeQuery(_placeSearch.text),
                    child: Text(
                      isArabic ? 'بحث' : 'Search',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_suggestions.isNotEmpty) ...[
              SizedBox(height: 6.h),
              Material(
                color: c.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                  side: BorderSide(color: c.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final item in _suggestions.take(4))
                      ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.place_outlined,
                          size: 16.sp,
                          color: accent,
                        ),
                        title: Text(
                          item.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: c.textPrimary,
                          ),
                        ),
                        onTap: () => _selectSuggestion(item),
                      ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('branch-geocode-address'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textPrimary,
                      side: BorderSide(color: c.border),
                      minimumSize: Size(0, 34.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 6.h,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                    ),
                    onPressed: (_working || _geocoding)
                        ? null
                        : _placePinFromAddress,
                    icon: Icon(Icons.location_searching_rounded, size: 14.sp),
                    label: Text(
                      isArabic ? 'من العنوان' : 'From address',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.sp),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('branch-use-my-location'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accent,
                      side: BorderSide(color: accent.withValues(alpha: 0.6)),
                      minimumSize: Size(0, 34.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 6.h,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                    ),
                    onPressed: (_working || _geocoding)
                        ? null
                        : _useMyLocation,
                    icon: Icon(Icons.my_location_rounded, size: 14.sp),
                    label: Text(
                      isArabic ? 'استخدم موقعي' : 'My location',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_geocodeStatus != null) ...[
              SizedBox(height: 6.h),
              Text(
                _geocodeStatus!,
                style: TextStyle(fontSize: 11.sp, color: accent),
              ),
            ],
            SizedBox(height: 8.h),
            BusinessMapPinPreviewCard(
              latitude: _latitude,
              longitude: _longitude,
              onCoordinatesChanged: (lat, lng) => _updateBranchFormState(() {
                _latitude = lat;
                _longitude = lng;
                _pinManuallySet = true;
              }),
            ),
            SizedBox(height: 14.h),

            Material(
              color: isDark ? const Color(0xFF141720) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
                side: BorderSide(
                  color: isDark
                      ? const Color(0xFF262C3A)
                      : Colors.grey.shade300,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                title: Text(
                  AppStringsCatalog08.primaryBranch.tr(context),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  isArabic
                      ? 'تعيين هذا الموقع كالفرع الرئيسي للنشاط التجاري'
                      : 'Set this location as the primary business branch',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black54,
                    fontSize: 11.sp,
                  ),
                ),
                activeTrackColor: accent,
                value: _primary,
                onChanged: (value) =>
                    _updateBranchFormState(() => _primary = value),
              ),
            ),
            SizedBox(height: 20.h),

            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                key: const ValueKey('branch-save-submit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
                onPressed: _working ? null : _save,
                child: _working
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: isDark ? Colors.black : Colors.white,
                        ),
                      )
                    : Text(
                        _working
                            ? AppStringsCatalog08.saving.tr(context)
                            : AppStringsCatalog02.saveChanges.tr(context),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
