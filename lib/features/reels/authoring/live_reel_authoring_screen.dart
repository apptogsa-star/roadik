import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/merchant_flow/billing/billing_api.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:roadik/features/reels/authoring/reel_authoring_api.dart';
import 'package:roadik/injection_container.dart';

class LiveReelAuthoringScreen extends StatefulWidget {
  const LiveReelAuthoringScreen({
    super.key,
    this.reelId,
    this.embedded = false,
    this.api,
    this.discoveryApi,
    this.portalApi,
    this.billingApi,
  });

  final String? reelId;
  final bool embedded;
  final ReelAuthoringApi? api;
  final DiscoveryApi? discoveryApi;
  final OwnerPortalApi? portalApi;
  final BillingApi? billingApi;

  @override
  State<LiveReelAuthoringScreen> createState() =>
      _LiveReelAuthoringScreenState();
}

class _LiveReelAuthoringScreenState extends State<LiveReelAuthoringScreen> {
  late final ReelAuthoringApi _api =
      widget.api ??
      (sl.isRegistered<ReelAuthoringApi>()
          ? sl<ReelAuthoringApi>()
          : ReelAuthoringApi(apiClient: sl<ApiClient>()));
  late final DiscoveryApi _discovery =
      widget.discoveryApi ?? sl<DiscoveryApi>();
  late final OwnerPortalApi _portal = widget.portalApi ?? sl<OwnerPortalApi>();
  late final BillingApi _billingApi =
      widget.billingApi ??
      (sl.isRegistered<BillingApi>()
          ? sl<BillingApi>()
          : BillingApi(apiClient: sl<ApiClient>()));

  final _caption = TextEditingController();
  final _price = TextEditingController();

  ReelContentKind _kind = ReelContentKind.general;
  ReelMediaType _mediaType = ReelMediaType.video;
  List<XFile> _media = const [];

  Object? _categoryId;
  DiscoveryCategory? _selectedMainCategory;
  DiscoveryCategory? _selectedSubCategory;
  ReelCatalogOption? _make;
  ReelCatalogOption? _model;
  ReelCatalogOption? _generation;
  ReelCatalogOption? _trim;
  Object? _year;
  String? _mileageBand;

  List<DiscoveryCategory> _categories = const [];
  List<ReelCatalogOption> _makes = const [];
  List<ReelCatalogOption> _models = const [];
  List<ReelCatalogOption> _generations = const [];
  List<ReelCatalogOption> _trims = const [];
  List<ReelCatalogOption> _years = const [];
  List<ReelCatalogOption> _mileages = const [];

  ManagedReel? _managed;
  BillingSubscription? _subscription;
  bool _loading = true;
  bool _working = false;
  String? _workingStep;
  bool _upgradeRequired = false;
  String? _createdDraftId;
  String? _successMessage;
  String? _error;

  bool get _editing => widget.reelId?.isNotEmpty == true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _caption.dispose();
    _price.dispose();
    super.dispose();
  }

  String _t(String key) => AppLocalizations.of(context)?.translate(key) ?? key;

  void _updateAuthoringState(VoidCallback update) => setState(update);

  @override
  Widget build(BuildContext context) => _buildAuthoringPage();


  // --- Merged from live_reel_authoring_upload_overlay.part.dart ---
