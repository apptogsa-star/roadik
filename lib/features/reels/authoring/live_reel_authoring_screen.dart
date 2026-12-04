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
import 'package:roadik/core/widgets/roadik_object_dropdown.dart';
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
    this.initialMedia,
  });

  final String? reelId;
  final bool embedded;
  final ReelAuthoringApi? api;
  final DiscoveryApi? discoveryApi;
  final OwnerPortalApi? portalApi;
  final BillingApi? billingApi;
  final List<XFile>? initialMedia;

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
  final _scrollController = ScrollController();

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
  bool _savedAsDraftDueToLimit = false;
  String? _createdDraftId;
  String? _successMessage;
  String? _error;

  bool get _editing => widget.reelId?.isNotEmpty == true;

  @override
  void initState() {
    super.initState();
    if (widget.initialMedia != null && widget.initialMedia!.isNotEmpty) {
      _media = List<XFile>.from(widget.initialMedia!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _caption.dispose();
    _price.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (_scrollController.offset <= 0) return;
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _refreshSubscription() async {
    if (_editing || !AppPreferences().isLoggedIn) return;
    try {
      final latest = await _billingApi.getSubscription();
      if (mounted) {
        _updateAuthoringState(() => _subscription = latest);
      }
    } catch (_) {
      // Best-effort refresh; keep current subscription display on failure.
    }
  }

  void _resetForNewReel() {
    _caption.clear();
    _price.clear();
    _updateAuthoringState(() {
      _media = const [];
      _categoryId = null;
      _selectedMainCategory = null;
      _selectedSubCategory = null;
      _make = null;
      _model = null;
      _generation = null;
      _trim = null;
      _year = null;
      _mileageBand = null;
      _models = const [];
      _generations = const [];
      _trims = const [];
      _createdDraftId = null;
      _successMessage = null;
      _error = null;
      _upgradeRequired = false;
      _savedAsDraftDueToLimit = false;
    });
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
Widget _catalogDropdown({
    required List<ReelCatalogOption> items,
    required ReelCatalogOption? value,
    required String hint,
    required ValueChanged<ReelCatalogOption?> onChanged,
  }) {
    return RoadikObjectDropdown<ReelCatalogOption>(
      items: items,
      value: value,
      hint: hint,
      enabled: !_working,
      keyOf: (item) => item.id.toString(),
      labelOf: (item) => item.label,
      fillColor: const Color(0xFF1B202B),
      borderColor: const Color(0xFF2B3344),
      onChanged: onChanged,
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
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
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

    if (_createdDraftId != null) {
      return Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48.h,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white : c.textPrimary,
                  side: BorderSide(
                    color: isDark ? Colors.white24 : c.border,
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                ),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.myReels),
                icon: Icon(
                  Icons.video_library_outlined,
                  size: 16.sp,
                  color: isDark ? Colors.white : c.textPrimary,
                ),
                label: Text(
                  _t(AppStringsCatalog02.myReels),
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : c.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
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
                onPressed: _upgradeRequired
                    ? () => Navigator.pushNamed(
                        context,
                        AppRoutes.plansAndPricing,
                      )
                    : _resetForNewReel,
                icon: Icon(
                  _upgradeRequired
                      ? Icons.workspace_premium_outlined
                      : Icons.add_rounded,
                  size: 17.sp,
                  color: publishFg,
                ),
                label: Text(
                  _upgradeRequired
                      ? _t(AppStringsCatalog07.viewPlans)
                      : _t(AppStringsCatalog11.newReel),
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
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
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
            constraints: BoxConstraints(minHeight: 156.h),
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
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
                      ? (_mediaType == ReelMediaType.video
                            ? (isAr
                                  ? '${_media.length} فيديو جاهز'
                                  : '${_media.length} ${_media.length == 1 ? 'video ready' : 'videos ready'}')
                            : (isAr
                                  ? '${_media.length} ${_media.length == 1 ? 'صورة تم اختيارها' : 'صور تم اختيارها'}'
                                  : '${_media.length} ${_media.length == 1 ? 'photo selected' : 'photos selected'}'))
                      : (_mediaType == ReelMediaType.video
                            ? (isAr
                                  ? 'اضغط لاختيار فيديو للريل'
                                  : 'Tap to choose a reel video')
                            : (isAr
                                  ? 'اضغط لاختيار مجموعة صور'
                                  : 'Tap to choose photos')),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  _media.isNotEmpty
                      ? (isAr
                            ? 'اضغط هنا للتغيير أو الاستبدال'
                            : 'Tap here to change or replace')
                      : (_mediaType == ReelMediaType.video
                            ? (isAr
                                  ? 'MP4, MOV (بحد أقصى 60 ثانية)'
                                  : 'MP4, MOV (max 60 seconds)')
                            : (isAr
                                  ? 'JPG, PNG (حتى 10 صور متتابعة)'
                                  : 'JPG, PNG (up to 10 photos)')),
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

  Widget _topicChip({
    required String label,
    required bool selected,
    required VoidCallback? onTap,
    IconData? icon,
  }) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final activeColor = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final idleText = isDark ? Colors.white70 : c.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: selected
              ? (isDark
                    ? const Color(0xFF1E2330)
                    : AppColors.roadikRed.withValues(alpha: 0.08))
              : (isDark ? const Color(0xFF161922) : c.surfaceSecondary),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: selected
                ? activeColor
                : (isDark ? const Color(0xFF262C3A) : c.border),
            width: selected ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14.sp, color: selected ? activeColor : idleText),
              SizedBox(width: 4.w),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? (isDark ? Colors.white : c.textPrimary)
                    : idleText,
                fontSize: 11.sp,
                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isVehicleCategory(DiscoveryCategory cat) =>
      cat.requiresVehicleFields ||
      cat.slug == 'vehicles' ||
      cat.id?.toString() == '1';

  Widget _buildContentTypeSelector() {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final main = _selectedMainCategory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // [عام] + الفئات القادمة من الباك إند، متجاورة وتنزل لسطر جديد بدل التمرير
        Wrap(
          spacing: 6.w,
          runSpacing: 6.h,
          children: [
            _topicChip(
              label: isAr ? 'عام' : 'General',
              icon: Icons.public_rounded,
              selected: main == null,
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
            ),
            for (final cat in _categories)
              _topicChip(
                label: cat.name,
                icon: _iconForCategory(cat),
                selected: main?.id == cat.id,
                onTap: _working
                    ? null
                    : () {
                        final isVehicles = _isVehicleCategory(cat);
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
              ),
          ],
        ),

        // الفئات الفرعية (نوع الإعلان / نوع الخدمة) من الباك إند
        if (main != null && main.children.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Text(
            _isVehicleCategory(main)
                ? (isAr ? 'نوع الإعلان' : 'Listing Type')
                : (isAr ? 'نوع الخدمة' : 'Service Type'),
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              for (final sub in main.children)
                _topicChip(
                  label: sub.name,
                  selected: _selectedSubCategory?.id == sub.id,
                  onTap: _working
                      ? null
                      : () {
                          _updateAuthoringState(() {
                            _selectedSubCategory = sub;
                            _categoryId = sub.id;
                          });
                        },
                ),
            ],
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
        backBtn: !widget.embedded && Navigator.canPop(context),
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
    final isDark = c.isDark;

    final usage = subscription?.usage ?? const {};
    final effectivePlan = subscription?.effectivePlan ?? const {};

    final rawUsed = usage['listings_used'] ?? usage['active_listings'];
    final usedCount = int.tryParse(rawUsed?.toString() ?? '') ?? 0;
    final usedStr = rawUsed?.toString() ?? '0';
    final rawLimit = usage['listings_limit'];
    final limitCount = rawLimit == null
        ? null
        : int.tryParse(rawLimit.toString());
    final isUnlimited = limitCount == null;
    final limitStr = isUnlimited
        ? _t(AppStringsCatalog11.unlimitedListings)
        : limitCount.toString();

    final rawRemaining = usage['listings_remaining'] ?? usage['remaining'];
    final remaining = isUnlimited
        ? null
        : (rawRemaining != null
                  ? (int.tryParse(rawRemaining.toString()) ?? 0)
                  : (limitCount - usedCount))
              .clamp(0, limitCount > 0 ? limitCount : 0);
    final isAtLimit =
        !isUnlimited && (usage['at_limit'] == true || (remaining ?? 0) <= 0);
    final progress = isUnlimited
        ? 0.0
        : (limitCount <= 0 ? 1.0 : (usedCount / limitCount).clamp(0.0, 1.0));

    final badge =
        effectivePlan['badge']?.toString() ?? _t(AppStringsCatalog11.freeBadge);
    final planName =
        effectivePlan['name']?.toString() ??
        (subscription?.onIncludedPlan == true
            ? _t(AppStringsCatalog11.includedBusinessPlan)
            : _t(AppStringsCatalog11.currentPlan));
    final isFreePlan =
        subscription?.onIncludedPlan == true ||
        badge.contains('مجاني') ||
        badge.toLowerCase().contains('free');

    const amberAccent = Color(0xFFF59E0B);
    const emeraldAccent = Color(0xFF10B981);
    final statusColor = isAtLimit ? amberAccent : emeraldAccent;

    final String? quotaCaption = isUnlimited
        ? null
        : isAtLimit
        ? _t(
            isFreePlan
                ? AppStringsCatalog11.freePlanLimitReached
                : AppStringsCatalog11.planLimitReached,
          )
        : _t(
            AppStringsCatalog11.remainingListingsToPublish,
          ).replaceFirst('{count}', '$remaining');

    return Container(
      key: const ValueKey('authoring-listing-usage-card'),
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14171E) : c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isAtLimit
              ? amberAccent.withValues(alpha: isDark ? 0.4 : 0.5)
              : (isDark ? const Color(0xFF262C3A) : c.border),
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
                      '$usedStr / $limitStr',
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
                        decoration: BoxDecoration(
                          color: statusColor,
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
          if (!isUnlimited) ...[
            SizedBox(height: 10.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4.h,
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.07),
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              ),
            ),
            if (quotaCaption != null) ...[
              SizedBox(height: 7.h),
              Text(
                quotaCaption,
                key: const ValueKey('authoring-quota-caption'),
                style: TextStyle(
                  color: isAtLimit
                      ? (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309))
                      : (isDark ? Colors.white60 : c.textSecondary),
                  fontSize: 11.5.sp,
                  height: 1.35,
                  fontWeight: isAtLimit ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ],
          SizedBox(height: 12.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              alignment: WrapAlignment.end,
              children: [
                if (isAtLimit)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: const ValueKey('authoring-upgrade-plan-btn'),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.plansAndPricing,
                      ),
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 7.h,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.roadikYellow.withValues(alpha: 0.14)
                              : AppColors.roadikRed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: isDark
                                ? AppColors.roadikYellow.withValues(alpha: 0.45)
                                : AppColors.roadikRed.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          _t(AppStringsCatalog07.viewPlans),
                          style: TextStyle(
                            color: isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                Material(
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
              ],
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
      final msg = _t(AppStringsCatalog08.chooseCategory);
      AppToast.showWarning(context, msg);
      _updateAuthoringState(() => _error = msg);
      return;
    }
    if (_kind == ReelContentKind.commercial && _make == null) {
      final msg = _t(AppStringsCatalog08.chooseMake);
      AppToast.showWarning(context, msg);
      _updateAuthoringState(() => _error = msg);
      return;
    }

    _updateAuthoringState(() {
      _working = true;
      _workingStep = _t(AppStringsCatalog08.mediaUploadProgress);
      _error = null;
      _successMessage = null;
      _savedAsDraftDueToLimit = false;
      _upgradeRequired = false;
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
            final limitNotice = _t(AppStringsCatalog11.savedAsDraftDueToLimit);
            AppToast.showWarning(context, limitNotice);
            _updateAuthoringState(() {
              _error = null;
              _successMessage = limitNotice;
              _savedAsDraftDueToLimit = true;
              _upgradeRequired = true;
              _createdDraftId = reel.id;
            });
            _scrollToTop();
            _refreshSubscription();
          }
          return;
        }
        await _portal.publishCreatedReel(reel.id, canPublish: reel.canPublish);
      }

      if (!mounted) return;
      final successText = _t(
        publish
            ? AppStringsCatalog08.reelPublished
            : AppStringsCatalog08.reelDraftCreated,
      );
      AppToast.showSuccess(context, successText);
      if (widget.embedded) {
        _updateAuthoringState(() {
          _createdDraftId = reel.id;
          _successMessage = successText;
          _savedAsDraftDueToLimit = false;
        });
        _scrollToTop();
        _refreshSubscription();
        return;
      }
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
        final message = _errorText(error);
        AppToast.showError(context, message);
        _updateAuthoringState(() {
          _error = message;
          _upgradeRequired = error is ApiException && error.upgradeHint;
        });
        _scrollToTop();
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
              _catalogDropdown(
                items: _makes,
                value: _make,
                hint: _t(AppStringsCatalog08.chooseMake),
                onChanged: (val) {
                  if (val != null) _loadModels(val);
                },
              ),
              SizedBox(height: 10.h),

              // Model
              if (_models.isNotEmpty) ...[
                _catalogDropdown(
                  items: _models,
                  value: _model,
                  hint: _t(AppStringsCatalog08.chooseModel),
                  onChanged: (val) {
                    if (val != null) _loadGenerations(val);
                  },
                ),
                SizedBox(height: 10.h),
              ],

              // Generation
              if (_generations.isNotEmpty) ...[
                _catalogDropdown(
                  items: _generations,
                  value: _generation,
                  hint: _t(AppStringsCatalog08.chooseGeneration),
                  onChanged: (val) {
                    if (val != null) _loadTrims(val);
                  },
                ),
                SizedBox(height: 10.h),
              ],

              // Trim
              if (_trims.isNotEmpty) ...[
                _catalogDropdown(
                  items: _trims,
                  value: _trim,
                  hint: _t(AppStringsCatalog08.chooseTrim),
                  onChanged: (val) => _updateAuthoringState(() => _trim = val),
                ),
                SizedBox(height: 10.h),
              ],

              // Year & Mileage Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_years.isNotEmpty) ...[
                    Expanded(
                      child: _catalogDropdown(
                        items: _years,
                        value: _years
                            .where(
                              (item) => item.id.toString() == _year?.toString(),
                            )
                            .firstOrNull,
                        hint: _t(AppStringsCatalog08.chooseYear),
                        onChanged: (val) => _updateAuthoringState(
                          () => _year =
                              int.tryParse(val?.label ?? '') ?? val?.id,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                  ],
                  if (_mileages.isNotEmpty)
                    Expanded(
                      child: _catalogDropdown(
                        items: _mileages,
                        value: _mileages
                            .where(
                              (item) => item.id.toString() == _mileageBand,
                            )
                            .firstOrNull,
                        hint: _t(AppStringsCatalog08.mileageBand),
                        onChanged: (val) => _updateAuthoringState(
                          () => _mileageBand = val?.id.toString(),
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
                    suffixText:
                        Localizations.localeOf(context).languageCode == 'ar'
                        ? 'ج.م'
                        : 'EGP',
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
                RoadikObjectDropdown<DiscoveryCategory>(
                  items: _categories,
                  value: _selectedMainCategory ??
                      _categories
                          .where(
                            (item) =>
                                item.id == _categoryId ||
                                item.children.any((c) => c.id == _categoryId),
                          )
                          .firstOrNull,
                  hint: _t(AppStringsCatalog08.chooseCategory),
                  enabled: !_working,
                  keyOf: (cat) => cat.id?.toString() ?? cat.slug,
                  labelOf: (cat) => cat.name,
                  fillColor: const Color(0xFF1B202B),
                  borderColor: const Color(0xFF2B3344),
                  onChanged: (cat) {
                    _updateAuthoringState(() {
                      _selectedMainCategory = cat;
                      _selectedSubCategory = null;
                      _categoryId = cat?.id;
                    });
                  },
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
                  RoadikObjectDropdown<DiscoveryCategory>(
                    items: _selectedMainCategory!.children,
                    value: _selectedSubCategory,
                    hint: isAr
                        ? 'اختر الفئة الفرعية (اختياري)'
                        : 'Choose sub-category (optional)',
                    enabled: !_working,
                    allowClear: true,
                    keyOf: (sub) => sub.id?.toString() ?? sub.slug,
                    labelOf: (sub) => sub.name,
                    fillColor: const Color(0xFF1B202B),
                    borderColor: const Color(0xFF2B3344),
                    onChanged: (sub) {
                      _updateAuthoringState(() {
                        _selectedSubCategory = sub;
                        _categoryId = sub?.id ?? _selectedMainCategory?.id;
                      });
                    },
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
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final textColor = isDark ? Colors.white : c.textPrimary;
    final accentActionColor = isDark
        ? AppColors.roadikYellow
        : AppColors.roadikRed;

    return [
      if (_error != null)
        Container(
          margin: EdgeInsets.only(bottom: 14.h),
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: AppColors.roadikRed.withValues(alpha: isDark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.roadikRed.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.roadikRed,
                    size: 18.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12.sp,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              if (_upgradeRequired) ...[
                SizedBox(height: 8.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: accentActionColor,
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.plansAndPricing),
                    icon: Icon(Icons.workspace_premium_outlined, size: 15.sp),
                    label: Text(
                      _t(AppStringsCatalog07.viewPlans),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

      if (_successMessage != null)
        Container(
          key: const ValueKey('authoring-status-banner'),
          margin: EdgeInsets.only(bottom: 14.h),
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color:
                (_savedAsDraftDueToLimit
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFF10B981))
                    .withValues(alpha: isDark ? 0.14 : 0.09),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color:
                  (_savedAsDraftDueToLimit
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF10B981))
                      .withValues(alpha: 0.38),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _savedAsDraftDueToLimit
                        ? Icons.info_outline_rounded
                        : Icons.check_circle_rounded,
                    color: _savedAsDraftDueToLimit
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFF10B981),
                    size: 19.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      _successMessage!,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              if (_createdDraftId != null) ...[
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 6.h,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('authoring-open-my-reels'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: accentActionColor,
                        side: BorderSide(
                          color: accentActionColor.withValues(alpha: 0.5),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.myReels),
                      icon: Icon(Icons.video_library_outlined, size: 15.sp),
                      label: Text(
                        _t(AppStringsCatalog02.myReels),
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (_upgradeRequired)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: accentActionColor,
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 6.h,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.plansAndPricing,
                        ),
                        icon: Icon(
                          Icons.workspace_premium_outlined,
                          size: 15.sp,
                        ),
                        label: Text(
                          _t(AppStringsCatalog07.viewPlans),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      TextButton.icon(
                        key: const ValueKey('authoring-new-reel-btn'),
                        style: TextButton.styleFrom(
                          foregroundColor: isDark
                              ? Colors.white70
                              : c.textSecondary,
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 6.h,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: _resetForNewReel,
                        icon: Icon(Icons.add_rounded, size: 16.sp),
                        label: Text(
                          _t(AppStringsCatalog11.newReel),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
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
          backBtn: !widget.embedded && Navigator.canPop(context),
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
        appBar: MainAppbar(
          title: _t(AppStringsCatalog08.reelAuthoringTitle),
          backBtn: !widget.embedded && Navigator.canPop(context),
        ),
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
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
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
        backBtn: !widget.embedded && Navigator.canPop(context),
        showBottomBorder: true,
      ),
      body: Stack(
        children: [
          ListView(
            controller: _scrollController,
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
