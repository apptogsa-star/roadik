import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/explore/presentation/pages/live_business_profile_screen.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'business_verification_widgets.dart';
import 'business_write_api.dart';
import 'business_write_error_widgets.dart';
import 'business_create_stepper.dart';
import 'business_profile_form.dart';
import 'business_branches_screen.dart';

export 'business_profile_form.dart';
export 'business_branches_screen.dart';
export 'business_verification_screen.dart';


/// Live owner setup with web parity and seamless tabs.
class BusinessWriteScreen extends StatefulWidget {
  const BusinessWriteScreen({
    super.key,
    required this.api,
    this.onProfileCreated,
    this.initialTab = 0,
  });

  final BusinessWriteApi api;
  final Future<void> Function()? onProfileCreated;
  final int initialTab;

  @override
  State<BusinessWriteScreen> createState() => _BusinessWriteScreenState();
}

class _BusinessWriteScreenState extends State<BusinessWriteScreen> {
  BusinessProfileState? _state;
  BusinessBranchList? _branchList;
  BusinessVerification? _verification;

  final ScrollController _scrollController = ScrollController();
  late int _selectedTab = widget.initialTab;
  bool _loading = true;
  bool _loadingBranches = false;
  bool _loadingVerification = false;
  bool _working = false;
  String? _busyDocumentSlug;
  final Map<String, StagedVerificationImage> _stagedImages = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.initialTab == 1) {
      _loadBranches();
    } else if (widget.initialTab == 2) {
      _loadVerification();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final value = await widget.api.getProfile();
      if (mounted) {
        setState(() => _state = value);
        if (value.profile != null) {
          AppPreferences().saveHasBusinessProfile(true);
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadBranches() async {
    if (_loadingBranches) return;
    setState(() => _loadingBranches = true);
    try {
      final list = await widget.api.getBranches();
      if (mounted) setState(() => _branchList = list);
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _loadingBranches = false);
    }
  }

  Future<void> _loadVerification() async {
    if (_loadingVerification) return;
    setState(() => _loadingVerification = true);
    try {
      final v = await widget.api.getVerification();
      if (mounted) {
        setState(() {
          _verification = v;
          BusinessVerificationPicker.pruneStagedImages(_stagedImages, v);
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _loadingVerification = false);
    }
  }

  Future<void> _publish() async {
    if (_working || _state?.canPublish != true) return;
    setState(() => _working = true);
    try {
      await widget.api.publish();
      await _load();
      if (mounted) {
        final isAr = Localizations.localeOf(context).languageCode == 'ar';
        AppToast.showSuccess(
          context,
          isAr
              ? 'تم نشر النشاط التجاري بنجاح'
              : 'Business published successfully',
        );
      }
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _showError(Object error) =>
      AppToast.showError(context, businessErrorText(error, context: context));

  Future<void> _openBranchForm(BusinessBranch? branch) async {
    final cities = _branchList?.cities ?? _state?.cities ?? const [];
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            BranchFormScreen(api: widget.api, branch: branch, cities: cities),
      ),
    );
    if (changed == true && mounted) {
      await _loadBranches();
    }
  }

  Future<void> _deleteBranch(BusinessBranch branch) async {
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
      if (mounted) await _loadBranches();
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  bool _canEditDocument(BusinessDocument doc) {
    if (_working ||
        _verification?.canUpload != true ||
        doc.locked ||
        !doc.canManage) {
      return false;
    }
    if (doc.isMultiFile && (!doc.canAdd || doc.isAtMaxFiles)) {
      return false;
    }
    return true;
  }

  Future<void> _uploadDocument(BusinessDocument doc) async {
    if (!_canEditDocument(doc)) return;
    final picked = await BusinessVerificationPicker.pickForDocument(
      context,
      document: doc,
    );
    if (picked == null || !mounted) return;
    if (picked.validationError != null) {
      AppToast.showError(context, picked.validationError!);
      return;
    }
    final pickedPath = picked.path;
    if (pickedPath == null || pickedPath.isEmpty) return;

    if (picked.isImage) {
      setState(() {
        _stagedImages[doc.slug] = StagedVerificationImage(
          originalPath: picked.originalImagePath ?? pickedPath,
          croppedPath: pickedPath,
        );
      });
      return;
    }

    await _performDocumentUpload(doc, pickedPath);
  }

  Future<void> _recropStagedDocument(BusinessDocument doc) async {
    final staged = _stagedImages[doc.slug];
    if (staged == null || !_canEditDocument(doc)) return;
    final recropped = await BusinessVerificationPicker.recropStagedImage(
      context,
      document: doc,
      staged: staged,
    );
    if (recropped == null || !mounted) return;
    if (recropped.validationError != null) {
      AppToast.showError(context, recropped.validationError!);
      return;
    }
    final newPath = recropped.path;
    if (newPath == null || newPath.isEmpty) return;
    setState(() {
      _stagedImages[doc.slug] = StagedVerificationImage(
        originalPath: staged.originalPath,
        croppedPath: newPath,
      );
    });
  }

  void _discardStagedDocument(BusinessDocument doc) {
    if (_working) return;
    setState(() => _stagedImages.remove(doc.slug));
  }

  Future<void> _confirmStagedDocumentUpload(BusinessDocument doc) async {
    final staged = _stagedImages[doc.slug];
    if (staged == null || !_canEditDocument(doc)) return;
    await _performDocumentUpload(doc, staged.croppedPath);
  }

  Future<void> _performDocumentUpload(BusinessDocument doc, String filePath) async {
    if (!_canEditDocument(doc)) return;
    setState(() {
      _working = true;
      _busyDocumentSlug = doc.slug;
    });
    try {
      final updated = await widget.api.uploadDocument(doc.slug, filePath);
      if (!mounted) return;
      if (updated != null) {
        setState(() {
          _stagedImages.remove(doc.slug);
          _verification = updated;
          BusinessVerificationPicker.pruneStagedImages(_stagedImages, updated);
        });
        await _load();
      } else {
        setState(() => _stagedImages.remove(doc.slug));
        await Future.wait([_loadVerification(), _load()]);
      }
      if (mounted) {
        final isAr = Localizations.localeOf(context).languageCode == 'ar';
        AppToast.showSuccess(
          context,
          isAr ? 'تم رفع المستند بنجاح' : 'Document uploaded successfully',
        );
      }
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
          _busyDocumentSlug = null;
        });
      }
    }
  }

  Future<void> _deleteDocumentMedia(
    BusinessDocument doc,
    BusinessDocumentFile file,
  ) async {
    if (_working || doc.locked || !doc.canManage || file.id.trim().isEmpty) {
      return;
    }
    setState(() {
      _working = true;
      _busyDocumentSlug = doc.slug;
    });
    try {
      final updated = await widget.api.deleteDocumentMedia(doc.slug, file.id);
      if (!mounted) return;
      if (updated != null) {
        setState(() => _verification = updated);
        await _load();
      } else {
        await Future.wait([_loadVerification(), _load()]);
      }
      if (mounted) {
        final isAr = Localizations.localeOf(context).languageCode == 'ar';
        AppToast.showSuccess(
          context,
          isAr ? 'تم حذف الملف بنجاح' : 'File removed successfully',
        );
      }
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
          _busyDocumentSlug = null;
        });
      }
    }
  }

  Future<void> _submitVerification() async {
    if (_working || _verification?.canSubmit != true) return;
    setState(() => _working = true);
    try {
      await widget.api.submitVerification();
      await Future.wait([_loadVerification(), _load()]);
      if (mounted) {
        final isAr = Localizations.localeOf(context).languageCode == 'ar';
        AppToast.showSuccess(
          context,
          isAr
              ? 'تم تقديم طلب التوثيق للمراجعة بنجاح'
              : 'Verification submitted for review',
        );
      }
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) => _buildBusinessWriteContent(context);

  // ─── Shimmer Loading Skeleton (Web Parity) ──────────────────────

  // ─── Header Card (Matching goroadik.com/dashboard/business) ──────

  // ─── Segmented Navigation Tabs ──────────────────────────────────

  void _selectTab(int index) {
    setState(() => _selectedTab = index);
    if (index == 1 && _branchList == null) {
      _loadBranches();
    } else if (index == 2 && _verification == null) {
      _loadVerification();
    }
  }

  Widget _buildTabItem(
    BuildContext context, {
    required int index,
    required String label,
    required IconData icon,
    required RoadikThemeColors c,
    String? badgeText,
    Color? badgeColor,
  }) {
    final isSelected = _selectedTab == index;
    final isDark = c.isDark;

    return Expanded(
      child: InkWell(
        onTap: () => _selectTab(index),
        borderRadius: BorderRadius.circular(10.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                : (isDark ? const Color(0xFF181C26) : Colors.white),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isSelected
                  ? (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                  : (isDark ? const Color(0xFF262C3A) : Colors.grey.shade300),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 13.sp,
                color: isSelected
                    ? (isDark ? Colors.black : Colors.white)
                    : c.textSecondary,
              ),
              SizedBox(width: 3.w),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w600,
                      color: isSelected
                          ? (isDark ? Colors.black : Colors.white)
                          : (isDark ? Colors.white70 : Colors.black87),
                    ),
                  ),
                ),
              ),
              if (badgeText != null && badgeText.isNotEmpty) ...[
                SizedBox(width: 4.w),
                Container(
                  key: ValueKey('tab-badge-$index'),
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark
                              ? Colors.black.withValues(alpha: 0.16)
                              : Colors.white.withValues(alpha: 0.24))
                        : (badgeColor ?? const Color(0xFFF59E0B)).withValues(
                            alpha: 0.16,
                          ),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? (isDark ? Colors.black : Colors.white)
                          : (badgeColor ?? const Color(0xFFF59E0B)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ─── Branches Tab View ───────────────────────────────────────────

  // ─── Verification Tab View ────────────────────────────────────────
}


extension _BusinessWriteScreenUi1 on _BusinessWriteScreenState {
  Widget _buildBusinessWriteContent(BuildContext context) {
    final state = _state;
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final hasBusiness = (state?.profile != null) ||
        (_state == null && AppPreferences().hasBusinessProfile);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0D1017)
          : const Color(0xFFF8F9FB),
      appBar: MainAppbar(
        title: hasBusiness
            ? AppStringsCatalog08.businessManagement.tr(context)
            : AppStringsCatalog08.createBusiness.tr(context),
        showBottomBorder: true,
      ),
      body: _loading && state == null
          ? _buildBusinessWriteShimmer(context, c)
          : _error != null && state == null
          ? BusinessError(message: _error!, onRetry: _load)
          : state == null
          ? BusinessError(
              message: AppStringsCatalog08.businessUnavailable.tr(context),
              onRetry: _load,
            )
          : RefreshIndicator(
              onRefresh: () async {
                await _load();
                if (_selectedTab == 1) await _loadBranches();
                if (_selectedTab == 2) await _loadVerification();
              },
              child: ListView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  16.w,
                  14.h,
                  16.w,
                  MediaQuery.of(context).padding.bottom + 48.h,
                ),
                children: [
                  if (_error != null)
                    BusinessError(message: _error!, onRetry: _load),
                  if (state.profile == null && state.canCreate)
                    BusinessCreateStepper(
                      api: widget.api,
                      state: state,
                      onScrollToTop: _scrollToTop,
                      onSaved: () async {
                        await AppPreferences().saveHasBusinessProfile(true);
                        if (widget.onProfileCreated != null) {
                          await widget.onProfileCreated!.call();
                        } else if (mounted) {
                          try {
                            await this.context
                                .read<AuthCubit>()
                                .refreshCurrentUser();
                          } on ProviderNotFoundException {
                            // Standalone previews can omit the auth scope.
                          }
                          if (mounted) {
                            try {
                              await this.context
                                  .read<ProfileCubit>()
                                  .loadProfile();
                            } on ProviderNotFoundException {
                              // Standalone previews can omit the profile scope.
                            }
                          }
                        }
                        if (mounted) {
                          final isAr =
                              Localizations.localeOf(this.context)
                                  .languageCode ==
                              'ar';
                          AppToast.showSuccess(
                            this.context,
                            isAr
                                ? 'تم إنشاء ملفك التجاري بنجاح'
                                : 'Business profile created successfully',
                          );
                          await _load();
                          _scrollToTop();
                        }
                      },
                    )
                  else if (state.profile == null)
                    Text(
                      AppStringsCatalog08.businessProfileCreateUnavailable.tr(context),
                    )
                  else ...[
                    // 1. Business Header Hero (Web Parity)
                    _buildBusinessHeaderCard(context, state.profile!, c),
                    SizedBox(height: 16.h),

                    // 2. Segmented Pill Tab Switcher
                    _buildTabBar(context, c),
                    SizedBox(height: 16.h),

                    // 3. Active Tab Content
                    if (_selectedTab == 0) ...[
                      if (!state.canPublish &&
                          state.profile!.status != 'published') ...[
                        _buildNextSetupStepBanner(
                          context,
                          state.profile!,
                          c,
                        ),
                        SizedBox(height: 14.h),
                      ],
                      BusinessProfileForm(
                        api: widget.api,
                        state: state,
                        onSaved: _load,
                      ),
                      if (state.canPublish) ...[
                        SizedBox(height: 20.h),
                        SizedBox(
                          width: double.infinity,
                          height: 48.h,
                          child: ElevatedButton.icon(
                            key: const ValueKey('business-publish'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _working ? null : _publish,
                            icon: const Icon(Icons.public_rounded, size: 20),
                            label: Text(
                              _working
                                  ? AppStringsCatalog08.publishing.tr(context)
                                  : AppStringsCatalog08.publishBusiness.tr(context),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ] else if (_selectedTab == 1) ...[
                      _buildBranchesTab(context, c),
                    ] else if (_selectedTab == 2) ...[
                      _buildVerificationTab(context, c),
                    ],
                    SizedBox(height: 40.h),
                  ],
                ],
              ),
            ),
    );
  }
}


extension _BusinessWriteScreenUi2 on _BusinessWriteScreenState {
  Widget _buildBusinessWriteShimmer(BuildContext context, RoadikThemeColors c) {
    final baseColor = c.isDark
        ? const Color(0xFF141720)
        : const Color(0xFFE4E7EC);
    final highlightColor = c.isDark
        ? const Color(0xFF262C3A)
        : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        children: [
          // Header Shimmer
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 56.r,
                      height: 56.r,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 150.w,
                            height: 18.h,
                            color: Colors.black,
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            width: 110.w,
                            height: 13.h,
                            color: Colors.black,
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Container(
                                width: 60.w,
                                height: 22.h,
                                color: Colors.black,
                              ),
                              SizedBox(width: 8.w),
                              Container(
                                width: 60.w,
                                height: 22.h,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                Container(
                  width: double.infinity,
                  height: 38.h,
                  color: Colors.black,
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Tabs Shimmer
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42.h,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Container(
                  height: 42.h,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Container(
                  height: 42.h,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Notice Card Shimmer
          Container(
            height: 60.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          SizedBox(height: 16.h),

          // Branding Banner Shimmer
          Container(
            height: 140.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          SizedBox(height: 14.h),

          // Logo Box Shimmer
          Container(
            height: 80.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          SizedBox(height: 14.h),

          // Fields Shimmer
          Container(
            height: 52.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            height: 52.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            height: 90.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ],
      ),
    );
  }
}


extension _BusinessWriteScreenUi3 on _BusinessWriteScreenState {
  Widget _buildBusinessHeaderCard(
    BuildContext context,
    BusinessProfile profile,
    RoadikThemeColors c,
  ) {
    final fields = profile.fields;
    final typeName =
        fields['business_type_name']?.toString().trim() ??
        fields['business_type']?.toString().trim() ??
        '';
    final rawBranches = fields['branches'];
    String branchCity = '';
    if (rawBranches is List && rawBranches.isNotEmpty) {
      final primary = rawBranches.whereType<Map>().firstWhere(
        (b) => b['is_primary'] == true,
        orElse: () => rawBranches.whereType<Map>().firstOrNull ?? const {},
      );
      branchCity =
          (primary['city'] ?? primary['city_name'])?.toString().trim() ?? '';
    }
    final cityName =
        fields['city_name']?.toString().trim().isNotEmpty == true
        ? fields['city_name']!.toString().trim()
        : fields['city']?.toString().trim().isNotEmpty == true
        ? fields['city']!.toString().trim()
        : branchCity;
    final subtitleText = [
      typeName,
      cityName,
    ].where((s) => s.isNotEmpty).join(' · ');
    final logoUrl = (fields['logo_url'] ?? fields['logo'])?.toString();
    final isVerified =
        fields['is_verified'] == true ||
        fields['verified'] == true ||
        profile.status == 'verified' ||
        fields['verification_status'] == 'approved';

    final publicSlug =
        fields['slug']?.toString().trim().isNotEmpty == true
        ? fields['slug']!.toString().trim()
        : fields['username']?.toString().trim() ?? '';

    final isDark = c.isDark;

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E222D) : const Color(0xFFEFF1F4),
              borderRadius: BorderRadius.circular(11.r),
              border: Border.all(
                color: (isDark ? AppColors.roadikYellow : AppColors.roadikRed).withValues(alpha: 0.5),
                width: 1.2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: logoUrl != null && logoUrl.isNotEmpty
                ? Image.network(
                    logoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: FaIcon(
                        FontAwesomeIcons.store,
                        color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                        size: 20.sp,
                      ),
                    ),
                  )
                : Center(
                    child: FaIcon(
                      FontAwesomeIcons.store,
                      color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                      size: 20.sp,
                    ),
                  ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
                if (subtitleText.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    subtitleText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: c.textSecondary,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                ],
                SizedBox(height: 5.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 7.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: profile.status == 'published'
                            ? (isDark
                                  ? const Color(0xFF0D3325)
                                  : const Color(0xFFE8FDF3))
                            : (isDark
                                  ? const Color(0xFF332A0D)
                                  : const Color(0xFFFEF3C7)),
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: profile.status == 'published'
                              ? (isDark
                                    ? const Color(0xFF1A6B4C)
                                    : const Color(0xFFA7F3D0))
                              : (isDark
                                    ? const Color(0xFF6B581A)
                                    : const Color(0xFFFDE68A)),
                        ),
                      ),
                      child: Text(
                        profile.status == 'published'
                            ? (Localizations.localeOf(context).languageCode ==
                                      'ar'
                                  ? 'منشور'
                                  : 'Published')
                            : (profile.status == 'draft'
                                  ? (Localizations.localeOf(
                                              context,
                                            ).languageCode ==
                                            'ar'
                                        ? 'مسودة'
                                        : 'Draft')
                                  : profile.status),
                        style: TextStyle(
                          color: profile.status == 'published'
                              ? (isDark
                                    ? const Color(0xFF38E5A0)
                                    : const Color(0xFF047857))
                              : (isDark
                                    ? const Color(0xFFFBBF24)
                                    : const Color(0xFFB45309)),
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (isVerified) ...[
                      SizedBox(width: 6.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF0F2F24)
                              : const Color(0xFFE6F4EA),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF1F5C46)
                                : const Color(0xFF81C995),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              color: isDark
                                  ? const Color(0xFF27D796)
                                  : const Color(0xFF137333),
                              size: 11.sp,
                            ),
                            SizedBox(width: 3.w),
                            Text(
                              Localizations.localeOf(context).languageCode ==
                                      'ar'
                                  ? 'موثّق'
                                  : 'Verified',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFF27D796)
                                    : const Color(0xFF137333),
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('business-open-public-profile-btn'),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints.tightFor(width: 32.r, height: 32.r),
            icon: FaIcon(
              FontAwesomeIcons.arrowUpRightFromSquare,
              size: 13.sp,
              color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
            ),
            tooltip: Localizations.localeOf(context).languageCode == 'ar'
                ? (profile.status == 'published'
                      ? 'فتح صفحة النشاط العامة'
                      : 'معاينة صفحة النشاط')
                : (profile.status == 'published'
                      ? 'Open public business page'
                      : 'Preview business page'),
            onPressed: () {
              if (profile.status != 'published' || publicSlug.isEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LiveBusinessProfileScreen(
                      isOwnBusiness: true,
                      previewIfUnpublished: true,
                    ),
                  ),
                );
                return;
              }
              Navigator.pushNamed(
                context,
                AppRoutes.sellerProfile,
                arguments: {'business_slug': publicSlug, 'is_own': true},
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNextSetupStepBanner(
    BuildContext context,
    BusinessProfile profile,
    RoadikThemeColors c,
  ) {
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final phase = profile.fields['setup_phase']?.toString().trim();
    final canUploadDocs =
        profile.fields['can_upload_verification_documents'] == true;
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    return Container(
      key: const ValueKey('business-next-setup-banner'),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_user_outlined, color: accent, size: 18.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  phase != null && phase.isNotEmpty
                      ? phase
                      : (isAr
                            ? 'أكمل متطلبات النشر'
                            : 'Complete publishing steps'),
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            canUploadDocs
                ? (isAr
                      ? 'ارفع مستندات التوثيق المطلوبة من تبويب «التوثيق» ليتم تفعيل زر نشر النشاط التجاري.'
                      : 'Upload the required verification documents in the Verification tab to unlock publishing.')
                : (isAr
                      ? 'ملف النشاط قيد المراجعة وسيتم تفعيل النشر بعد الموافقة.'
                      : 'Your profile is under review; publishing unlocks once approved.'),
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 11.5.sp,
              height: 1.35,
            ),
          ),
          if (canUploadDocs) ...[
            SizedBox(height: 10.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('go-to-verification-tab'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: accent,
                  side: BorderSide(color: accent.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                onPressed: () {
                  _selectTab(2);
                  _scrollToTop();
                },
                icon: const Icon(Icons.upload_file_rounded, size: 17),
                label: Text(
                  isAr ? 'الانتقال إلى التوثيق' : 'Go to Verification',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  ({String? text, Color? color}) _verificationTabBadge() {
    final fields = _state?.profile?.fields ?? const <String, dynamic>{};
    final rawVerif = fields['verification'];
    final verifMap = rawVerif is Map ? rawVerif : const {};
    final status =
        (_verification?.status.isNotEmpty == true
            ? _verification!.status
            : verifMap['status']?.toString()) ??
        '';
    final isVerified =
        fields['verified'] == true ||
        fields['is_verified'] == true ||
        status == 'approved' ||
        status == 'verified';
    if (isVerified) return (text: null, color: null);

    if (status == 'pending' || status == 'under_review') {
      return (text: '•', color: const Color(0xFFF59E0B));
    }

    final progress = _verification?.progress.isNotEmpty == true
        ? _verification!.progress
        : (verifMap['progress'] is Map ? verifMap['progress'] as Map : const {});
    final reqCount = int.tryParse('${progress['required_count'] ?? 0}') ?? 0;
    final upCount = int.tryParse('${progress['uploaded_count'] ?? 0}') ?? 0;
    final complete = progress['complete'] == true;
    final needsDocs =
        fields['can_upload_verification_documents'] == true ||
        (!complete && reqCount > 0);
    if (!needsDocs) return (text: null, color: null);

    final badgeLabel = reqCount > 0 ? '$upCount/$reqCount' : '!';
    return (text: badgeLabel, color: const Color(0xFFF59E0B));
  }

  Widget _buildTabBar(BuildContext context, RoadikThemeColors c) {
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final verifBadge = _verificationTabBadge();
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF12151D) : const Color(0xFFEAECEF),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isDark ? const Color(0xFF222836) : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          _buildTabItem(
            context,
            index: 0,
            label: isAr ? 'التفاصيل' : 'Details',
            icon: Icons.storefront_rounded,
            c: c,
          ),
          SizedBox(width: 5.w),
          _buildTabItem(
            context,
            index: 1,
            label: isAr ? 'الفروع' : 'Branches',
            icon: Icons.store_mall_directory_rounded,
            c: c,
          ),
          SizedBox(width: 5.w),
          _buildTabItem(
            context,
            index: 2,
            label: isAr ? 'التوثيق' : 'Verification',
            icon: Icons.verified_user_rounded,
            c: c,
            badgeText: verifBadge.text,
            badgeColor: verifBadge.color,
          ),
        ],
      ),
    );
  }
}


extension _BusinessWriteScreenUi4 on _BusinessWriteScreenState {
  Widget _buildBranchesTab(BuildContext context, RoadikThemeColors c) {
    final isDark = c.isDark;
    if (_loadingBranches && _branchList == null) {
      return _buildBranchesShimmer(c);
    }
    final list = _branchList;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Compact Branches Header with Add Action
        Row(
          children: [
            Text(
              AppStringsCatalog06.businessBranches.tr(context),
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                '${list?.branches.length ?? 0}',
                style: TextStyle(
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              height: 36.h,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.roadikYellow
                      : AppColors.roadikRed,
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  elevation: 0,
                ),
                onPressed: () => _openBranchForm(null),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(
                  AppStringsCatalog08.addBranch.tr(context),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),

        // Branch List
        if (list != null && list.branches.isEmpty)
          Container(
            padding: EdgeInsets.all(28.r),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: c.border),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.storefront_outlined,
                    size: 48.sp,
                    color: c.textMuted,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    AppStringsCatalog08.noBranches.tr(context),
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (list != null)
          for (final branch in list.branches)
            _buildBranchCard(context, branch, c, list.branches.length > 1),
      ],
    );
  }
}


extension _BusinessWriteScreenUi5 on _BusinessWriteScreenState {
  Widget _buildBranchCard(
    BuildContext context,
    BusinessBranch branch,
    RoadikThemeColors c,
    bool canDelete,
  ) {
    final isDark = c.isDark;
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: branch.isPrimary
              ? const Color(0xFF10B981).withValues(alpha: 0.4)
              : c.border,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color:
                        (branch.isPrimary
                                ? const Color(0xFF10B981)
                                : (isDark ? AppColors.roadikYellow : AppColors.roadikRed))
                            .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Center(
                    child: Icon(
                      branch.isPrimary
                          ? Icons.star_rounded
                          : Icons.storefront_rounded,
                      color: branch.isPrimary
                          ? const Color(0xFF10B981)
                          : (isDark ? AppColors.roadikYellow : AppColors.roadikRed),
                      size: 20.sp,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        branch.name,
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (branch.isPrimary) ...[
                        SizedBox(height: 3.h),
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: const Color(0xFF10B981),
                              size: 13.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              AppStringsCatalog08.primaryBranch.tr(context),
                              style: TextStyle(
                                color: const Color(0xFF10B981),
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (canDelete)
                  IconButton(
                    tooltip: AppStringsCatalog08.deleteBranch.tr(context),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red.shade400,
                      size: 20.sp,
                    ),
                    onPressed: () => _deleteBranch(branch),
                  ),
              ],
            ),
            if ((branch.fields['address'] != null &&
                    branch.fields['address'].toString().trim().isNotEmpty) ||
                (branch.fields['phone'] != null &&
                    branch.fields['phone'].toString().trim().isNotEmpty)) ...[
              Divider(height: 20.h, color: c.border),
            ],
            if (branch.fields['address'] != null &&
                branch.fields['address'].toString().trim().isNotEmpty) ...[
              Row(
                children: [
                  Icon(
                    Icons.pin_drop_outlined,
                    color: c.textMuted,
                    size: 15.sp,
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      branch.fields['address'].toString(),
                      style: TextStyle(color: c.textSecondary, fontSize: 12.sp),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
            ],
            if (branch.fields['phone'] != null &&
                branch.fields['phone'].toString().trim().isNotEmpty) ...[
              Row(
                children: [
                  Icon(Icons.phone_outlined, color: c.textMuted, size: 15.sp),
                  SizedBox(width: 6.w),
                  Text(
                    branch.fields['phone'].toString(),
                    style: TextStyle(color: c.textSecondary, fontSize: 12.sp),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
            ],
            SizedBox(height: 6.h),
            Row(
              children: [
                const Spacer(),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF2E3547)
                          : Colors.grey.shade300,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: Text(
                    AppStringsCatalog08.editBranch.tr(context),
                    style: TextStyle(fontSize: 11.5.sp, color: c.textPrimary),
                  ),
                  onPressed: () => _openBranchForm(branch),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchesShimmer(RoadikThemeColors c) {
    final baseColor = c.isDark
        ? const Color(0xFF141720)
        : const Color(0xFFE4E7EC);
    final highlightColor = c.isDark
        ? const Color(0xFF262C3A)
        : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Column(
        children: [
          Container(
            height: 60.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          SizedBox(height: 14.h),
          for (int i = 0; i < 3; i++) ...[
            Container(
              height: 120.h,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
            SizedBox(height: 12.h),
          ],
        ],
      ),
    );
  }
}


extension _BusinessWriteScreenUi6 on _BusinessWriteScreenState {
  Widget _buildVerificationTab(BuildContext context, RoadikThemeColors c) {
    final isDark = c.isDark;
    if (_loadingVerification && _verification == null) {
      return _buildVerificationShimmer(c);
    }
    final v = _verification;
    if (v == null) {
      return Center(
        child: TextButton.icon(
          onPressed: _loadVerification,
          icon: const Icon(Icons.refresh),
          label: Text(AppStringsCatalog04.retry.tr(context)),
        ),
      );
    }

    final isApproved = v.status == 'approved' || v.status == 'verified';
    final isPending = v.status == 'pending' || v.status == 'under_review';
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final requiredCount =
        int.tryParse('${v.progress['required_count'] ?? 0}') ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Verification Status Card (compact layout: single-line title + top-end badge)
        Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isApproved
                  ? const Color(0xFF10B981).withValues(alpha: 0.4)
                  : (isPending
                        ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
                        : c.border),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 34.r,
                    height: 34.r,
                    decoration: BoxDecoration(
                      color: isApproved
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : (isPending
                                ? const Color(
                                    0xFFF59E0B,
                                  ).withValues(alpha: 0.15)
                                : (isDark
                                      ? const Color(0xFF1F2430)
                                      : const Color(0xFFECEFF3))),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Center(
                      child: Icon(
                        isApproved
                            ? Icons.verified_rounded
                            : (isPending
                                  ? Icons.hourglass_top_rounded
                                  : Icons.shield_outlined),
                        color: isApproved
                            ? const Color(0xFF10B981)
                            : (isPending
                                  ? const Color(0xFFF59E0B)
                                  : c.textSecondary),
                        size: 18.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      isAr
                          ? 'حالة توثيق النشاط التجاري'
                          : 'Business Verification Status',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: isApproved
                          ? (isDark
                                ? const Color(0xFF0F2F24)
                                : const Color(0xFFE6F4EA))
                          : (isPending
                                ? (isDark
                                      ? const Color(0xFF332A0D)
                                      : const Color(0xFFFEF3C7))
                                : (isDark
                                      ? const Color(0xFF262C3A)
                                      : const Color(0xFFEFF1F4))),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      isApproved
                          ? (isAr ? 'موثّق' : 'Verified')
                          : (isPending
                                ? (isAr ? 'قيد المراجعة' : 'Under review')
                                : (isAr ? 'غير موثّق' : 'Unverified')),
                      style: TextStyle(
                        color: isApproved
                            ? const Color(0xFF27D796)
                            : (isPending
                                  ? const Color(0xFFF59E0B)
                                  : c.textSecondary),
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                isApproved
                    ? (isAr
                          ? 'نشاطك التجاري موثّق بالكامل ومؤهل لجميع المزايا.'
                          : 'Your business is verified and eligible for all features.')
                    : (v.pendingReviewNotice ??
                          (isPending
                              ? (isAr
                                    ? 'المستندات قيد المراجعة من فريق روديك.'
                                    : 'Your documents are under review by the Roadik team.')
                              : (isAr
                                    ? 'ارفع المستندات المطلوبة للحصول على شارة التوثيق.'
                                    : 'Upload the required documents to receive the verification badge.'))),
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 11.sp,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),

        // Section Title
        Row(
          children: [
            Expanded(
              child: Text(
                isAr ? 'المستندات المطلوبة للتوثيق' : 'Verification Documents',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (requiredCount > 0)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2330)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  isAr
                      ? '${v.progress['uploaded_count'] ?? 0} من $requiredCount'
                      : '${v.progress['uploaded_count'] ?? 0} / $requiredCount',
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 10.h),

        // Documents List (policy-driven: cropped_image, image, pdf, image_or_pdf, multi-file)
        for (final doc in v.documents)
          BusinessVerificationDocumentCard(
            document: doc,
            canUpload: v.canUpload,
            working: _working,
            isBusy: _working && _busyDocumentSlug == doc.slug,
            stagedImage: _stagedImages[doc.slug],
            onUpload: () => _uploadDocument(doc),
            onRecropStaged: () => _recropStagedDocument(doc),
            onDiscardStaged: () => _discardStagedDocument(doc),
            onConfirmStagedUpload: () => _confirmStagedDocumentUpload(doc),
            onDeleteMedia: (file) => _deleteDocumentMedia(doc, file),
          ),

        if (v.canSubmit) ...[
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? AppColors.roadikYellow
                    : AppColors.roadikRed,
                foregroundColor: isDark ? Colors.black : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                elevation: 0,
              ),
              onPressed: _working ? null : _submitVerification,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text(
                _working
                    ? AppStringsCatalog08.submitting.tr(context)
                    : AppStringsCatalog08.submitForReview.tr(context),
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ],
    );
  }
}


extension _BusinessWriteScreenUi7 on _BusinessWriteScreenState {
  Widget _buildVerificationShimmer(RoadikThemeColors c) {
    final baseColor = c.isDark
        ? const Color(0xFF141720)
        : const Color(0xFFE4E7EC);
    final highlightColor = c.isDark
        ? const Color(0xFF262C3A)
        : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Column(
        children: [
          Container(
            height: 110.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          SizedBox(height: 16.h),
          for (int i = 0; i < 3; i++) ...[
            Container(
              height: 75.h,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            SizedBox(height: 10.h),
          ],
        ],
      ),
    );
  }
}