List<Widget> _buildAuthoringUploadOverlay() {
    return [
      // ─── UPLOAD OVERLAY WITH PROPER CIRCLE PROGRESS ───────────────────
      if (_working)
        Container(
          color: Colors.black.withValues(alpha: 0.75),
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
              decoration: BoxDecoration(
                color: const Color(0xFF14171E),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: AppColors.roadikYellow.withValues(alpha: 0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 52.r,
                    height: 52.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 3.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.roadikYellow,
                      ),
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    _workingStep ?? _t(AppStringsCatalog08.mediaUploadProgress),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
  }

  // --- Merged from live_reel_authoring_actions.part.dart ---
Widget _buildDropdownContainer({required Widget child}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1B202B),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFF2B3344), width: 1.0),
      ),
      child: child,
    );
  }

  Widget _buildBottomActionButtons() {
    if (_editing) {
      return SizedBox(
        height: 48.h,
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            elevation: 0,
          ),
          onPressed: _working || !_managed!.canEdit ? null : _update,
          child: _working
              ? SizedBox(
                  width: 22.r,
                  height: 22.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.black,
                  ),
                )
              : Text(
                  _t(AppStringsCatalog02.saveChanges),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      );
    }

    final c = AppColors.of(context);
    final isDark = c.isDark;
    final publishBg = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final publishFg = isDark ? Colors.black : Colors.white;

    return Row(
      children: [
        // Button 1: حفظ كمسودة (Save Draft) - takes equal 50% width
        Expanded(
          child: SizedBox(
            height: 48.h,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark ? Colors.white70 : c.textPrimary,
                side: BorderSide(
                  color: isDark ? Colors.white24 : c.border,
                  width: 1.2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 8.w),
              ),
              onPressed: _working || _createdDraftId != null
                  ? null
                  : () => _save(publish: false),
              icon: Icon(
                Icons.save_outlined,
                size: 16.sp,
                color: isDark ? Colors.white70 : c.textPrimary,
              ),
              label: Text(
                _t(AppStringsCatalog08.saveDraft),
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : c.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),

        // Button 2: نشر الآن (Publish Now) - takes equal 50% width
        Expanded(
          child: SizedBox(
            height: 48.h,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: publishBg,
                foregroundColor: publishFg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 8.w),
              ),
              onPressed: _working || _createdDraftId != null
                  ? null
                  : () => _save(publish: true),
              icon: Icon(
                Icons.rocket_launch_rounded,
                size: 16.sp,
                color: publishFg,
              ),
              label: Text(
                _t(AppStringsCatalog02.publishNow),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: publishFg,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- Merged from live_reel_authoring_media.part.dart ---
Widget _buildMediaSection() {
    return Column(
      children: [
        // Pill Switcher [فيديو] | [الصور]
        Container(
          padding: EdgeInsets.all(4.r),
          decoration: BoxDecoration(
            color: const Color(0xFF1C212B),
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _working
                      ? null
                      : () => _updateAuthoringState(() {
                          _mediaType = ReelMediaType.video;
                          _media = const [];
                        }),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 7.h),
                    decoration: BoxDecoration(
                      color: _mediaType == ReelMediaType.video
                          ? Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.videocam_rounded,
                          size: 15.sp,
                          color: _mediaType == ReelMediaType.video
                              ? Colors.black
                              : Colors.white70,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          AppStringsCatalog08.video.tr(context),
                          style: TextStyle(
                            color: _mediaType == ReelMediaType.video
                                ? Colors.black
                                : Colors.white70,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: _working
                      ? null
                      : () => _updateAuthoringState(() {
                          _mediaType = ReelMediaType.photos;
                          _media = const [];
                        }),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 7.h),
                    decoration: BoxDecoration(
                      color: _mediaType == ReelMediaType.photos
                          ? Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.photo_library_rounded,
                          size: 15.sp,
                          color: _mediaType == ReelMediaType.photos
                              ? Colors.black
                              : Colors.white70,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          AppStringsCatalog08.photos.tr(context),
                          style: TextStyle(
                            color: _mediaType == ReelMediaType.photos
                                ? Colors.black
                                : Colors.white70,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),

        // Specs text
        Text(
          _mediaType == ReelMediaType.video
              ? AppStringsCatalog09.videoSpecsDesc.tr(context)
              : AppStringsCatalog09.photoGallerySpecsDesc.tr(context),
          style: TextStyle(color: Colors.grey, fontSize: 10.5.sp),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 12.h),

        // Dashed/Styled Upload Drop Zone
        GestureDetector(
          onTap: _working
              ? null
              : () => _mediaType == ReelMediaType.video
                    ? _pickVideo()
                    : _pickPhotos(),
          child: Container(
            height: 160.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF1B202B),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: _media.isNotEmpty
                    ? const Color(0xFF10B981)
                    : Colors.white24,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 50.r,
                  height: 50.r,
                  decoration: BoxDecoration(
                    color: _media.isNotEmpty
                        ? const Color(0xFF10B981).withValues(alpha: 0.15)
                        : const Color(0xFF262D3D),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _media.isNotEmpty
                          ? const Color(0xFF10B981)
                          : Colors.white12,
                    ),
                  ),
                  child: Icon(
                    _media.isNotEmpty
                        ? Icons.check_circle_rounded
                        : (_mediaType == ReelMediaType.video
                              ? Icons.videocam_outlined
                              : Icons.add_photo_alternate_outlined),
                    color: _media.isNotEmpty
                        ? const Color(0xFF10B981)
                        : AppColors.roadikYellow,
                    size: 26.sp,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  _media.isNotEmpty
                      ? '${_media.length} ${_mediaType == ReelMediaType.video ? "فيديو جاهز" : "صور تم اختيارها"}'
                      : (_mediaType == ReelMediaType.video
                            ? 'اضغط لاختيار فيديو للريل'
                            : 'اضغط لاختيار مجموعة صور'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  _media.isNotEmpty
                      ? 'اضغط هنا للتغيير أو الاستبدال'
                      : (_mediaType == ReelMediaType.video
                            ? 'MP4, MOV (بحد أقصى 60 ثانية)'
                            : 'JPG, PNG (حتى 10 صور متتابعة)'),
                  style: TextStyle(
                    color: _media.isNotEmpty
                        ? AppColors.roadikYellow
                        : Colors.grey,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- Merged from live_reel_authoring_content_type.part.dart ---
  // --- Dynamic Topic and Category Selector matching Web Parity (goroadik.com/dashboard/reels/create) ---
  IconData _iconForCategory(DiscoveryCategory cat) {
    final slug = cat.slug.toLowerCase();
    if (slug.contains('vehicle') || slug.contains('car') || cat.id == '1') {
      return Icons.directions_car_rounded;
    }
    if (slug.contains('maint') || slug.contains('repair')) {
      return Icons.build_circle_rounded;
    }
    if (slug.contains('roadside') || slug.contains('assist')) {
      return Icons.car_crash_rounded;
    }
    if (slug.contains('detail') || slug.contains('protect')) {
      return Icons.auto_awesome_rounded;
    }
    if (slug.contains('tire') || slug.contains('batter')) {
      return Icons.tire_repair_rounded;
    }
    return Icons.category_rounded;
  }

  Widget _buildContentTypeSelector() {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final activeColor = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final isGeneral = _selectedMainCategory == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Horizontal Scrollable Row: [عام] | [الفئات من الباك إند: معارض وسيارات، الصيانة، إلخ]
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              // زر عام (Globe Icon - مساوي لـ clearCategory() في الويب)
              InkWell(
                onTap: _working
                    ? null
                    : () {
                        _updateAuthoringState(() {
                          _selectedMainCategory = null;
                          _selectedSubCategory = null;
                          _categoryId = null;
                          _kind = ReelContentKind.general;
                        });
                      },
                borderRadius: BorderRadius.circular(12.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isGeneral
                        ? (isDark
                            ? const Color(0xFF1E2330)
                            : AppColors.roadikRed.withValues(alpha: 0.08))
                        : (isDark
                            ? const Color(0xFF161922)
                            : c.surfaceSecondary),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isGeneral
                          ? activeColor
                          : (isDark ? const Color(0xFF262C3A) : c.border),
                      width: isGeneral ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.public_rounded,
                        size: 18.sp,
                        color: isGeneral
                            ? activeColor
                            : (isDark ? Colors.white60 : c.textSecondary),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        isAr ? 'عام' : 'General',
                        style: TextStyle(
                          color: isGeneral
                              ? (isDark ? Colors.white : c.textPrimary)
                              : (isDark ? Colors.white70 : c.textSecondary),
                          fontSize: 12.sp,
                          fontWeight:
                              isGeneral ? FontWeight.bold : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // فاصل عمودي مطابق تماماً للويب
              Container(
                width: 1.w,
                height: 26.h,
                margin: EdgeInsets.symmetric(horizontal: 8.w),
                color: isDark ? const Color(0xFF2B3344) : c.border,
              ),

              // الفئات القادمة 100% ديناميكياً من الباك إند
              ..._categories.map((cat) {
                final isSelected = _selectedMainCategory?.id == cat.id;
                final isVehicles = cat.slug == 'vehicles' || cat.id == '1';

                return Padding(
                  padding: EdgeInsetsDirectional.only(end: 8.w),
                  child: InkWell(
                    onTap: _working
                        ? null
                        : () {
                            _updateAuthoringState(() {
                              _selectedMainCategory = cat;
                              if (cat.children.isNotEmpty) {
                                _selectedSubCategory = cat.children.first;
                                _categoryId = _selectedSubCategory!.id;
                              } else {
                                _selectedSubCategory = null;
                                _categoryId = cat.id;
                              }

                              if (isVehicles) {
                                _kind = ReelContentKind.commercial;
                                _loadVehicleCatalogs();
                              } else {
                                _kind = ReelContentKind.service;
                              }
                            });
                          },
                    borderRadius: BorderRadius.circular(12.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(
                          horizontal: 14.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark
                                ? const Color(0xFF1E2330)
                                : AppColors.roadikRed.withValues(alpha: 0.08))
                            : (isDark
                                ? const Color(0xFF161922)
                                : c.surfaceSecondary),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected
                              ? activeColor
                              : (isDark ? const Color(0xFF262C3A) : c.border),
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _iconForCategory(cat),
                            size: 18.sp,
                            color: isSelected
                                ? activeColor
                                : (isDark ? Colors.white60 : c.textSecondary),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            cat.name,
                            style: TextStyle(
                              color: isSelected
                                  ? (isDark ? Colors.white : c.textPrimary)
                                  : (isDark ? Colors.white70 : c.textSecondary),
                              fontSize: 12.sp,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),

        // 2. الفئات الفرعية (نوع الإعلان / نوع الخدمة) القادمة من الباك إند
        if (_selectedMainCategory != null &&
            _selectedMainCategory!.children.isNotEmpty) ...[
          SizedBox(height: 14.h),
          Text(
            _selectedMainCategory!.slug == 'vehicles' ||
                    _selectedMainCategory!.id == '1'
                ? (isAr ? 'نوع الإعلان' : 'Listing Type')
                : (isAr ? 'نوع الخدمة' : 'Service Type'),
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: _selectedMainCategory!.children.map((sub) {
                final isSubSelected = _selectedSubCategory?.id == sub.id;
                return Padding(
                  padding: EdgeInsetsDirectional.only(end: 8.w),
                  child: InkWell(
                    onTap: _working
                        ? null
                        : () {
                            _updateAuthoringState(() {
                              _selectedSubCategory = sub;
                              _categoryId = sub.id;
                            });
                          },
                    borderRadius: BorderRadius.circular(20.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(
                          horizontal: 14.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: isSubSelected
                            ? activeColor.withValues(alpha: isDark ? 0.2 : 0.12)
                            : (isDark
                                ? const Color(0xFF14171E)
                                : c.surfaceSecondary),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: isSubSelected
                              ? activeColor
                              : (isDark ? const Color(0xFF262C3A) : c.border),
                          width: isSubSelected ? 1.4 : 1.0,
                        ),
                      ),
                      child: Text(
                        sub.name,
                        style: TextStyle(
                          color: isSubSelected
                              ? (isDark ? AppColors.roadikYellow : activeColor)
                              : (isDark ? Colors.white70 : c.textSecondary),
                          fontSize: 11.5.sp,
                          fontWeight: isSubSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  // --- Merged from live_reel_authoring_shimmer.part.dart ---
Widget _buildAuthoringShimmer() {
    return Scaffold(
      backgroundColor: const Color(0xFF090A0E),
      appBar: MainAppbar(
        title: _t(
          _editing ? AppStringsCatalog02.editReel : AppStringsCatalog08.reelAuthoringTitle,
        ),
        showBottomBorder: true,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16.w,
          14.h,
          16.w,
          widget.embedded ? 120.h : 48.h,
        ),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // Content Type Card Shimmer
          _buildShimmerCard(
            children: [
              CustomShimmer.rectangular(
                height: 16.h,
                width: 140.w,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 14.h),
              for (var i = 0; i < 3; i++) ...[
                CustomShimmer.rectangular(
                  height: 52.h,
                  width: double.infinity,
                  shapeBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
                if (i < 2) SizedBox(height: 10.h),
              ],
            ],
          ),
          SizedBox(height: 14.h),

          // Media Dropzone Card Shimmer
          _buildShimmerCard(
            children: [
              CustomShimmer.rectangular(
                height: 16.h,
                width: 110.w,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 6.h),
              CustomShimmer.rectangular(
                height: 12.h,
                width: 200.w,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 14.h),
              CustomShimmer.rectangular(
                height: 120.h,
                width: double.infinity,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // Caption Card Shimmer
          _buildShimmerCard(
            children: [
              CustomShimmer.rectangular(
                height: 16.h,
                width: 90.w,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 14.h),
              CustomShimmer.rectangular(
                height: 70.h,
                width: double.infinity,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),

          // Action Buttons Shimmer
          Row(
            children: [
              Expanded(
                child: CustomShimmer.rectangular(
                  height: 48.h,
                  shapeBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 2,
                child: CustomShimmer.rectangular(
                  height: 48.h,
                  shapeBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerCard({required List<Widget> children}) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14171E) : c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : c.border,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  // --- Merged from live_reel_authoring_cards.part.dart ---
Widget _buildListingUsageCard(RoadikThemeColors c) {
    final subscription = _subscription;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = c.isDark;

    final usage = subscription?.usage ?? const {};
    final effectivePlan = subscription?.effectivePlan ?? const {};

    final used = usage['listings_used'] ?? usage['active_listings'] ?? '1';
    final limit = usage['listings_limit'];
    final limitStr = (limit == null || limit == 0)
        ? (isAr ? 'غير محدود' : 'Unlimited')
        : limit.toString();

    final badge =
        effectivePlan['badge']?.toString() ?? (isAr ? 'مجاني' : 'Free');
    final planName =
        effectivePlan['name']?.toString() ??
        (subscription?.onIncludedPlan == true
            ? (isAr ? 'باقة الأعمال المضمّنة' : 'Included Business Plan')
            : (isAr ? 'الخطة الحالية' : 'Current Plan'));

    return Container(
      key: const ValueKey('authoring-listing-usage-card'),
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14171E) : c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : c.border,
          width: 1.0,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _t(AppStringsCatalog09.adUsage),
                      style: TextStyle(
                        color: isDark ? Colors.white60 : c.textSecondary,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '$used / $limitStr',
                      style: TextStyle(
                        color: isDark ? Colors.white : c.textPrimary,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.5.h,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF181B22)
                        : const Color(0xFFF4F4F6),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF2E3545)
                          : const Color(0xFFE4E4E7),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: Text(
                          badge.isNotEmpty
                              ? (planName.isNotEmpty
                                    ? '$badge · $planName'
                                    : badge)
                              : planName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? Colors.white70 : c.textPrimary,
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Align(
            alignment: isAr ? Alignment.centerLeft : Alignment.centerRight,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey('authoring-view-limits-btn'),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.planAndLimits),
                borderRadius: BorderRadius.circular(10.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF22252E)
                        : const Color(0xFFF4F4F6),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF333846)
                          : const Color(0xFFD4D4D8),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        size: 15.sp,
                        color: isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        _t(AppStringsCatalog09.viewLimits),
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    final c = AppColors.of(context);
    final isDark = c.isDark;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14171E) : c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : c.border,
          width: 1.0,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isDark ? Colors.white : c.textPrimary,
              fontSize: 14.5.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: 3.h),
            Text(
              subtitle,
              style: TextStyle(
                color: isDark ? Colors.grey : c.textSecondary,
                fontSize: 11.sp,
              ),
            ),
          ],
          SizedBox(height: 14.h),
          child,
        ],
      ),
    );
  }

  // --- Merged from live_reel_authoring_submit.part.dart ---
Future<void> _pickPhotos() async {
    final files = await ImagePicker().pickMultiImage(imageQuality: 92);
    if (files.isEmpty || !mounted) return;
    _updateAuthoringState(() {
      _mediaType = ReelMediaType.photos;
      _media = files;
    });
  }

  Future<void> _pickVideo() async {
    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    _updateAuthoringState(() {
      _mediaType = ReelMediaType.video;
      _media = [file];
    });
  }

  Future<void> _save({required bool publish}) async {
    if (_working || _editing || _createdDraftId != null) return;
    if (_media.isEmpty) {
      AppToast.showWarning(context, _t(AppStringsCatalog08.chooseRequiredMedia));
      return;
    }
    if (_kind == ReelContentKind.service && _categoryId == null) {
      _updateAuthoringState(() => _error = _t(AppStringsCatalog08.chooseCategory));
      return;
    }
    if (_kind == ReelContentKind.commercial && _make == null) {
      _updateAuthoringState(() => _error = _t(AppStringsCatalog08.chooseMake));
      return;
    }

    _updateAuthoringState(() {
      _working = true;
      _workingStep = _t(AppStringsCatalog08.mediaUploadProgress);
      _error = null;
      _successMessage = null;
    });

    final tokens = <String>[];
    ManagedReel? createdReel;
    try {
      for (var i = 0; i < _media.length; i++) {
        final file = _media[i];
        if (mounted) {
          _updateAuthoringState(() {
            _workingStep =
                '${_t(AppStringsCatalog08.mediaUploadProgress)} (${i + 1}/${_media.length})';
          });
        }
        tokens.add(await _api.uploadMedia(file, _mediaType));
      }

      if (mounted) {
        _updateAuthoringState(() => _workingStep = _t(AppStringsCatalog08.saving));
      }

      final input = ReelDraftInput(
        kind: _kind,
        mediaType: _mediaType,
        photoTokens: _mediaType == ReelMediaType.photos ? tokens : const [],
        videoToken: _mediaType == ReelMediaType.video ? tokens.single : null,
        caption: _caption.text,
        categoryId: _categoryId,
        makeId: _make?.id,
        modelId: _model?.id,
        generationId: _generation?.id,
        trimId: _trim?.id,
        year: _year,
        mileageBand: _mileageBand,
        price: _price.text.trim().isEmpty ? null : _price.text.trim(),
      );

      final reel = await _api.createDraft(input);
      createdReel = reel;

      if (publish) {
        if (!reel.canPublish) {
          if (mounted) {
            _updateAuthoringState(() {
              _error = _t(AppStringsCatalog08.reelDraftCreated);
              _upgradeRequired = true;
              _createdDraftId = reel.id;
            });
          }
          return;
        }
        await _portal.publishCreatedReel(reel.id, canPublish: reel.canPublish);
      }

      if (!mounted) return;
      if (widget.embedded) {
        _updateAuthoringState(() {
          _createdDraftId = reel.id;
          _successMessage = _t(
            publish ? AppStringsCatalog08.reelPublished : AppStringsCatalog08.reelDraftCreated,
          );
        });
        return;
      }
      AppToast.showSuccess(
        context,
        _t(publish ? AppStringsCatalog08.reelPublished : AppStringsCatalog08.reelDraftCreated),
      );
      Navigator.pop(context, reel.id);
    } catch (error) {
      if (createdReel == null) {
        for (final token in tokens) {
          try {
            await _api.discardMedia(token: token);
          } catch (_) {
            // Keep original error; cleanup is best effort.
          }
        }
      }
      if (mounted) {
        _updateAuthoringState(() {
          _error = _errorText(error);
          _upgradeRequired = error is ApiException && error.upgradeHint;
        });
      }
    } finally {
      if (mounted) {
        _updateAuthoringState(() {
          _working = false;
          _workingStep = null;
        });
      }
    }
  }

  Future<void> _update() async {
    if (_working || !_managed!.canEdit) return;
    _updateAuthoringState(() {
      _working = true;
      _workingStep = _t(AppStringsCatalog08.saving);
      _error = null;
    });
    try {
      await _api.update(_managed!.id, {'caption': _caption.text.trim()});
      if (mounted) Navigator.pop(context, _managed!.id);
    } catch (error) {
      if (mounted) {
        _updateAuthoringState(() {
          _error = _errorText(error);
          _upgradeRequired = error is ApiException && error.upgradeHint;
        });
      }
    } finally {
      if (mounted) {
        _updateAuthoringState(() {
          _working = false;
          _workingStep = null;
        });
      }
    }
  }

  String _errorText(Object error) {
    final apiError = error is DioException
        ? ApiResponseParser.exceptionFromDio(error)
        : error;
    if (apiError is ApiException) {
      return [
        apiError.message,
        if (apiError.upgradeHint) _t(AppStringsCatalog07.viewPlans),
      ].join('\n');
    }
    if (apiError is StateError) return apiError.message;
    if (apiError is FormatException) return apiError.message;
    return apiError.toString();
  }

  // --- Merged from live_reel_authoring_catalog.part.dart ---
Future<void> _load() async {
    if (!AppPreferences().isLoggedIn) {
      if (mounted) _updateAuthoringState(() => _loading = false);
      return;
    }
    _updateAuthoringState(() {
      _loading = true;
      _error = null;
    });
    try {
      final locale = AppPreferences().getString('locale_code') ?? 'ar';
      final results = await Future.wait([
        _discovery.getCategories(locale: locale),
        if (_editing)
          _api.getManage(widget.reelId!)
        else
          _billingApi
              .getSubscription()
              .then<dynamic>((v) => v)
              .catchError((_) => null),
      ]);
      _categories = results[0] as List<DiscoveryCategory>;
      if (_editing) {
        _managed = results[1] as ManagedReel;
        _caption.text = _managed!.data['caption']?.toString() ?? '';
        _price.text = _managed!.data['price']?.toString() ?? '';
        final catId = _managed!.data['category_id']?.toString();
        if (catId != null) {
          _categoryId = catId;
          for (final cat in _categories) {
            if (cat.id == catId) {
              _selectedMainCategory = cat;
              _selectedSubCategory = null;
              break;
            }
            final sub =
                cat.children.where((c) => c.id == catId).firstOrNull;
            if (sub != null) {
              _selectedMainCategory = cat;
              _selectedSubCategory = sub;
              break;
            }
          }
        }
      } else {
        _subscription = results[1] as BillingSubscription?;
      }
    } catch (error) {
      _error = _errorText(error);
    } finally {
      if (mounted) _updateAuthoringState(() => _loading = false);
    }
  }

  List<DiscoveryCategory> get _flatCategories {
    final result = <DiscoveryCategory>[];
    void visit(DiscoveryCategory node) {
      if (node.id != null) result.add(node);
      for (final child in node.children) {
        visit(child);
      }
    }

    for (final category in _categories) {
      visit(category);
    }
    return result;
  }

  Future<void> _loadVehicleCatalogs() async {
    if (_makes.isNotEmpty || _working) return;
    _updateAuthoringState(() {
      _working = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _api.vehicleOptions('makes'),
        _api.vehicleOptions('mileage-bands'),
      ]);
      if (mounted) {
        _updateAuthoringState(() {
          _makes = results[0];
          _mileages = results[1];
        });
      }
    } catch (error) {
      if (mounted) _updateAuthoringState(() => _error = _errorText(error));
    } finally {
      if (mounted) _updateAuthoringState(() => _working = false);
    }
  }

  Future<void> _loadModels(ReelCatalogOption make) async {
    _updateAuthoringState(() {
      _make = make;
      _model = null;
      _generation = null;
      _trim = null;
      _models = [];
      _generations = [];
      _trims = [];
    });
    try {
      final items = await _api.vehicleOptions(
        'models',
        query: {'make_id': make.id},
      );
      if (mounted) _updateAuthoringState(() => _models = items);
    } catch (error) {
      if (mounted) _updateAuthoringState(() => _error = _errorText(error));
    }
  }

  Future<void> _loadGenerations(ReelCatalogOption model) async {
    _updateAuthoringState(() {
      _model = model;
      _generation = null;
      _trim = null;
      _generations = [];
      _trims = [];
    });
    try {
      final items = await _api.vehicleOptions(
        'generations',
        query: {'model_id': model.id},
      );
      if (mounted) _updateAuthoringState(() => _generations = items);
    } catch (error) {
      if (mounted) _updateAuthoringState(() => _error = _errorText(error));
    }
  }

  Future<void> _loadTrims(ReelCatalogOption generation) async {
    _updateAuthoringState(() {
      _generation = generation;
      _trim = null;
      _trims = [];
    });
    try {
      final results = await Future.wait([
        _api.vehicleOptions('trims', query: {'generation_id': generation.id}),
        _api.vehicleOptions('years', query: {'generation_id': generation.id}),
      ]);
      if (mounted) {
        _updateAuthoringState(() {
          _trims = results[0];
          _years = results[1];
        });
      }
    } catch (error) {
      if (mounted) _updateAuthoringState(() => _error = _errorText(error));
    }
  }

  // --- Merged from live_reel_authoring_vehicle_fields.part.dart ---
List<Widget> _buildAuthoringVehicleFields(
    RoadikThemeColors c,
    List<DiscoveryCategory> categories,
    bool isAr,
  ) {
    return [
      // ─── CARD 5: VEHICLE DETAILS (تفاصيل المركبة) ────────────────
      if (!_editing && _kind == ReelContentKind.commercial) ...[
        _buildCard(
          title: AppStringsCatalog09.isPostAboutVehicle.tr(context),
          subtitle: AppStringsCatalog09.vehicleDetailsOptionalDesc.tr(context),
          child: Column(
            children: [
              // Make
              _buildDropdownContainer(
                child: DropdownButton<ReelCatalogOption>(
                  value: _make,
                  hint: Text(
                    _t(AppStringsCatalog08.chooseMake),
                    style: TextStyle(color: Colors.white38, fontSize: 12.sp),
                  ),
                  isExpanded: true,
                  dropdownColor: const Color(0xFF14171E),
                  underline: const SizedBox.shrink(),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.roadikYellow,
                  ),
                  style: TextStyle(color: Colors.white, fontSize: 13.sp),
                  items: _makes
                      .map(
                        (m) => DropdownMenuItem(value: m, child: Text(m.label)),
                      )
                      .toList(),
                  onChanged: _working
                      ? null
                      : (val) {
                          if (val != null) _loadModels(val);
                        },
                ),
              ),
              SizedBox(height: 10.h),

              // Model
              if (_models.isNotEmpty) ...[
                _buildDropdownContainer(
                  child: DropdownButton<ReelCatalogOption>(
                    value: _model,
                    hint: Text(
                      _t(AppStringsCatalog08.chooseModel),
                      style: TextStyle(color: Colors.white38, fontSize: 12.sp),
                    ),
                    isExpanded: true,
                    dropdownColor: const Color(0xFF14171E),
                    underline: const SizedBox.shrink(),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.roadikYellow,
                    ),
                    style: TextStyle(color: Colors.white, fontSize: 13.sp),
                    items: _models
                        .map(
                          (m) =>
                              DropdownMenuItem(value: m, child: Text(m.label)),
                        )
                        .toList(),
                    onChanged: _working
                        ? null
                        : (val) {
                            if (val != null) _loadGenerations(val);
                          },
                  ),
                ),
                SizedBox(height: 10.h),
              ],

              // Generation
              if (_generations.isNotEmpty) ...[
                _buildDropdownContainer(
                  child: DropdownButton<ReelCatalogOption>(
                    value: _generation,
                    hint: Text(
                      _t(AppStringsCatalog08.chooseGeneration),
                      style: TextStyle(color: Colors.white38, fontSize: 12.sp),
                    ),
                    isExpanded: true,
                    dropdownColor: const Color(0xFF14171E),
                    underline: const SizedBox.shrink(),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.roadikYellow,
                    ),
                    style: TextStyle(color: Colors.white, fontSize: 13.sp),
                    items: _generations
                        .map(
                          (g) =>
                              DropdownMenuItem(value: g, child: Text(g.label)),
                        )
                        .toList(),
                    onChanged: _working
                        ? null
                        : (val) {
                            if (val != null) _loadTrims(val);
                          },
                  ),
                ),
                SizedBox(height: 10.h),
              ],

              // Trim
              if (_trims.isNotEmpty) ...[
                _buildDropdownContainer(
                  child: DropdownButton<ReelCatalogOption>(
                    value: _trim,
                    hint: Text(
                      _t(AppStringsCatalog08.chooseTrim),
                      style: TextStyle(color: Colors.white38, fontSize: 12.sp),
                    ),
                    isExpanded: true,
                    dropdownColor: const Color(0xFF14171E),
                    underline: const SizedBox.shrink(),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.roadikYellow,
                    ),
                    style: TextStyle(color: Colors.white, fontSize: 13.sp),
                    items: _trims
                        .map(
                          (t) =>
                              DropdownMenuItem(value: t, child: Text(t.label)),
                        )
                        .toList(),
                    onChanged: _working
                        ? null
                        : (val) => _updateAuthoringState(() => _trim = val),
                  ),
                ),
                SizedBox(height: 10.h),
              ],

              // Year & Mileage Row
              Row(
                children: [
                  if (_years.isNotEmpty) ...[
                    Expanded(
                      child: _buildDropdownContainer(
                        child: DropdownButton<ReelCatalogOption>(
                          value: _years
                              .where(
                                (item) =>
                                    item.id.toString() == _year?.toString(),
                              )
                              .firstOrNull,
                          hint: Text(
                            _t(AppStringsCatalog08.chooseYear),
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 12.sp,
                            ),
                          ),
                          isExpanded: true,
                          dropdownColor: const Color(0xFF14171E),
                          underline: const SizedBox.shrink(),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.roadikYellow,
                          ),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                          ),
                          items: _years
                              .map(
                                (y) => DropdownMenuItem(
                                  value: y,
                                  child: Text(y.label),
                                ),
                              )
                              .toList(),
                          onChanged: _working
                              ? null
                              : (val) => _updateAuthoringState(
                                  () => _year =
                                      int.tryParse(val?.label ?? '') ?? val?.id,
                                ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                  ],
                  if (_mileages.isNotEmpty)
                    Expanded(
                      child: _buildDropdownContainer(
                        child: DropdownButton<ReelCatalogOption>(
                          value: _mileages
                              .where(
                                (item) => item.id.toString() == _mileageBand,
                              )
                              .firstOrNull,
                          hint: Text(
                            _t(AppStringsCatalog08.mileageBand),
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 12.sp,
                            ),
                          ),
                          isExpanded: true,
                          dropdownColor: const Color(0xFF14171E),
                          underline: const SizedBox.shrink(),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.roadikYellow,
                          ),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                          ),
                          items: _mileages
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(m.label),
                                ),
                              )
                              .toList(),
                          onChanged: _working
                              ? null
                              : (val) => _updateAuthoringState(
                                  () => _mileageBand = val?.id.toString(),
                                ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 10.h),

              // Price Field
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B202B),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFF2B3344)),
                ),
                child: TextField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: Colors.white, fontSize: 13.sp),
                  decoration: InputDecoration(
                    hintText: _t(AppStringsCatalog08.priceOptional),
                    hintStyle: TextStyle(
                      color: Colors.white38,
                      fontSize: 12.sp,
                    ),
                    border: InputBorder.none,
                    suffixText: 'ج.م',
                    suffixStyle: TextStyle(
                      color: AppColors.roadikYellow,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20.h),
      ],
    ];
  }

  // --- Merged from live_reel_authoring_fields.part.dart ---
List<Widget> _buildAuthoringBasicFields(
    RoadikThemeColors c,
    List<DiscoveryCategory> categories,
    bool isAr,
  ) {
    return [
      // ─── LISTING USAGE CARD (استخدام الإعلانات - WEB PARITY) ─────
      if (!_editing && _subscription != null) _buildListingUsageCard(c),

      // ─── CARD 1: TOPIC / CONTENT TYPE (الموضوع - WEB PARITY) ─────
      if (!_editing) ...[
        _buildCard(
          title: isAr ? 'الموضوع' : 'Topic',
          subtitle: isAr
              ? 'اختياري. اتركه فارغًا لتحديث بسيط، أو اختر موضوعًا أدناه.'
              : 'Optional. Leave empty for a simple update, or select a topic below.',
          child: _buildContentTypeSelector(),
        ),
        SizedBox(height: 14.h),

        // ─── CARD 1.1: SERVICE CATEGORY (تصنيف الخدمة والفئة الفرعية - مباشرة تحت الموضوع) ─────
        if (_kind == ReelContentKind.service && _categories.isNotEmpty) ...[
          _buildCard(
            title: isAr ? 'تصنيف الخدمة' : 'Service Category',
            subtitle: isAr
                ? 'اختر الفئة الرئيسية والفئة الفرعية المناسبة للريل'
                : 'Select the main and sub category for your reel',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'الفئة الرئيسية' : 'Main Category',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6.h),
                _buildDropdownContainer(
                  child: DropdownButton<DiscoveryCategory>(
                    value: _selectedMainCategory ??
                        _categories
                            .where((item) =>
                                item.id == _categoryId ||
                                item.children.any((c) => c.id == _categoryId))
                            .firstOrNull,
                    hint: Text(
                      _t(AppStringsCatalog08.chooseCategory),
                      style: TextStyle(color: Colors.white38, fontSize: 12.sp),
                    ),
                    isExpanded: true,
                    dropdownColor: const Color(0xFF141720),
                    underline: const SizedBox.shrink(),
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.secondary,
                    ),
                    style: TextStyle(color: Colors.white, fontSize: 13.sp),
                    items: _categories
                        .map((cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat.name),
                            ))
                        .toList(),
                    onChanged: _working
                        ? null
                        : (cat) {
                            _updateAuthoringState(() {
                              _selectedMainCategory = cat;
                              _selectedSubCategory = null;
                              _categoryId = cat?.id;
                            });
                          },
                  ),
                ),
                if (_selectedMainCategory != null &&
                    _selectedMainCategory!.children.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  Text(
                    isAr ? 'الفئة الفرعية' : 'Sub-Category',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  _buildDropdownContainer(
                    child: DropdownButton<DiscoveryCategory>(
                      value: _selectedSubCategory,
                      hint: Text(
                        isAr
                            ? 'اختر الفئة الفرعية (اختياري)'
                            : 'Choose sub-category (optional)',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 12.sp,
                        ),
                      ),
                      isExpanded: true,
                      dropdownColor: const Color(0xFF141720),
                      underline: const SizedBox.shrink(),
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.secondary,
                      ),
                      style: TextStyle(color: Colors.white, fontSize: 13.sp),
                      items: _selectedMainCategory!.children
                          .map((sub) => DropdownMenuItem(
                                value: sub,
                                child: Text(sub.name),
                              ))
                          .toList(),
                      onChanged: _working
                          ? null
                          : (sub) {
                              _updateAuthoringState(() {
                                _selectedSubCategory = sub;
                                _categoryId =
                                    sub?.id ?? _selectedMainCategory?.id;
                              });
                            },
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 14.h),
        ],

        // ─── CARD 1.2: VEHICLE DETAILS (تفاصيل المركبة - مباشرة تحت الموضوع) ─────
        if (_kind == ReelContentKind.commercial) ...[
          ..._buildAuthoringVehicleFields(c, categories, isAr),
        ],

        // ─── CARD 2: MEDIA PICKER & DROP ZONE (وسائط الريل) ────────
        _buildCard(
          title: AppStringsCatalog08.reelMedia.tr(context),
          subtitle: AppStringsCatalog09.reelMediaDesc.tr(context),
          child: _buildMediaSection(),
        ),
        SizedBox(height: 14.h),
      ],

      // ─── CARD 3: CAPTION & DESCRIPTION (الوصف) ────────────────────
      _buildCard(
        title: _t(AppStringsCatalog08.reelCaption),
        subtitle: AppStringsCatalog09.tellPeopleReelTopic.tr(context),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: const Color(0xFF1B202B),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFF2B3344)),
          ),
          child: TextField(
            controller: _caption,
            maxLines: 4,
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            decoration: InputDecoration(
              hintText: AppStringsCatalog09.shortCaptionHint.tr(context),
              hintStyle: TextStyle(color: Colors.white38, fontSize: 12.sp),
              border: InputBorder.none,
            ),
          ),
        ),
      ),
      SizedBox(height: 14.h),
    ];
  }

  // --- Merged from live_reel_authoring_status.part.dart ---
List<Widget> _buildAuthoringStatusMessages() {
    return [
      // Error banner
      if (_error != null)
        Container(
          margin: EdgeInsets.only(bottom: 14.h),
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: AppColors.roadikRed.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.roadikRed.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: AppColors.roadikRed,
                size: 18.sp,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  _error!,
                  style: TextStyle(color: Colors.white, fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ),

      // Success banner
      if (_successMessage != null)
        Container(
          margin: EdgeInsets.only(bottom: 14.h),
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981)),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  _successMessage!,
                  style: TextStyle(color: Colors.white, fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ),

      // Draft created notification button
      if (_createdDraftId != null)
        Padding(
          padding: EdgeInsets.only(bottom: 14.h),
          child: SizedBox(
            height: 44.h,
            child: ElevatedButton.icon(
              key: const ValueKey('authoring-open-my-reels'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1C212B),
                foregroundColor: AppColors.roadikYellow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  side: const BorderSide(color: AppColors.roadikYellow),
                ),
              ),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.myReels),
              icon: const Icon(Icons.video_library_outlined),
              label: Text(
                _t(AppStringsCatalog02.myReels),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),

      // Upgrade required notice
      if (_upgradeRequired)
        Padding(
          padding: EdgeInsets.only(bottom: 14.h),
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.roadikYellow,
            ),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.plansAndPricing),
            icon: const Icon(Icons.star_rounded),
            label: Text(
              _t(AppStringsCatalog07.viewPlans),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
    ];
  }

  // --- Merged from live_reel_authoring_page.part.dart ---
Widget _buildAuthoringPage() {
    if (!AppPreferences().isLoggedIn) {
      return Scaffold(
        backgroundColor: const Color(0xFF090A0E),
        appBar: MainAppbar(
          title: _t(
            _editing ? AppStringsCatalog02.editReel : AppStringsCatalog08.reelAuthoringTitle,
          ),
          backBtn: Navigator.canPop(context),
        ),
        body: RoadikGuestPlaceholder(
          icon: Icons.video_call_rounded,
          title: AppStringsCatalog10.loginRequiredToPublishReel.tr(context),
          message: AppStringsCatalog10.loginToPublishSubtitle.tr(context),
          onLoggedIn: _load,
        ),
      );
    }

    if (_loading) {
      return _buildAuthoringShimmer();
    }

    if (_error != null && _categories.isEmpty && _makes.isEmpty && !_editing) {
      return Scaffold(
        backgroundColor: const Color(0xFF090A0E),
        appBar: MainAppbar(title: _t(AppStringsCatalog08.reelAuthoringTitle)),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.roadikRed,
                  size: 48.sp,
                ),
                SizedBox(height: 12.h),
                Text(
                  _error!,
                  style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  onPressed: _load,
                  child: Text(
                    AppStringsCatalog04.retry.tr(context),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final categories = _flatCategories;
    final c = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: c.bg,
      appBar: MainAppbar(
        title: _t(
          _editing ? AppStringsCatalog02.editReel : AppStringsCatalog08.reelAuthoringTitle,
        ),
        showBottomBorder: true,
      ),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              16.w,
              14.h,
              16.w,
              widget.embedded ? 12.h : 24.h,
            ),
            children: [
              ..._buildAuthoringStatusMessages(),

              ..._buildAuthoringBasicFields(c, categories, isAr),

              // ─── ACTION BUTTONS (أزرار التحكم بهوية روديك) ────────────────
              SafeArea(
                top: false,
                bottom: !widget.embedded,
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 10.h,
                    bottom: widget.embedded ? 8.h : 16.h,
                  ),
                  child: _buildBottomActionButtons(),
                ),
              ),
            ],
          ),

          ..._buildAuthoringUploadOverlay(),
        ],
      ),
    );
  }

  // ─── WIDGET BUILDERS ───────────────────────────────────────────────────────

}
