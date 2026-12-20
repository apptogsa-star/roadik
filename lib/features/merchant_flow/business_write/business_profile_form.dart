import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'business_brand_image_cropper.dart';
import 'business_write_api.dart';
import 'business_write_error_widgets.dart';


class BusinessProfileForm extends StatefulWidget {
  const BusinessProfileForm({
    super.key,
    required this.api,
    required this.state,
    required this.onSaved,
  });
  final BusinessWriteApi api;
  final BusinessProfileState state;
  final Future<void> Function() onSaved;

  @override
  State<BusinessProfileForm> createState() => _BusinessProfileFormState();
}

class _BusinessProfileFormState extends State<BusinessProfileForm> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _tagline;
  late final TextEditingController _description;
  late final TextEditingController _phone;
  late final TextEditingController _whatsapp;
  late final TextEditingController _country;
  late final TextEditingController _address;
  String? _typeId;
  String? _cityId;
  String? _logoPath;
  String? _coverPath;
  bool _removeLogo = false;
  bool _removeCover = false;
  double? _latitude;
  double? _longitude;
  bool _working = false;
  String? _error;

  bool get _creating => widget.state.profile == null;

  @override
  void initState() {
    super.initState();
    final fields = widget.state.profile?.fields ?? const <String, dynamic>{};
    _name = TextEditingController(text: fields['name']?.toString() ?? '');
    _tagline = TextEditingController(text: fields['tagline']?.toString() ?? '');
    _description = TextEditingController(
      text: fields['description']?.toString() ?? '',
    );
    _phone = TextEditingController(
      text: fields[_creating ? 'branch_phone' : 'phone']?.toString() ?? '',
    );
    _whatsapp = TextEditingController(
      text:
          fields[_creating ? 'branch_whatsapp' : 'whatsapp']?.toString() ?? '',
    );
    _country = TextEditingController(text: 'EG');
    _address = TextEditingController(
      text: fields[_creating ? 'branch_address' : 'address']?.toString() ?? '',
    );
    _typeId = fields['business_type_id']?.toString();
    _cityId = fields[_creating ? 'branch_city_id' : 'city_id']?.toString();
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _tagline,
      _description,
      _phone,
      _whatsapp,
      _country,
      _address,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(bool logo) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    String? croppedPath;
    try {
      croppedPath = await BusinessBrandImageCropper.pickAndCrop(
        context,
        isLogo: logo,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = isAr
              ? 'تعذر قراءة الصورة المختارة، يرجى اختيار صورة أخرى.'
              : 'Could not load the selected image, please choose another.';
        });
      }
      return;
    }
    if (croppedPath == null || !mounted) return;
    final bytes = await File(croppedPath).length();
    final maxBytes = logo ? 5 * 1024 * 1024 : 8 * 1024 * 1024;
    if (bytes > maxBytes) {
      if (mounted) {
        final limitMb = logo ? 5 : 8;
        setState(() {
          _error = isAr
              ? 'حجم الصورة يتجاوز الحد المسموح ($limitMb ميجابايت)'
              : 'Image size exceeds $limitMb MB limit';
        });
      }
      return;
    }
    if (mounted) {
      setState(() {
        _error = null;
        if (logo) {
          _logoPath = croppedPath;
          _removeLogo = false;
        } else {
          _coverPath = croppedPath;
          _removeCover = false;
        }
      });
    }
  }

  Future<void> _geocode() async {
    if (_address.text.trim().isEmpty) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final place = await widget.api.geocode(_address.text, cityId: _cityId);
      if (!mounted) return;
      if (place.latitude == null || place.longitude == null) {
        setState(() => _error = AppStringsCatalog08.noCoordinatesFound.tr(context));
      } else {
        setState(() {
          _latitude = place.latitude;
          _longitude = place.longitude;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _save() async {
    if (_working || !_form.currentState!.validate()) return;
    if (_creating && (_typeId == null || _cityId == null)) {
      setState(() => _error = AppStringsCatalog08.chooseBusinessTypeAndCity.tr(context));
      return;
    }
    if (_creating &&
        _phone.text.trim().isEmpty &&
        _whatsapp.text.trim().isEmpty) {
      setState(() => _error = AppStringsCatalog08.addContactForFirstBranch.tr(context));
      return;
    }
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final fields = <String, dynamic>{
        'name': _name.text.trim(),
        'description': _description.text.trim(),
        if (_tagline.text.trim().isNotEmpty) 'tagline': _tagline.text.trim(),
        if (_typeId != null) 'business_type_id': _typeId,
        if (_creating) 'branch_city_id': _cityId,
        if (_creating && _phone.text.trim().isNotEmpty)
          'branch_phone': _phone.text.trim(),
        if (_creating && _whatsapp.text.trim().isNotEmpty)
          'branch_whatsapp': _whatsapp.text.trim(),
        if (_creating &&
            (_phone.text.trim().isNotEmpty || _whatsapp.text.trim().isNotEmpty))
          'branch_country_iso2': _country.text.trim().toUpperCase(),
        if (_creating && _address.text.trim().isNotEmpty)
          'branch_address': _address.text.trim(),
        if (_creating && _latitude != null) 'branch_latitude': _latitude,
        if (_creating && _longitude != null) 'branch_longitude': _longitude,
      };
      if (_creating) {
        await widget.api.createProfile(
          fields,
          logoPath: _logoPath,
          coverPath: _coverPath,
        );
      } else {
        await widget.api.updateProfile(
          fields,
          logoPath: _logoPath,
          coverPath: _coverPath,
          removeLogo: _removeLogo,
          removeCover: _removeCover,
        );
        if (mounted) {
          final isAr = Localizations.localeOf(context).languageCode == 'ar';
          AppToast.showSuccess(
            context,
            isAr ? 'تم حفظ التعديلات بنجاح' : 'Changes saved successfully',
          );
        }
      }
      if (mounted) await widget.onSaved();
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _setFormState(VoidCallback action) => setState(action);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final types = widget.state.businessTypes;
    final cities = widget.state.cities;
    final profileFields =
        widget.state.profile?.fields ?? const <String, dynamic>{};
    final logoUrl = (profileFields['logo_url'] ?? profileFields['logo'])
        ?.toString();
    final coverUrl = (profileFields['cover_url'] ?? profileFields['cover'])
        ?.toString();
    final slug =
        profileFields['slug']?.toString() ??
        profileFields['username']?.toString() ??
        widget.state.profile?.id ??
        '';

    return Form(
      key: _form,
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          Text(
            _creating
                ? AppStringsCatalog08.createBusiness.tr(context)
                : AppStringsCatalog08.businessDetails.tr(context),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          SizedBox(height: 12.h),
          if (_error != null) InlineError(_error!),
          if (!_creating) ..._buildProfileNotice(context, isDark),
          if (!_creating)
            ..._buildProfileBranding(context, isDark, logoUrl, coverUrl, slug),
          ..._buildProfileIdentity(context, isDark, slug),
          ..._buildProfileTypeAndDescription(context, isDark, types, cities),
          ..._buildFirstBranchFields(context, isDark),
          ..._buildProfileSubmit(context, isDark),
        ],
      ),
    );
  }
}


extension _BusinessProfileFormDecorations on _BusinessProfileFormState {
  InputDecoration _profileFieldDeco(
    BuildContext context,
    bool isDark,
    String label, {
    IconData? icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      labelStyle: TextStyle(
        color: isDark ? Colors.white70 : Colors.black54,
        fontSize: 12.sp,
      ),
      hintStyle: TextStyle(
        color: isDark ? Colors.white30 : Colors.black26,
        fontSize: 11.sp,
      ),
      filled: true,
      fillColor: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
      prefixIcon: icon != null
          ? Icon(
              icon,
              color: isDark ? Colors.white54 : Colors.black45,
              size: 16.sp,
            )
          : null,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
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
        borderSide: BorderSide(
          color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
          width: 1.5,
        ),
      ),
    );
  }
}


extension _BusinessProfileFormNotice on _BusinessProfileFormState {
  List<Widget> _buildProfileNotice(BuildContext context, bool isDark) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final fields = widget.state.profile?.fields ?? const <String, dynamic>{};
    final businessType =
        (fields['business_type'] ?? fields['business_type_name'])
            ?.toString()
            .trim() ??
        '';
    final titleText = businessType.isNotEmpty
        ? (isAr
              ? 'نوع النشاط التجاري · $businessType · يُحدَّد عند التسجيل ولا يمكن تغييره.'
              : 'Business type · $businessType · Set at registration and cannot be changed.')
        : (isAr
              ? 'نوع النشاط التجاري يُحدَّد عند التسجيل ولا يمكن تغييره.'
              : 'Business type is set at registration and cannot be changed.');

    return [
      Container(
        margin: EdgeInsets.only(bottom: 14.h),
        padding: EdgeInsets.all(11.r),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF171B26) : const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isDark ? const Color(0xFF262F44) : const Color(0xFFD6E2FF),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
              size: 17.sp,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleText,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    isAr
                        ? 'يُدار الهاتف وواتساب لكل فرع بحيث يصل العملاء إلى الموقع الصحيح.'
                        : 'Phone and WhatsApp are managed per branch so customers reach the right location.',
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.black54,
                      fontSize: 10.sp,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
  }
}


extension _BusinessProfileFormBranding on _BusinessProfileFormState {
  List<Widget> _buildProfileBranding(
    BuildContext context,
    bool isDark,
    String? logoUrl,
    String? coverUrl,
    String slug,
  ) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return [
      // Section: Branding Images
      Text(
        isAr ? 'صور العلامة التجارية' : 'Branding Images',
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black87,
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(height: 10.h),

      // 1. Cover Banner (9:4 Ratio)
      Container(
        width: double.infinity,
        height: 140.h,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141720) : const Color(0xFFECEFF3),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: _coverPath != null
                  ? Image.file(File(_coverPath!), fit: BoxFit.cover)
                  : (!_removeCover &&
                        coverUrl != null &&
                        coverUrl.startsWith('http'))
                  ? Image.network(
                      coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.panorama_outlined,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : Padding(
                      padding: EdgeInsets.only(bottom: 36.h),
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.panorama_outlined,
                                size: 24.sp,
                                color: isDark ? Colors.white38 : Colors.black38,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                isAr
                                    ? 'صورة الغلاف (9:4) · المفضّل 900×400 · حتى 8 ميجابايت'
                                    : 'Cover photo (9:4) · 900×400 recommended · Max 8 MB',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black38,
                                  fontSize: 10.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
            Positioned(
              bottom: 8.h,
              left: 8.w,
              right: 8.w,
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.7),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      icon: const Icon(Icons.camera_alt_outlined, size: 16),
                      label: Text(
                        _coverPath == null && coverUrl == null
                            ? (isAr ? 'رفع الغلاف' : 'Upload cover')
                            : (isAr ? 'استبدال الغلاف' : 'Replace cover'),
                        style: TextStyle(fontSize: 11.sp),
                      ),
                      onPressed: _working ? null : () => _pick(false),
                    ),
                  ),
                  if (_coverPath != null ||
                      (coverUrl != null && coverUrl.startsWith('http'))) ...[
                    SizedBox(width: 6.w),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: IconButton(
                        icon: Icon(
                          _removeCover ? Icons.undo : Icons.delete_outline,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                        onPressed: _working
                            ? null
                            : () => _setFormState(
                                () => _removeCover = !_removeCover,
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 12.h),

      // 2. Square Logo (1:1 Ratio)
      Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141720) : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E222D)
                    : const Color(0xFFEFF1F4),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                      .withValues(alpha: 0.4),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: _logoPath != null
                  ? Image.file(File(_logoPath!), fit: BoxFit.cover)
                  : (!_removeLogo &&
                        logoUrl != null &&
                        logoUrl.startsWith('http'))
                  ? Image.network(
                      logoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: FaIcon(
                          FontAwesomeIcons.store,
                          color: isDark
                              ? AppColors.roadikYellow
                              : AppColors.roadikRed,
                          size: 24.sp,
                        ),
                      ),
                    )
                  : Center(
                      child: FaIcon(
                        FontAwesomeIcons.store,
                        color: isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed,
                        size: 24.sp,
                      ),
                    ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAr ? 'شعار النشاط التجاري (1:1)' : 'Business Logo (1:1)',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    isAr
                        ? '1:1 · المفضّل 512×512 · حتى 5 ميجابايت'
                        : '1:1 · 512×512 recommended · Max 5 MB',
                    style: TextStyle(
                      color: isDark ? Colors.white54 : Colors.black54,
                      fontSize: 10.sp,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          side: BorderSide(
                            color: isDark
                                ? const Color(0xFF2E3547)
                                : Colors.grey.shade300,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        icon: const Icon(Icons.upload_rounded, size: 14),
                        label: Text(
                          _logoPath == null && logoUrl == null
                              ? (isAr ? 'رفع الشعار' : 'Upload logo')
                              : (isAr ? 'استبدال الشعار' : 'Replace logo'),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        onPressed: _working ? null : () => _pick(true),
                      ),
                      if (_logoPath != null ||
                          (logoUrl != null && logoUrl.startsWith('http'))) ...[
                        SizedBox(width: 6.w),
                        IconButton(
                          icon: Icon(
                            _removeLogo ? Icons.undo : Icons.delete_outline,
                            color: isDark ? Colors.white70 : Colors.black54,
                            size: 18.sp,
                          ),
                          onPressed: _working
                              ? null
                              : () => _setFormState(
                                  () => _removeLogo = !_removeLogo,
                                ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 16.h),

      // Section: Business Data
      Text(
        isAr ? 'بيانات النشاط التجاري' : 'Business Info',
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black87,
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(height: 10.h),
    ];
  }
}


extension _BusinessProfileFormIdentity on _BusinessProfileFormState {
  List<Widget> _buildProfileIdentity(
    BuildContext context,
    bool isDark,
    String slug,
  ) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return [
      // Business Name
      TextFormField(
        controller: _name,
        style: TextStyle(
          fontSize: 12.5.sp,
          color: isDark ? Colors.white : Colors.black87,
        ),
        decoration: _profileFieldDeco(
          context,
          isDark,
          AppStringsCatalog10.businessName.tr(context),
          icon: Icons.storefront_outlined,
        ),
        validator: (value) => value?.trim().isEmpty == true
            ? AppStringsCatalog01.requiredField.tr(context)
            : null,
      ),
      SizedBox(height: 10.h),

      // Tagline (Web Slogan)
      if (!_creating) ...[
        TextFormField(
          controller: _tagline,
          style: TextStyle(
            fontSize: 12.5.sp,
            color: isDark ? Colors.white : Colors.black87,
          ),
          decoration: _profileFieldDeco(
            context,
            isDark,
            isAr ? 'شعار النشاط (اختياري)' : 'Tagline (Optional)',
            icon: Icons.badge_outlined,
            hint: isAr
                ? 'مثل: خيارك الأول لشراء وصيانة السيارات'
                : 'e.g. Your first choice for car sales & service',
          ),
        ),
        SizedBox(height: 10.h),

        // Compact Public Store Link
        if (slug.isNotEmpty) ...[
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.link_rounded,
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                  size: 16.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isAr ? 'رابط المتجر العام' : 'Public store link',
                        style: TextStyle(
                          color: isDark ? Colors.white54 : Colors.black54,
                          fontSize: 9.5.sp,
                        ),
                      ),
                      Text(
                        'https://goroadik.com/businesses/$slug',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black87,
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 6.w),
                IconButton(
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 15.sp,
                    color: isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                  ),
                  tooltip: isAr ? 'نسخ الرابط' : 'Copy link',
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints.tightFor(width: 28.r, height: 28.r),
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(
                        text: 'https://goroadik.com/businesses/$slug',
                      ),
                    );
                    AppToast.showSuccess(
                      context,
                      isAr ? 'تم نسخ الرابط بنجاح' : 'Link copied',
                    );
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
        ],
      ],
    ];
  }
}


extension _BusinessProfileFormDetails on _BusinessProfileFormState {
  List<Widget> _buildProfileTypeAndDescription(
    BuildContext context,
    bool isDark,
    List<BusinessOption> types,
    List<BusinessOption> cities,
  ) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return [
      // Types dropdown (When creating or option present)
      if (types.isNotEmpty) ...[
        CustomDropdown<String>(
          value: types.any((item) => item.id == _typeId)
              ? _typeId
              : null,
          hint: AppStringsCatalog08.businessTypeLabel.tr(context),
          sheetTitle: AppStringsCatalog08.businessTypeLabel.tr(context),
          prefixIcon: Icons.category_outlined,
          fillColor: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
          borderColor: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10.r),
          contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          roadikItems: [
            for (final item in types)
              RoadikDropdownItem<String>(value: item.id, label: item.name),
          ],
          onChanged: (value) => _setFormState(() => _typeId = value),
        ),
        SizedBox(height: 10.h),
      ],

      // Cities dropdown (When creating)
      if (_creating && cities.isNotEmpty) ...[
        CustomDropdown<String>(
          value: cities.any((item) => item.id == _cityId)
              ? _cityId
              : null,
          hint: AppStringsCatalog08.firstBranchCity.tr(context),
          sheetTitle: AppStringsCatalog08.firstBranchCity.tr(context),
          prefixIcon: Icons.location_city_outlined,
          isSearchable: true,
          searchHint: isArabic ? 'ابحث عن مدينة...' : 'Search city...',
          fillColor: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
          borderColor: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10.r),
          contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          roadikItems: [
            for (final item in cities)
              RoadikDropdownItem<String>(value: item.id, label: item.name),
          ],
          onChanged: (value) => _setFormState(() => _cityId = value),
        ),
        SizedBox(height: 10.h),
      ],
      // Business Description
      TextFormField(
        controller: _description,
        minLines: 2,
        maxLines: 3,
        style: TextStyle(
          fontSize: 12.sp,
          color: isDark ? Colors.white : Colors.black87,
        ),
        decoration: _profileFieldDeco(
          context,
          isDark,
          AppStringsCatalog08.businessDescription.tr(context),
          icon: Icons.description_outlined,
          hint: isArabic
              ? 'اكتب نبذة تعريفية بالنشاط والخدمات التي يقدمها...'
              : 'Describe your business and the services you offer...',
        ),
      ),
      SizedBox(height: 12.h),
    ];
  }
}


extension _BusinessProfileFormBranchFields on _BusinessProfileFormState {
  List<Widget> _buildFirstBranchFields(BuildContext context, bool isDark) {
    return [
      if (_creating) ...[
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: _profileFieldDeco(
            context,
            isDark,
            AppStringsCatalog08.firstBranchPhone.tr(context),
            icon: Icons.phone_outlined,
          ),
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: _whatsapp,
          keyboardType: TextInputType.phone,
          decoration: _profileFieldDeco(
            context,
            isDark,
            AppStringsCatalog08.firstBranchWhatsapp.tr(context),
            icon: Icons.chat_bubble_outline_rounded,
          ),
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: _country,
          textCapitalization: TextCapitalization.characters,
          decoration: _profileFieldDeco(
            context,
            isDark,
            AppStringsCatalog08.countryIso2.tr(context),
            icon: Icons.flag_outlined,
          ),
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: _address,
          decoration: _profileFieldDeco(
            context,
            isDark,
            AppStringsCatalog08.firstBranchAddress.tr(context),
            icon: Icons.pin_drop_outlined,
          ),
        ),
        SizedBox(height: 8.h),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _working ? null : _geocode,
            icon: const Icon(Icons.location_searching),
            label: Text(AppStringsCatalog08.findCoordinates.tr(context)),
          ),
        ),
        if (_latitude != null && _longitude != null)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Text(
              '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
              style: TextStyle(
                color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                fontSize: 11.sp,
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: _buildImagePickerButton(
                context: context,
                isDark: isDark,
                icon: Icons.image_outlined,
                label: _logoPath == null
                    ? AppStringsCatalog08.chooseLogo.tr(context)
                    : AppStringsCatalog10.selectedStatus.tr(context),
                isSelected: _logoPath != null,
                onTap: _working ? null : () => _pick(true),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _buildImagePickerButton(
                context: context,
                isDark: isDark,
                icon: Icons.panorama_outlined,
                label: _coverPath == null
                    ? AppStringsCatalog08.chooseCover.tr(context)
                    : AppStringsCatalog10.selectedStatus.tr(context),
                isSelected: _coverPath != null,
                onTap: _working ? null : () => _pick(false),
              ),
            ),
          ],
        ),
      ],

      SizedBox(height: 20.h),
    ];
  }

  Widget _buildImagePickerButton({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    final activeCol = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final borderCol = isSelected
        ? activeCol
        : (isDark ? const Color(0xFF262C3A) : Colors.grey.shade300);
    final bgCol = isSelected
        ? (isDark
            ? const Color(0xFF1E2018)
            : AppColors.roadikRed.withValues(alpha: 0.08))
        : (isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: bgCol,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: borderCol, width: isSelected ? 1.4 : 1.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? Icons.check_circle_rounded : icon,
              size: 18.sp,
              color: isSelected
                  ? activeCol
                  : (isDark ? Colors.white70 : Colors.black54),
            ),
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? activeCol
                      : (isDark ? Colors.white : Colors.black87),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


extension _BusinessProfileFormSubmit on _BusinessProfileFormState {
  List<Widget> _buildProfileSubmit(BuildContext context, bool isDark) {
    return [
      SizedBox(height: 20.h),

      // Submit Button
      SizedBox(
        width: double.infinity,
        height: 48.h,
        child: ElevatedButton(
          key: ValueKey(
            _creating ? 'business-create-submit' : 'business-update-submit',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: isDark ? const Color(0xFF111827) : Colors.white,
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
                    color: isDark ? const Color(0xFF111827) : Colors.white,
                  ),
                )
              : Text(
                  _creating
                      ? AppStringsCatalog08.createBusiness.tr(context)
                      : AppStringsCatalog02.saveChanges.tr(context),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    ];
  }
}
