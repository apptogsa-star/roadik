import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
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
    this.initialIntent,
    this.initialCategory,
    this.initialMake,
    this.embedded = false,
    this.api,
    this.discoveryApi,
    this.portalApi,
    this.billingApi,
    this.initialMedia,
  });

  final String? reelId;
  final String? initialIntent;
  final String? initialCategory;
  final String? initialMake;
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
  bool _relatesToVehicle = false;
  bool _serviceReelsAwaitingVerification = false;
  String? _createdDraftId;
  String? _successMessage;
  String? _error;

  bool get _editing => widget.reelId?.isNotEmpty == true;
  bool get _isTopicLocked {
    if (!_editing) return false;
    final status =
        _managed?.data['status']?.toString().trim().toLowerCase() ?? '';
    return status.isNotEmpty && status != 'draft';
  }

  @override
  void initState() {
    super.initState();
    if (!_editing) {
      final intent = widget.initialIntent?.trim().toLowerCase();
      if (intent == 'service') {
        _kind = ReelContentKind.service;
      } else if (intent == 'sale' ||
          intent == 'commercial' ||
          intent == 'vehicle') {
        _kind = ReelContentKind.commercial;
      } else if (intent == 'general') {
        _kind = ReelContentKind.general;
      }
    }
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
                        AppBootstrapService
                                .instance
                                .isInAppBillingCheckoutEnabled
                            ? AppRoutes.plansAndPricing
                            : AppRoutes.planAndLimits,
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
                      ? _t(
                          AppBootstrapService
                                  .instance
                                  .isInAppBillingCheckoutEnabled
                              ? AppStringsCatalog07.viewPlans
                              : AppStringsCatalog09.viewLimits,
                        )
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
  Widget _buildLockedTopicBadge(RoadikThemeColors c, bool isAr) {
    final reelData = _managed?.data ?? const <String, dynamic>{};
    final rawCategoryName = reelData['category_name']?.toString().trim() ?? '';
    String label;
    IconData icon;

    if (_kind == ReelContentKind.general && rawCategoryName.isEmpty) {
      label = isAr ? 'عام' : 'General';
      icon = Icons.public_rounded;
    } else if (rawCategoryName.isNotEmpty) {
      final parentName = _selectedMainCategory?.name.trim() ?? '';
      if (parentName.isNotEmpty &&
          parentName != rawCategoryName &&
          _selectedSubCategory != null) {
        label = '$parentName · $rawCategoryName';
      } else {
        label = rawCategoryName;
      }
      icon = _selectedMainCategory != null
          ? _iconForCategory(_selectedMainCategory!)
          : (_kind == ReelContentKind.commercial
                ? Icons.directions_car_rounded
                : Icons.build_circle_outlined);
    } else if (_selectedSubCategory != null) {
      label = _selectedSubCategory!.name;
      icon = _selectedMainCategory != null
          ? _iconForCategory(_selectedMainCategory!)
          : Icons.category_outlined;
    } else if (_selectedMainCategory != null) {
      label = _selectedMainCategory!.name;
      icon = _iconForCategory(_selectedMainCategory!);
    } else {
      label = isAr ? 'عام' : 'General';
      icon = Icons.public_rounded;
    }

    final isDark = c.isDark;
    return Container(
      key: const ValueKey('authoring-locked-topic-badge'),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B202B) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isDark ? const Color(0xFF2B3344) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16.sp,
            color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white : c.textPrimary,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Icon(
            Icons.lock_outline_rounded,
            size: 14.sp,
            color: isDark ? Colors.white38 : Colors.black38,
          ),
        ],
      ),
    );
  }

  Widget _buildLockedMediaPreview(RoadikThemeColors c, bool isAr) {
    final reelData = _managed?.data ?? const <String, dynamic>{};
    final rawPhotos = reelData['photos'];
    final photoUrls = <String>[
      if (rawPhotos is List)
        for (final item in rawPhotos)
          if (item != null && item.toString().trim().isNotEmpty)
            item.toString().trim(),
    ];
    final thumbUrl = reelData['thumbnail_url']?.toString().trim() ?? '';
    if (photoUrls.isEmpty && thumbUrl.isNotEmpty) {
      photoUrls.add(thumbUrl);
    }
    final hasVideo = reelData['has_video'] == true;
    final isDark = c.isDark;

    if (photoUrls.isEmpty) {
      return SizedBox(
        key: const ValueKey('authoring-locked-media-notice'),
        height: 44.h,
        child: Row(
          children: [
            Icon(
              hasVideo ? Icons.videocam_outlined : Icons.photo_outlined,
              size: 18.sp,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
            SizedBox(width: 8.w),
            Text(
              hasVideo
                  ? (isAr ? 'فيديو محفوظ' : 'Saved video')
                  : (isAr ? 'وسائط محفوظة' : 'Saved media'),
              style: TextStyle(
                color: isDark ? Colors.white54 : c.textSecondary,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      key: const ValueKey('authoring-locked-media-notice'),
      height: 92.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: photoUrls.length,
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemBuilder: (context, index) {
          final url = photoUrls[index];
          return ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Stack(
              children: [
                Container(
                  width: 92.w,
                  height: 92.h,
                  color: isDark
                      ? const Color(0xFF1B202B)
                      : const Color(0xFFF1F5F9),
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Icon(
                        hasVideo
                            ? Icons.videocam_outlined
                            : Icons.photo_outlined,
                        color: isDark ? Colors.white38 : Colors.black38,
                        size: 24.sp,
                      ),
                    ),
                  ),
                ),
                if (hasVideo)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black38,
                      child: Center(
                        child: Icon(
                          Icons.play_circle_fill_rounded,
                          color: Colors.white,
                          size: 30.sp,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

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

        // Dashed/Styled Upload Drop Zone
        GestureDetector(
          onTap: _working
              ? null
              : () => _mediaType == ReelMediaType.video
                    ? _pickVideo()
                    : _pickPhotos(),
          child: Container(
            constraints: BoxConstraints(minHeight: 136.h),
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
                            ? 'اضغط للتغيير'
                            : 'Tap to change')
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
      cat.requiresVehiclePicker ||
      cat.requiresVehicleFields ||
      cat.listingKind == 'commercial' ||
      cat.slug == 'vehicles' ||
      cat.id?.toString() == '1' ||
      cat.children.any(
        (child) =>
            child.requiresVehiclePicker ||
            child.requiresVehicleFields ||
            child.listingKind == 'commercial',
      );

  bool _hasUsableTopicImage(String? imageUrl) {
    final trimmed = imageUrl?.trim() ?? '';
    if (trimmed.isEmpty || !trimmed.startsWith('http')) return false;
    final lower = trimmed.toLowerCase();
    return !lower.endsWith('/placeholder.png') &&
        !lower.endsWith('/placeholder.jpg') &&
        !lower.endsWith('/default.png');
  }

  Widget _topicGridTile({
    required String title,
    String? imageUrl,
    required IconData fallbackIcon,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final activeBorder = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final hasImage = _hasUsableTopicImage(imageUrl);

    Widget fallbackCanvas() => Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: selected
              ? [
                  activeBorder.withValues(alpha: 0.28),
                  const Color(0xFF131722),
                ]
              : const [
                  Color(0xFF202737),
                  Color(0xFF121621),
                ],
        ),
      ),
      child: Align(
        alignment: const Alignment(0, -0.25),
        child: Icon(
          fallbackIcon,
          size: 24.sp,
          color: selected
              ? activeBorder
              : Colors.white.withValues(alpha: 0.72),
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13.r),
          border: Border.all(
            color: selected
                ? activeBorder
                : (isDark
                      ? const Color(0xFF2B3344)
                      : const Color(0xFFE2E8F0)),
            width: selected ? 2.0 : 1.0,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: activeBorder.withValues(alpha: 0.22),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11.5.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasImage)
                Image.network(
                  imageUrl!.trim(),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => fallbackCanvas(),
                )
              else
                fallbackCanvas(),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.35),
                        Colors.black.withValues(alpha: 0.90),
                      ],
                      stops: const [0.30, 0.62, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              if (selected)
                PositionedDirectional(
                  top: 5.h,
                  end: 5.w,
                  child: Container(
                    width: 18.r,
                    height: 18.r,
                    decoration: BoxDecoration(
                      color: activeBorder,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 12.sp,
                      color: isDark ? Colors.black : Colors.white,
                    ),
                  ),
                ),
              Positioned(
                left: 3.w,
                right: 3.w,
                bottom: 4.h,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isEn ? 9.2.sp : 10.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    shadows: const [
                      Shadow(
                        color: Colors.black87,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentTypeSelector() {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final main = _selectedMainCategory;
    final topicCategories = _categories
        .where(
          (cat) => cat.id != null && cat.slug.trim().toLowerCase() != 'general',
        )
        .toList();
    final totalTopics = 1 + topicCategories.length;
    final hasChildImages =
        main != null &&
        main.children.any((sub) => _hasUsableTopicImage(sub.imageUrl));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Grid من 3 أعمدة في السطر [عام] + الفئات بالصورة والاسم فقط (مثل الرئيسية)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalTopics,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8.w,
            mainAxisSpacing: 8.h,
            childAspectRatio: 0.90,
          ),
          itemBuilder: (context, index) {
            if (index == 0) {
              return _topicGridTile(
                title: isAr ? 'عام' : 'General',
                fallbackIcon: Icons.public_rounded,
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
              );
            }
            final cat = topicCategories[index - 1];
            return _topicGridTile(
              title: cat.name,
              imageUrl: cat.imageUrl,
              fallbackIcon: _iconForCategory(cat),
              selected: main?.id?.toString() == cat.id?.toString(),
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
                          _relatesToVehicle = true;
                          _loadVehicleCatalogs();
                        } else {
                          _kind = ReelContentKind.service;
                          _relatesToVehicle = false;
                        }
                      });
                    },
            );
          },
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
          SizedBox(height: 8.h),
          if (hasChildImages)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: main.children.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8.w,
                mainAxisSpacing: 8.h,
                childAspectRatio: 0.90,
              ),
              itemBuilder: (context, index) {
                final sub = main.children[index];
                return _topicGridTile(
                  title: sub.name,
                  imageUrl: sub.imageUrl,
                  fallbackIcon: _iconForCategory(sub),
                  selected:
                      _selectedSubCategory?.id?.toString() ==
                      sub.id?.toString(),
                  onTap: _working
                      ? null
                      : () {
                          _updateAuthoringState(() {
                            _selectedSubCategory = sub;
                            _categoryId = sub.id;
                          });
                        },
                );
              },
            )
          else
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                for (final sub in main.children)
                  _topicChip(
                    label: sub.name,
                    selected:
                        _selectedSubCategory?.id?.toString() ==
                        sub.id?.toString(),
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

        if (!_editing && _serviceReelsAwaitingVerification) ...[
          SizedBox(height: 12.h),
          Container(
            key: const ValueKey('authoring-service-verification-gate'),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 18.sp,
                  color: const Color(0xFFF59E0B),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    isAr
                        ? 'تُفتح مواضيع الخدمة بعد توثيق النشاط التجاري.'
                        : 'Service topics unlock after business verification.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.5.sp,
                      height: 1.3,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                TextButton(
                  key: const ValueKey('authoring-verify-now-btn'),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.businessVerification,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.roadikYellow,
                    minimumSize: Size.zero,
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    isAr ? 'وثّق الآن' : 'Verify now',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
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
              SizedBox(height: 12.h),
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
            crossAxisAlignment: CrossAxisAlignment.center,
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
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '$usedStr / $limitStr',
                      style: TextStyle(
                        color: isDark ? Colors.white : c.textPrimary,
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const ValueKey('authoring-view-limits-btn'),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.planAndLimits),
                  borderRadius: BorderRadius.circular(8.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.roadikRed,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 13.sp,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          _t(AppStringsCatalog09.viewLimits),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Container(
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
          if (isAtLimit &&
              AppBootstrapService.instance.isInAppBillingCheckoutEnabled) ...[
            SizedBox(height: 10.h),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const ValueKey('authoring-upgrade-plan-btn'),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.plansAndPricing,
                  ),
                  borderRadius: BorderRadius.circular(8.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.roadikYellow.withValues(alpha: 0.14)
                          : AppColors.roadikRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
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
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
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
            SizedBox(height: 14.h),
          ] else
            SizedBox(height: 10.h),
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

      final includeVehicleInDraft =
          _kind == ReelContentKind.commercial ||
          (_kind == ReelContentKind.general && _relatesToVehicle);
      final input = ReelDraftInput(
        kind: _kind,
        mediaType: _mediaType,
        photoTokens: _mediaType == ReelMediaType.photos ? tokens : const [],
        videoToken: _mediaType == ReelMediaType.video ? tokens.single : null,
        caption: _caption.text,
        categoryId: _kind == ReelContentKind.general ? null : _categoryId,
        makeId: includeVehicleInDraft ? _make?.id : null,
        modelId: includeVehicleInDraft ? _model?.id : null,
        generationId: includeVehicleInDraft ? _generation?.id : null,
        trimId: includeVehicleInDraft ? _trim?.id : null,
        year: includeVehicleInDraft ? _year : null,
        mileageBand: includeVehicleInDraft ? _mileageBand : null,
        price:
            _kind == ReelContentKind.commercial && _price.text.trim().isNotEmpty
            ? _price.text.trim()
            : null,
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
    if (!_isTopicLocked && _kind == ReelContentKind.service && _categoryId == null) {
      final msg = _t(AppStringsCatalog08.chooseCategory);
      AppToast.showWarning(context, msg);
      _updateAuthoringState(() => _error = msg);
      return;
    }
    _updateAuthoringState(() {
      _working = true;
      _workingStep = _t(AppStringsCatalog08.saving);
      _error = null;
    });
    try {
      final payload = <String, dynamic>{
        'caption': _caption.text.trim(),
      };
      if (!_isTopicLocked && _kind != ReelContentKind.general && _categoryId != null) {
        payload['category_id'] = _categoryId;
      }
      final includeVehicle =
          _kind == ReelContentKind.commercial ||
          (_kind == ReelContentKind.general && _relatesToVehicle);
      if (includeVehicle) {
        if (_make != null) payload['vehicle_make_id'] = _make!.id;
        if (_model != null) payload['vehicle_model_id'] = _model!.id;
        if (_generation != null) {
          payload['vehicle_generation_id'] = _generation!.id;
        }
        if (_trim != null) payload['vehicle_trim_id'] = _trim!.id;
        if (_year != null) payload['year'] = _year;
        if (_mileageBand != null && _mileageBand!.trim().isNotEmpty) {
          payload['mileage_band'] = _mileageBand!.trim();
        }
        if (_kind == ReelContentKind.commercial && _price.text.trim().isNotEmpty) {
          payload['price'] = _price.text.trim();
        }
      } else if (_kind == ReelContentKind.general &&
          (_managed!.data['vehicle_make_id'] != null ||
              _managed!.data['vehicle_model_id'] != null ||
              _managed!.data['year'] != null)) {
        payload['vehicle_make_id'] = null;
        payload['vehicle_model_id'] = null;
        payload['vehicle_generation_id'] = null;
        payload['vehicle_trim_id'] = null;
        payload['year'] = null;
        payload['mileage_band'] = null;
      }
      await _api.update(_managed!.id, payload);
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

  Future<ReelCategoryOptionsResult> _loadCategoryOptionsResult(
    String locale,
  ) async {
    try {
      return await _api.categoryOptionsResult(locale: locale);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return ReelCategoryOptionsResult(
          categories: await _discovery.getCategories(locale: locale),
        );
      }
      rethrow;
    } on ApiException catch (error) {
      if (error.statusCode == 404) {
        return ReelCategoryOptionsResult(
          categories: await _discovery.getCategories(locale: locale),
        );
      }
      rethrow;
    }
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
      final locale =
          Localizations.maybeLocaleOf(context)?.languageCode ??
          AppPreferences().getString('locale_code') ??
          'ar';
      final results = await Future.wait([
        _loadCategoryOptionsResult(locale),
        if (_editing)
          _api.getManage(widget.reelId!)
        else
          _billingApi
              .getSubscription()
              .then<dynamic>((v) => v)
              .catchError((_) => null),
      ]);
      final categoryResult = results[0] as ReelCategoryOptionsResult;
      _categories = categoryResult.categories;
      _serviceReelsAwaitingVerification =
          categoryResult.serviceReelsAwaitingVerification;
      if (_editing) {
        _managed = results[1] as ManagedReel;
        final reelData = _managed!.data;
        _caption.text = reelData['caption']?.toString() ?? '';
        final priceInput = reelData['price_input']?.toString().trim() ?? '';
        _price.text = priceInput.isNotEmpty
            ? priceInput
            : (reelData['price']?.toString() ?? '');
        _year =
            int.tryParse(reelData['year']?.toString() ?? '') ??
            reelData['year'];
        final rawMileage = reelData['mileage_band']?.toString().trim();
        _mileageBand = (rawMileage == null || rawMileage.isEmpty)
            ? null
            : rawMileage;
        final rawCatId = reelData['category_id'];
        final catId = rawCatId?.toString().trim();
        if (catId != null && catId.isNotEmpty) {
          _categoryId = rawCatId;
          for (final cat in _categories) {
            if (cat.id?.toString() == catId) {
              _selectedMainCategory = cat;
              _selectedSubCategory = null;
              break;
            }
            final sub = cat.children
                .where((c) => c.id?.toString() == catId)
                .firstOrNull;
            if (sub != null) {
              _selectedMainCategory = cat;
              _selectedSubCategory = sub;
              break;
            }
          }
        }
        final publishKind =
            reelData['publish_kind']?.toString().trim().toLowerCase() ?? '';
        if (publishKind == 'commercial' || publishKind == 'vehicle') {
          _kind = ReelContentKind.commercial;
        } else if (publishKind == 'service') {
          _kind = ReelContentKind.service;
        } else if (publishKind == 'general') {
          _kind = ReelContentKind.general;
        } else if (_selectedMainCategory != null) {
          _kind = _isVehicleCategory(_selectedMainCategory!)
              ? ReelContentKind.commercial
              : ReelContentKind.service;
        } else if (reelData['vehicle_make_id'] != null) {
          _kind = ReelContentKind.commercial;
        } else {
          _kind = ReelContentKind.general;
        }
        _relatesToVehicle =
            _kind == ReelContentKind.commercial ||
            (_kind == ReelContentKind.general &&
                (reelData['vehicle_make_id'] != null ||
                    reelData['vehicle_model_id'] != null ||
                    reelData['year'] != null));
      } else {
        _subscription = results[1] as BillingSubscription?;
        _applyInitialCreateSelection();
      }
    } catch (error) {
      _error = _errorText(error);
    } finally {
      if (mounted) _updateAuthoringState(() => _loading = false);
    }
    if ((_kind == ReelContentKind.commercial || _relatesToVehicle) && mounted) {
      await _loadVehicleCatalogs();
      if (_editing && mounted) {
        await _hydrateManagedVehicleSelections();
      }
    }
  }

  Future<void> _hydrateManagedVehicleSelections() async {
    final reelData = _managed?.data;
    if (reelData == null) return;
    final savedMakeId = reelData['vehicle_make_id']?.toString();
    final savedModelId = reelData['vehicle_model_id']?.toString();
    final savedGenId = reelData['vehicle_generation_id']?.toString();
    final savedTrimId = reelData['vehicle_trim_id']?.toString();

    if (savedMakeId == null || savedMakeId.isEmpty) return;
    final matchedMake = _makes
        .where((m) => m.id.toString() == savedMakeId)
        .firstOrNull;
    if (matchedMake == null) return;
    await _loadModels(matchedMake);
    if (!mounted || savedModelId == null || savedModelId.isEmpty) return;

    final matchedModel = _models
        .where((m) => m.id.toString() == savedModelId)
        .firstOrNull;
    if (matchedModel == null) return;
    await _loadGenerations(matchedModel);
    if (!mounted || savedGenId == null || savedGenId.isEmpty) return;

    final matchedGen = _generations
        .where((g) => g.id.toString() == savedGenId)
        .firstOrNull;
    if (matchedGen == null) return;
    await _loadTrims(matchedGen);
    if (!mounted || savedTrimId == null || savedTrimId.isEmpty) return;

    final matchedTrim = _trims
        .where((t) => t.id.toString() == savedTrimId)
        .firstOrNull;
    if (matchedTrim != null) {
      _updateAuthoringState(() => _trim = matchedTrim);
    }
  }

  void _applyInitialCreateSelection() {
    if (_categories.isEmpty) return;
    final categoryParam = widget.initialCategory?.trim().toLowerCase();
    final intent = widget.initialIntent?.trim().toLowerCase();

    if (categoryParam != null && categoryParam.isNotEmpty) {
      for (final cat in _categories) {
        if (cat.slug.toLowerCase() == categoryParam ||
            cat.id?.toString().toLowerCase() == categoryParam) {
          _selectedMainCategory = cat;
          _selectedSubCategory = cat.children.firstOrNull;
          _categoryId = (_selectedSubCategory ?? cat).id;
          _kind = _isVehicleCategory(cat)
              ? ReelContentKind.commercial
              : ReelContentKind.service;
          return;
        }
        for (final sub in cat.children) {
          if (sub.slug.toLowerCase() == categoryParam ||
              sub.id?.toString().toLowerCase() == categoryParam) {
            _selectedMainCategory = cat;
            _selectedSubCategory = sub;
            _categoryId = sub.id;
            _kind = _isVehicleCategory(cat)
                ? ReelContentKind.commercial
                : ReelContentKind.service;
            return;
          }
        }
      }
    }

    final wantsVehicle =
        intent == 'sale' ||
        intent == 'commercial' ||
        intent == 'vehicle' ||
        (widget.initialMake?.trim().isNotEmpty ?? false);
    if (wantsVehicle) {
      final vehicleCat = _categories
          .where(_isVehicleCategory)
          .firstOrNull;
      if (vehicleCat != null) {
        _selectedMainCategory = vehicleCat;
        if (intent == 'sale' && vehicleCat.children.isNotEmpty) {
          _selectedSubCategory =
              vehicleCat.children
                  .where(
                    (c) =>
                        c.slug.toLowerCase().contains('sale') ||
                        c.name.toLowerCase().contains('sale') ||
                        c.name.contains('للبيع') ||
                        c.name.contains('بيع'),
                  )
                  .firstOrNull ??
              vehicleCat.children.first;
        } else {
          _selectedSubCategory = vehicleCat.children.firstOrNull;
        }
        _categoryId = (_selectedSubCategory ?? vehicleCat).id;
      }
      _kind = ReelContentKind.commercial;
      return;
    }

    if (intent == 'service') {
      final serviceCat = _categories
          .where((c) => !_isVehicleCategory(c))
          .firstOrNull;
      if (serviceCat != null) {
        _selectedMainCategory = serviceCat;
        _selectedSubCategory = serviceCat.children.firstOrNull;
        _categoryId = (_selectedSubCategory ?? serviceCat).id;
      }
      _kind = ReelContentKind.service;
      return;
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
      final makeParam = widget.initialMake?.trim().toLowerCase();
      if (mounted &&
          _make == null &&
          makeParam != null &&
          makeParam.isNotEmpty) {
        final matchedMake = _makes
            .where(
              (m) =>
                  (m.slug?.toLowerCase() == makeParam) ||
                  m.id.toString().toLowerCase() == makeParam ||
                  m.label.trim().toLowerCase() == makeParam,
            )
            .firstOrNull;
        if (matchedMake != null) {
          await _loadModels(matchedMake);
        }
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
  Widget _buildVehicleFieldsColumn(bool isAr, {required bool showPrice}) {
    return Column(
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

        // Year
        if (_years.isNotEmpty) ...[
          _catalogDropdown(
            items: _years,
            value: _years
                .where((item) => item.id.toString() == _year?.toString())
                .firstOrNull,
            hint: _t(AppStringsCatalog08.chooseYear),
            onChanged: (val) => _updateAuthoringState(
              () => _year = int.tryParse(val?.label ?? '') ?? val?.id,
            ),
          ),
          if (_mileages.isNotEmpty || showPrice) SizedBox(height: 10.h),
        ],

        // Mileage Band (full width on its own line)
        if (_mileages.isNotEmpty) ...[
          _catalogDropdown(
            items: _mileages,
            value: _mileages
                .where((item) => item.id.toString() == _mileageBand)
                .firstOrNull,
            hint: _t(AppStringsCatalog08.mileageBand),
            onChanged: (val) => _updateAuthoringState(
              () => _mileageBand = val?.id.toString(),
            ),
          ),
          if (showPrice) SizedBox(height: 10.h),
        ],

        // Price Field (Commercial / Vehicle sale listings only)
        if (showPrice)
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
                hintStyle: TextStyle(color: Colors.white38, fontSize: 12.sp),
                border: InputBorder.none,
                suffixText: Localizations.localeOf(context).languageCode == 'ar'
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
    );
  }

  Widget _buildRelatesToVehicleCard(RoadikThemeColors c, bool isAr) {
    final isDark = c.isDark;
    final activeColor = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final hasSelection =
        _make != null || _model != null || _year != null || _mileageBand != null;
    return Container(
      key: const ValueKey('authoring-relates-to-vehicle-card'),
      padding: EdgeInsets.all(14.r),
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
        children: [
          InkWell(
            key: const ValueKey('authoring-relates-to-vehicle-toggle'),
            onTap: _working
                ? null
                : () {
                    final next = !_relatesToVehicle;
                    _updateAuthoringState(() => _relatesToVehicle = next);
                    if (next) _loadVehicleCatalogs();
                  },
            borderRadius: BorderRadius.circular(10.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Row(
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 18.sp,
                    color: activeColor,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAr
                              ? 'هل هذا المنشور يتعلق بمركبة؟'
                              : 'Does this post relate to a vehicle?',
                          style: TextStyle(
                            color: isDark ? Colors.white : c.textPrimary,
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          isAr
                              ? 'اختياري — اختر المركبة أو اتركها فارغة'
                              : 'Optional — choose a vehicle or leave blank',
                          style: TextStyle(
                            color: isDark ? Colors.white54 : c.textSecondary,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasSelection)
                    TextButton(
                      onPressed: _working
                          ? null
                          : () {
                              _updateAuthoringState(() {
                                _make = null;
                                _model = null;
                                _generation = null;
                                _trim = null;
                                _year = null;
                                _mileageBand = null;
                                _models = const [];
                                _generations = const [];
                                _trims = const [];
                                _years = const [];
                              });
                            },
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.roadikRed,
                        minimumSize: Size.zero,
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 4.h,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        isAr ? 'مسح' : 'Clear',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  Icon(
                    _relatesToVehicle
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20.sp,
                    color: isDark ? Colors.white54 : c.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_relatesToVehicle) ...[
            SizedBox(height: 12.h),
            _buildVehicleFieldsColumn(isAr, showPrice: false),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildAuthoringVehicleFields(
    RoadikThemeColors c,
    List<DiscoveryCategory> categories,
    bool isAr,
  ) {
    return [
      // ─── CARD 5: VEHICLE DETAILS (تفاصيل المركبة) ────────────────
      if (_kind == ReelContentKind.commercial) ...[
        _buildCard(
          title: isAr ? 'تفاصيل المركبة' : 'Vehicle Details',
          child: _buildVehicleFieldsColumn(isAr, showPrice: true),
        ),
        SizedBox(height: 14.h),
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
      _buildCard(
        title: isAr ? 'الموضوع' : 'Topic',
        subtitle: _isTopicLocked
            ? (isAr
                  ? 'لا يمكن تغيير الموضوع بعد النشر'
                  : 'Topic cannot be changed after publishing')
            : null,
        child: _isTopicLocked
            ? _buildLockedTopicBadge(c, isAr)
            : _buildContentTypeSelector(),
      ),
      SizedBox(height: 14.h),

      // ─── CARD 1.1: SERVICE CATEGORY (تصنيف الخدمة والفئة الفرعية - عند الإنشاء أو المسودة فقط) ─────
      if (!_isTopicLocked &&
          _kind == ReelContentKind.service &&
          _categories.isNotEmpty) ...[
        _buildCard(
          title: isAr ? 'تصنيف الخدمة' : 'Service Category',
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
                              item.id?.toString() == _categoryId?.toString() ||
                              item.children.any(
                                (c) =>
                                    c.id?.toString() == _categoryId?.toString(),
                              ),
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
                  hint: isAr ? 'اختر الفئة الفرعية' : 'Choose sub-category',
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

      // ─── CARD 1.2: VEHICLE DETAILS (تفاصيل المركبة - لإعلانات المركبات) ─────
      if (_kind == ReelContentKind.commercial) ...[
        ..._buildAuthoringVehicleFields(c, categories, isAr),
      ],

      // ─── CARD 2: MEDIA PICKER OR LOCKED PREVIEW (وسائط الريل) ────────
      _buildCard(
        title: AppStringsCatalog08.reelMedia.tr(context),
        subtitle: _editing
            ? (isAr ? 'لا يمكن تعديل الوسائط' : 'Media cannot be edited')
            : null,
        child: _editing
            ? _buildLockedMediaPreview(c, isAr)
            : _buildMediaSection(),
      ),
      SizedBox(height: 14.h),

      // ─── CARD 3: CAPTION & DESCRIPTION (الوصف) ────────────────────
      _buildCard(
        title: _t(AppStringsCatalog08.reelCaption),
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

      // ─── CARD 4: OPTIONAL VEHICLE RELATION (هل هذا المنشور يتعلق بمركبة؟ - للمنشورات العامة في الإنشاء والتعديل) ─────
      if (_kind == ReelContentKind.general) ...[
        _buildRelatesToVehicleCard(c, isAr),
        SizedBox(height: 14.h),
      ],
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
              if (_upgradeRequired &&
                  AppBootstrapService
                      .instance
                      .isInAppBillingCheckoutEnabled) ...[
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
                    if (_upgradeRequired &&
                        AppBootstrapService
                            .instance
                            .isInAppBillingCheckoutEnabled)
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
