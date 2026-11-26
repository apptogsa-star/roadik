import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';

import 'business_write_api.dart';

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

  late int _selectedTab = widget.initialTab;
  bool _loading = true;
  bool _loadingBranches = false;
  bool _loadingVerification = false;
  bool _working = false;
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

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final value = await widget.api.getProfile();
      if (mounted) setState(() => _state = value);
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
      if (mounted) setState(() => _verification = v);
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
        AppToast.showSuccess(context, 'تم نشر النشاط التجاري بنجاح');
      }
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _showError(Object error) => AppToast.showError(
    context,
    businessErrorText(error, context: context),
  );

  Future<void> _openBranchForm(BusinessBranch? branch) async {
    final cities = _branchList?.cities ?? _state?.cities ?? const [];
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _BranchFormScreen(
          api: widget.api,
          branch: branch,
          cities: cities,
        ),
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
        title: Text(AppStrings.deleteBranchConfirm.tr(dialog)),
        content: Text(branch.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppStrings.cancelAction.tr(dialog)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(AppStrings.deleteAction.tr(dialog)),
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

  Future<void> _uploadDocument(BusinessDocument doc) async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;
    setState(() => _working = true);
    try {
      await widget.api.uploadDocument(doc.slug, image.path);
      await _loadVerification();
      if (mounted) {
        AppToast.showSuccess(context, 'تم رفع المستند بنجاح');
      }
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _submitVerification() async {
    setState(() => _working = true);
    try {
      await widget.api.submitVerification();
      await _loadVerification();
      if (mounted) {
        AppToast.showSuccess(
          context,
          'تم تقديم طلب التوثيق للمراجعة بنجاح',
        );
      }
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final c = AppColors.of(context);
    final isDark = c.isDark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0D1017) : const Color(0xFFF8F9FB),
      appBar: MainAppbar(
        title: AppStrings.businessManagement.tr(context),
        showBottomBorder: true,
      ),
      body: _loading && state == null
          ? _buildBusinessWriteShimmer(context, c)
          : _error != null && state == null
              ? _BusinessError(message: _error!, onRetry: _load)
              : state == null
                  ? _BusinessError(
                      message: AppStrings.businessUnavailable.tr(context),
                      onRetry: _load,
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        await _load();
                        if (_selectedTab == 1) await _loadBranches();
                        if (_selectedTab == 2) await _loadVerification();
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          16.w,
                          14.h,
                          16.w,
                          MediaQuery.of(context).padding.bottom + 48.h,
                        ),
                        children: [
                          if (_error != null)
                            _BusinessError(message: _error!, onRetry: _load),
                          if (state.profile == null && state.canCreate)
                            BusinessProfileForm(
                              api: widget.api,
                              state: state,
                              onSaved: () async {
                                if (widget.onProfileCreated != null) {
                                  await widget.onProfileCreated!.call();
                                } else {
                                  try {
                                    await context
                                        .read<AuthCubit>()
                                        .refreshCurrentUser();
                                  } on ProviderNotFoundException {
                                    // Standalone previews can omit the auth scope.
                                  }
                                }
                                await _load();
                              },
                            )
                          else if (state.profile == null)
                            Text(
                              AppStrings.businessProfileCreateUnavailable.tr(context),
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
                                      backgroundColor: AppColors.roadikYellow,
                                      foregroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14.r),
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: _working ? null : _publish,
                                    icon: const Icon(Icons.public_rounded, size: 20),
                                    label: Text(
                                      _working
                                          ? AppStrings.publishing.tr(context)
                                          : AppStrings.publishBusiness.tr(context),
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

  // ─── Shimmer Loading Skeleton (Web Parity) ──────────────────────
  Widget _buildBusinessWriteShimmer(BuildContext context, RoadikThemeColors c) {
    final baseColor = c.isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC);
    final highlightColor = c.isDark ? const Color(0xFF262C3A) : const Color(0xFFF2F4F7);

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

  // ─── Header Card (Matching goroadik.com/dashboard/business) ──────
  Widget _buildBusinessHeaderCard(
    BuildContext context,
    BusinessProfile profile,
    RoadikThemeColors c,
  ) {
    final fields = profile.fields;
    final typeName = fields['business_type_name']?.toString() ??
        fields['business_type']?.toString() ??
        'معرض سيارات';
    final cityName = fields['city_name']?.toString() ??
        fields['city']?.toString() ??
        'مدينة نصر';
    final logoUrl = (fields['logo_url'] ?? fields['logo'])?.toString();
    final isVerified = fields['is_verified'] == true ||
        fields['verified'] == true ||
        profile.status == 'verified' ||
        fields['verification_status'] == 'approved';

    final slug = fields['slug']?.toString() ??
        fields['username']?.toString() ??
        profile.id;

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
                color: AppColors.roadikYellow.withValues(alpha: 0.5),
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
                        color: AppColors.roadikYellow,
                        size: 20.sp,
                      ),
                    ),
                  )
                : Center(
                    child: FaIcon(
                      FontAwesomeIcons.store,
                      color: AppColors.roadikYellow,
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
                SizedBox(height: 2.h),
                Text(
                  '$typeName · $cityName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: c.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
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
                            ? (isDark ? const Color(0xFF0D3325) : const Color(0xFFE8FDF3))
                            : (isDark ? const Color(0xFF332A0D) : const Color(0xFFFEF3C7)),
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: profile.status == 'published'
                              ? (isDark ? const Color(0xFF1A6B4C) : const Color(0xFFA7F3D0))
                              : (isDark ? const Color(0xFF6B581A) : const Color(0xFFFDE68A)),
                        ),
                      ),
                      child: Text(
                        profile.status == 'published'
                            ? 'منشور'
                            : (profile.status == 'draft' ? 'مسودة' : profile.status),
                        style: TextStyle(
                          color: profile.status == 'published'
                              ? (isDark ? const Color(0xFF38E5A0) : const Color(0xFF047857))
                              : (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309)),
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
                          color: isDark ? const Color(0xFF0F2F24) : const Color(0xFFE6F4EA),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: isDark ? const Color(0xFF1F5C46) : const Color(0xFF81C995),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              color: isDark ? const Color(0xFF27D796) : const Color(0xFF137333),
                              size: 11.sp,
                            ),
                            SizedBox(width: 3.w),
                            Text(
                              'موثّق',
                              style: TextStyle(
                                color: isDark ? const Color(0xFF27D796) : const Color(0xFF137333),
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
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints.tightFor(width: 32.r, height: 32.r),
            icon: FaIcon(
              FontAwesomeIcons.arrowUpRightFromSquare,
              size: 13.sp,
              color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
            ),
            tooltip: 'عرض الملف الشخصي العام',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.sellerProfile,
                arguments: {'business_slug': slug},
              );
            },
          ),
        ],
      ),
    );
  }

  // ─── Segmented Navigation Tabs ──────────────────────────────────
  Widget _buildTabBar(BuildContext context, RoadikThemeColors c) {
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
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
            label: isAr ? 'التفاصيل' : AppStrings.businessDetails.tr(context),
            icon: Icons.storefront_rounded,
            c: c,
          ),
          SizedBox(width: 5.w),
          _buildTabItem(
            context,
            index: 1,
            label: AppStrings.businessBranches.tr(context),
            icon: Icons.store_mall_directory_rounded,
            c: c,
          ),
          SizedBox(width: 5.w),
          _buildTabItem(
            context,
            index: 2,
            label: AppStrings.verification.tr(context),
            icon: Icons.verified_user_rounded,
            c: c,
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(
    BuildContext context, {
    required int index,
    required String label,
    required IconData icon,
    required RoadikThemeColors c,
  }) {
    final isSelected = _selectedTab == index;
    final isDark = c.isDark;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _selectedTab = index);
          if (index == 1 && _branchList == null) {
            _loadBranches();
          } else if (index == 2 && _verification == null) {
            _loadVerification();
          }
        },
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
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                          .withValues(alpha: 0.28),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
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
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected
                          ? (isDark ? Colors.black : Colors.white)
                          : (isDark ? Colors.white70 : Colors.black87),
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

  // ─── Branches Tab View ───────────────────────────────────────────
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
              AppStrings.businessBranches.tr(context),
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
                  backgroundColor: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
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
                  AppStrings.addBranch.tr(context),
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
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
                    AppStrings.noBranches.tr(context),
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
                    color: (branch.isPrimary
                            ? const Color(0xFF10B981)
                            : AppColors.roadikYellow)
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
                          : AppColors.roadikYellow,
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
                              AppStrings.primaryBranch.tr(context),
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
                    tooltip: AppStrings.deleteBranch.tr(context),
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
              Divider(
                height: 20.h,
                color: c.border,
              ),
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
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 12.sp,
                      ),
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
                  Icon(
                    Icons.phone_outlined,
                    color: c.textMuted,
                    size: 15.sp,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    branch.fields['phone'].toString(),
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 12.sp,
                    ),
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
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                    side: BorderSide(
                      color: isDark ? const Color(0xFF2E3547) : Colors.grey.shade300,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: Text(
                    AppStrings.editBranch.tr(context),
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: c.textPrimary,
                    ),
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
    final baseColor = c.isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC);
    final highlightColor = c.isDark ? const Color(0xFF262C3A) : const Color(0xFFF2F4F7);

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

  // ─── Verification Tab View ────────────────────────────────────────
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
          label: Text(AppStrings.retry.tr(context)),
        ),
      );
    }

    final isApproved = v.status == 'approved' || v.status == 'verified';
    final isPending = v.status == 'pending' || v.status == 'under_review';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Verification Status Card
        Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16.r),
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
                children: [
                  Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: isApproved
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : (isPending
                              ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                              : (isDark ? const Color(0xFF1F2430) : const Color(0xFFECEFF3))),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Center(
                      child: Icon(
                        isApproved
                            ? Icons.verified_rounded
                            : (isPending ? Icons.hourglass_top_rounded : Icons.shield_outlined),
                        color: isApproved
                            ? const Color(0xFF10B981)
                            : (isPending ? const Color(0xFFF59E0B) : c.textSecondary),
                        size: 22.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'حالة توثيق النشاط التجاري',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          isApproved
                              ? 'نشاطك التجاري موثّق بالكامل ومؤهل لجميع المزايا.'
                              : (isPending
                                  ? 'المستندات قيد المراجعة من فريق روديك.'
                                  : 'ارفع المستندات المطلوبة للحصول على شارة التوثيق.'),
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 11.5.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: isApproved
                          ? (isDark ? const Color(0xFF0F2F24) : const Color(0xFFE6F4EA))
                          : (isPending
                              ? (isDark ? const Color(0xFF332A0D) : const Color(0xFFFEF3C7))
                              : (isDark ? const Color(0xFF262C3A) : const Color(0xFFEFF1F4))),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      isApproved
                          ? 'موثّق'
                          : (isPending ? 'قيد المراجعة' : 'غير موثّق'),
                      style: TextStyle(
                        color: isApproved
                            ? const Color(0xFF27D796)
                            : (isPending ? const Color(0xFFF59E0B) : c.textSecondary),
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 18.h),

        // Section Title
        Text(
          'المستندات المطلوبة للتوثيق',
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10.h),

        // Documents List
        for (final doc in v.documents)
          _buildDocumentCard(context, doc, c, v.canUpload),

        if (v.canSubmit) ...[
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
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
                    ? AppStrings.submitting.tr(context)
                    : AppStrings.submitForReview.tr(context),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDocumentCard(
    BuildContext context,
    BusinessDocument doc,
    RoadikThemeColors c,
    bool canUpload,
  ) {
    final isDark = c.isDark;
    final isApproved = doc.status == 'approved';
    final isUploaded = doc.status == 'uploaded' || doc.status == 'pending' || isApproved;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isApproved
              ? const Color(0xFF10B981).withValues(alpha: 0.3)
              : (isUploaded
                  ? const Color(0xFFF59E0B).withValues(alpha: 0.3)
                  : c.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: (isApproved
                          ? const Color(0xFF10B981)
                          : (isUploaded ? const Color(0xFFF59E0B) : Colors.grey))
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Center(
                  child: Icon(
                    isApproved
                        ? Icons.check_circle_rounded
                        : (isUploaded
                            ? Icons.description_rounded
                            : Icons.upload_file_rounded),
                    color: isApproved
                        ? const Color(0xFF10B981)
                        : (isUploaded ? const Color(0xFFF59E0B) : c.textSecondary),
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
                      doc.label,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: isApproved
                      ? (isDark ? const Color(0xFF0F2F24) : const Color(0xFFE6F4EA))
                      : (doc.status == 'pending'
                          ? (isDark ? const Color(0xFF332A0D) : const Color(0xFFFEF3C7))
                          : (isDark ? const Color(0xFF262C3A) : const Color(0xFFEFF1F4))),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  isApproved
                      ? 'معتمد'
                      : (doc.status == 'pending'
                          ? 'قيد المراجعة'
                          : (isUploaded ? 'مرفوع' : 'مطلوب الرفع')),
                  style: TextStyle(
                    color: isApproved
                        ? const Color(0xFF27D796)
                        : (doc.status == 'pending'
                            ? const Color(0xFFF59E0B)
                            : (isUploaded ? const Color(0xFF29B6F6) : c.textSecondary)),
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (canUpload) ...[
            SizedBox(height: 10.h),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  side: BorderSide(
                    color: isDark ? const Color(0xFF2E3547) : Colors.grey.shade300,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                onPressed: _working ? null : () => _uploadDocument(doc),
                icon: const Icon(Icons.upload_rounded, size: 14),
                label: Text(
                  isUploaded ? 'استبدال المستند' : 'رفع المستند',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVerificationShimmer(RoadikThemeColors c) {
    final baseColor = c.isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC);
    final highlightColor = c.isDark ? const Color(0xFF262C3A) : const Color(0xFFF2F4F7);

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
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() {
        if (logo) {
          _logoPath = file.path;
          _removeLogo = false;
        } else {
          _coverPath = file.path;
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
        setState(() => _error = AppStrings.noCoordinatesFound.tr(context));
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
      setState(() => _error = AppStrings.chooseBusinessTypeAndCity.tr(context));
      return;
    }
    if (_creating &&
        _phone.text.trim().isEmpty &&
        _whatsapp.text.trim().isEmpty) {
      setState(() => _error = AppStrings.addContactForFirstBranch.tr(context));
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
    final slug = profileFields['slug']?.toString() ??
        profileFields['username']?.toString() ??
        widget.state.profile?.id ?? '';

    InputDecoration fieldDeco(String label, {IconData? icon, String? hint}) {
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
            ? Icon(icon, color: isDark ? Colors.white54 : Colors.black45, size: 16.sp)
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
          borderSide: const BorderSide(color: AppColors.roadikYellow, width: 1.5),
        ),
      );
    }

    return Form(
      key: _form,
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          Text(
            _creating
                ? AppStrings.createBusiness.tr(context)
                : AppStrings.businessDetails.tr(context),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          SizedBox(height: 12.h),
          if (_error != null) _InlineError(_error!),

          // Notice Banner (Web Parity)
          if (!_creating) ...[
            Container(
              margin: EdgeInsets.only(bottom: 16.h),
              padding: EdgeInsets.all(12.r),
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
                    color: AppColors.roadikYellow,
                    size: 18.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'نوع النشاط التجاري · معرض سيارات · يُحدَّد عند التسجيل ولا يمكن تغييره.',
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'يُدار الهاتف وواتساب لكل فرع بحيث يصل العملاء إلى الموقع الصحيح.',
                          style: TextStyle(
                            color: isDark ? Colors.white60 : Colors.black54,
                            fontSize: 10.5.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Section: صور العلامة التجارية (Branding Images)
            Text(
              'صور العلامة التجارية',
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
                                  child: Icon(Icons.panorama_outlined, color: Colors.grey),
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
                                          'صورة الغلاف (9:4) - حد أدنى 450×200',
                                          style: TextStyle(
                                            color: isDark ? Colors.white38 : Colors.black38,
                                            fontSize: 10.5.sp,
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
                                  ? 'رفع الغلاف'
                                  : 'استبدال الغلاف',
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
                                  : () => setState(() => _removeCover = !_removeCover),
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
                      color: isDark ? const Color(0xFF1E222D) : const Color(0xFFEFF1F4),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: AppColors.roadikYellow.withValues(alpha: 0.4),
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
                                    color: AppColors.roadikYellow,
                                    size: 24.sp,
                                  ),
                                ),
                              )
                            : Center(
                                child: FaIcon(
                                  FontAwesomeIcons.store,
                                  color: AppColors.roadikYellow,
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
                          'شعار النشاط التجاري (1:1)',
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'نسبة مربعة 1:1 · حد أدنى 256×256',
                          style: TextStyle(
                            color: isDark ? Colors.white54 : Colors.black54,
                            fontSize: 10.5.sp,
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
                                    ? 'رفع الشعار'
                                    : 'استبدال الشعار',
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
                                    : () => setState(() => _removeLogo = !_removeLogo),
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
            SizedBox(height: 18.h),

            // Section: بيانات النشاط
            Text(
              'بيانات النشاط التجاري',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10.h),
          ],

          // Business Name
          TextFormField(
            controller: _name,
            style: TextStyle(
              fontSize: 12.5.sp,
              color: isDark ? Colors.white : Colors.black87,
            ),
            decoration: fieldDeco(
              AppStrings.businessName.tr(context),
              icon: Icons.storefront_outlined,
            ),
            validator: (value) => value?.trim().isEmpty == true
                ? AppStrings.requiredField.tr(context)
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
              decoration: fieldDeco(
                'شعار النشاط (اختياري)',
                icon: Icons.badge_outlined,
                hint: 'مثل: خيارك الأول لشراء وصيانة السيارات',
              ),
            ),
            SizedBox(height: 10.h),

            // Public Username / Slug
            if (slug.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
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
                      color: AppColors.roadikYellow,
                      size: 18.sp,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'رابط المتجر العام',
                            style: TextStyle(
                              color: isDark ? Colors.white54 : Colors.black54,
                              fontSize: 10.sp,
                            ),
                          ),
                          Text(
                            'https://goroadik.com/businesses/$slug',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black87,
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 16.sp,
                        color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                      ),
                      tooltip: 'نسخ الرابط',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: 'https://goroadik.com/businesses/$slug'),
                        );
                        AppToast.showSuccess(context, 'تم نسخ الرابط بنجاح');
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ],

          // Types dropdown (When creating or option present)
          if (types.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              initialValue: types.any((item) => item.id == _typeId)
                  ? _typeId
                  : null,
              decoration: fieldDeco(
                AppStrings.businessTypeLabel.tr(context),
                icon: Icons.category_outlined,
              ),
              items: [
                for (final item in types)
                  DropdownMenuItem(value: item.id, child: Text(item.name)),
              ],
              onChanged: (value) => setState(() => _typeId = value),
            ),
            SizedBox(height: 10.h),
          ],

          // Cities dropdown (When creating)
          if (_creating && cities.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              initialValue: cities.any((item) => item.id == _cityId)
                  ? _cityId
                  : null,
              decoration: fieldDeco(
                AppStrings.firstBranchCity.tr(context),
                icon: Icons.location_city_outlined,
              ),
              items: [
                for (final item in cities)
                  DropdownMenuItem(value: item.id, child: Text(item.name)),
              ],
              onChanged: (value) => setState(() => _cityId = value),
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
            decoration: fieldDeco(
              AppStrings.businessDescription.tr(context),
              icon: Icons.description_outlined,
              hint: 'اكتب نبذة تعريفية بالنشاط والخدمات التي يقدمها...',
            ),
          ),
          SizedBox(height: 12.h),

          if (_creating) ...[
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: fieldDeco(
                AppStrings.firstBranchPhone.tr(context),
                icon: Icons.phone_outlined,
              ),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: _whatsapp,
              keyboardType: TextInputType.phone,
              decoration: fieldDeco(
                AppStrings.firstBranchWhatsapp.tr(context),
                icon: Icons.chat_bubble_outline_rounded,
              ),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: _country,
              textCapitalization: TextCapitalization.characters,
              decoration: fieldDeco(
                AppStrings.countryIso2.tr(context),
                icon: Icons.flag_outlined,
              ),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: _address,
              decoration: fieldDeco(
                AppStrings.firstBranchAddress.tr(context),
                icon: Icons.pin_drop_outlined,
              ),
            ),
            SizedBox(height: 8.h),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _working ? null : _geocode,
                icon: const Icon(Icons.location_searching),
                label: Text(AppStrings.findCoordinates.tr(context)),
              ),
            ),
            if (_latitude != null && _longitude != null)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Text(
                  '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
                  style: TextStyle(
                    color: AppColors.roadikYellow,
                    fontSize: 11.sp,
                  ),
                ),
              ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _working ? null : () => _pick(true),
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    _logoPath == null
                        ? AppStrings.chooseLogo.tr(context)
                        : AppStrings.selectedStatus.tr(context),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _working ? null : () => _pick(false),
                  icon: const Icon(Icons.panorama_outlined),
                  label: Text(
                    _coverPath == null
                        ? AppStrings.chooseCover.tr(context)
                        : AppStrings.selectedStatus.tr(context),
                  ),
                ),
              ],
            ),
          ],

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
                backgroundColor: AppColors.roadikYellow,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                elevation: 0,
              ),
              onPressed: _working ? null : _save,
              child: _working
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.black,
                      ),
                    )
                  : Text(
                      _creating
                          ? AppStrings.createBusiness.tr(context)
                          : AppStrings.saveChanges.tr(context),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _buildFieldDeco({
  required BuildContext context,
  required String label,
  IconData? icon,
  String? hint,
  bool isDark = true,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: TextStyle(
      color: isDark ? Colors.white70 : Colors.black54,
      fontSize: 13.sp,
    ),
    hintStyle: TextStyle(
      color: isDark ? Colors.white30 : Colors.black26,
      fontSize: 12.sp,
    ),
    filled: true,
    fillColor: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
    prefixIcon: icon != null
        ? Icon(icon, color: isDark ? Colors.white54 : Colors.black45, size: 18.sp)
        : null,
    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: AppColors.roadikYellow, width: 1.5),
    ),
  );
}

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
        builder: (_) => _BranchFormScreen(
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
        title: Text(AppStrings.deleteBranchConfirm.tr(dialog)),
        content: Text(branch.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppStrings.cancelAction.tr(dialog)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(AppStrings.deleteAction.tr(dialog)),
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.of(context).surface,
      appBar: MainAppbar(
        title: AppStrings.businessBranches.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      floatingActionButton: _list == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppColors.roadikYellow,
              foregroundColor: Colors.black,
              onPressed: () => _edit(null),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                AppStrings.addBranch.tr(context),
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
              ),
            ),
      body: _loading && _list == null
          ? _buildBranchesShimmer(isDark)
          : _error != null && _list == null
              ? _BusinessError(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                    children: [
                      if (_error != null) _BusinessError(message: _error!, onRetry: _load),

                      // Header Overview Card
                      Container(
                        margin: EdgeInsets.only(bottom: 16.h),
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF141720) : Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: isDark ? const Color(0xFF262C3A) : Colors.grey.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44.r,
                              height: 44.r,
                              decoration: BoxDecoration(
                                color: AppColors.roadikYellow.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.store_mall_directory_rounded,
                                  color: AppColors.roadikYellow,
                                  size: 22.sp,
                                ),
                              ),
                            ),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        AppStrings.businessBranches.tr(context),
                                        style: TextStyle(
                                          color: isDark ? Colors.white : Colors.black87,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.roadikYellow.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(8.r),
                                        ),
                                        child: Text(
                                          '${_list?.branches.length ?? 0} ${AppStrings.branch.tr(context)}',
                                          style: TextStyle(
                                            color: AppColors.roadikYellow,
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    AppStrings.branchesContact.tr(context),
                                    style: TextStyle(
                                      color: isDark ? Colors.white54 : Colors.black54,
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (_list != null && _list!.branches.isEmpty)
                        Container(
                          padding: EdgeInsets.all(28.r),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF141720) : Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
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
                                AppStrings.noBranches.tr(context),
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
                          Container(
                            margin: EdgeInsets.only(bottom: 12.h),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF141720) : Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: branch.isPrimary
                                    ? const Color(0xFF10B981).withValues(alpha: 0.4)
                                    : (isDark ? const Color(0xFF262C3A) : Colors.grey.withValues(alpha: 0.18)),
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
                                          color: (branch.isPrimary ? const Color(0xFF10B981) : AppColors.roadikYellow)
                                              .withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(10.r),
                                        ),
                                        child: Center(
                                          child: Icon(
                                            branch.isPrimary ? Icons.star_rounded : Icons.storefront_rounded,
                                            color: branch.isPrimary ? const Color(0xFF10B981) : AppColors.roadikYellow,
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
                                                color: isDark ? Colors.white : Colors.black87,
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
                                                    AppStrings.primaryBranch.tr(context),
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
                                      if (_list!.branches.length > 1)
                                        IconButton(
                                          tooltip: AppStrings.deleteBranch.tr(context),
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            color: Colors.red.shade400,
                                            size: 20.sp,
                                          ),
                                          onPressed: () => _delete(branch),
                                        ),
                                    ],
                                  ),

                                  // Details: Address, Phone
                                  if ((branch.fields['address'] != null &&
                                          branch.fields['address'].toString().trim().isNotEmpty) ||
                                      (branch.fields['phone'] != null &&
                                          branch.fields['phone'].toString().trim().isNotEmpty)) ...[
                                    Divider(
                                      height: 20.h,
                                      color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
                                    ),
                                  ],

                                  if (branch.fields['address'] != null &&
                                      branch.fields['address'].toString().trim().isNotEmpty) ...[
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.pin_drop_outlined,
                                          color: isDark ? Colors.white38 : Colors.black38,
                                          size: 15.sp,
                                        ),
                                        SizedBox(width: 6.w),
                                        Expanded(
                                          child: Text(
                                            branch.fields['address'].toString(),
                                            style: TextStyle(
                                              color: isDark ? Colors.white70 : Colors.black87,
                                              fontSize: 12.sp,
                                            ),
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
                                        Icon(
                                          Icons.phone_outlined,
                                          color: isDark ? Colors.white38 : Colors.black38,
                                          size: 15.sp,
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          branch.fields['phone'].toString(),
                                          style: TextStyle(
                                            color: isDark ? Colors.white70 : Colors.black87,
                                            fontSize: 12.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 6.h),
                                  ],

                                  SizedBox(height: 6.h),

                                  // Action row
                                  Row(
                                    children: [
                                      const Spacer(),
                                      OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                                          side: BorderSide(
                                            color: isDark ? const Color(0xFF2E3547) : Colors.grey.shade300,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10.r),
                                          ),
                                        ),
                                        icon: const Icon(Icons.edit_outlined, size: 15),
                                        label: Text(
                                          AppStrings.editBranch.tr(context),
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: isDark ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                        onPressed: () => _edit(branch),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      SizedBox(height: 60.h),
                    ],
                  ),
                ),
    );
  }

  Widget _buildBranchesShimmer(bool isDark) {
    final baseColor = isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC);
    final highlightColor = isDark ? const Color(0xFF262C3A) : const Color(0xFFF2F4F7);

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

class _BranchFormScreen extends StatefulWidget {
  const _BranchFormScreen({
    required this.api,
    required this.branch,
    required this.cities,
  });
  final BusinessWriteApi api;
  final BusinessBranch? branch;
  final List<BusinessOption> cities;
  @override
  State<_BranchFormScreen> createState() => _BranchFormScreenState();
}

class _BranchFormScreenState extends State<_BranchFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _whatsapp;
  late final TextEditingController _country;
  late final TextEditingController _address;
  String? _cityId;
  double? _latitude;
  double? _longitude;
  bool _primary = false;
  bool _working = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final data = widget.branch?.fields ?? const <String, dynamic>{};
    _name = TextEditingController(text: data['name']?.toString() ?? '');
    _phone = TextEditingController(text: data['phone']?.toString() ?? '');
    _whatsapp = TextEditingController(text: data['whatsapp']?.toString() ?? '');
    _country = TextEditingController(
      text: data['country_iso2']?.toString() ?? 'EG',
    );
    _address = TextEditingController(text: data['address']?.toString() ?? '');
    _cityId = widget.branch?.cityId;
    _primary = widget.branch?.isPrimary ?? false;
    _latitude = double.tryParse(data['latitude']?.toString() ?? '');
    _longitude = double.tryParse(data['longitude']?.toString() ?? '');
  }

  @override
  void dispose() {
    for (final controller in [_name, _phone, _whatsapp, _country, _address]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _geocode() async {
    if (_address.text.trim().isEmpty) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final result = await widget.api.geocode(_address.text, cityId: _cityId);
      if (!mounted) return;
      if (result.latitude == null || result.longitude == null) {
        setState(() => _error = 'No coordinates found for this address.');
      } else {
        setState(() {
          _latitude = result.latitude;
          _longitude = result.longitude;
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
    if (_cityId == null) {
      setState(() => _error = 'Choose a city.');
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
      'country_iso2': _country.text.trim().toUpperCase(),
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.of(context).surface,
      appBar: MainAppbar(
        title: (widget.branch == null ? AppStrings.addBranch : AppStrings.editBranch).tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          children: [
            if (_error != null) _InlineError(_error!),

            TextFormField(
              controller: _name,
              decoration: _buildFieldDeco(
                context: context,
                label: AppStrings.branchName.tr(context),
                icon: Icons.storefront_outlined,
                isDark: isDark,
              ),
              validator: (value) => value?.trim().isEmpty == true
                  ? AppStrings.requiredField.tr(context)
                  : null,
            ),
            SizedBox(height: 12.h),

            DropdownButtonFormField<String>(
              initialValue: widget.cities.any((city) => city.id == _cityId)
                  ? _cityId
                  : null,
              decoration: _buildFieldDeco(
                context: context,
                label: AppStrings.city.tr(context),
                icon: Icons.location_city_outlined,
                isDark: isDark,
              ),
              items: [
                for (final city in widget.cities)
                  DropdownMenuItem(value: city.id, child: Text(city.name)),
              ],
              onChanged: (value) => setState(() => _cityId = value),
            ),
            SizedBox(height: 12.h),

            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: _buildFieldDeco(
                context: context,
                label: AppStrings.phoneLabel.tr(context),
                icon: Icons.phone_outlined,
                isDark: isDark,
              ),
            ),
            SizedBox(height: 12.h),

            TextFormField(
              controller: _whatsapp,
              keyboardType: TextInputType.phone,
              decoration: _buildFieldDeco(
                context: context,
                label: AppStrings.whatsappLabel.tr(context),
                icon: Icons.chat_bubble_outline_rounded,
                isDark: isDark,
              ),
            ),
            SizedBox(height: 12.h),

            TextFormField(
              controller: _country,
              textCapitalization: TextCapitalization.characters,
              decoration: _buildFieldDeco(
                context: context,
                label: AppStrings.countryIso2.tr(context),
                icon: Icons.flag_outlined,
                isDark: isDark,
              ),
            ),
            SizedBox(height: 12.h),

            TextFormField(
              controller: _address,
              decoration: _buildFieldDeco(
                context: context,
                label: AppStrings.address.tr(context),
                icon: Icons.pin_drop_outlined,
                isDark: isDark,
              ),
            ),
            SizedBox(height: 8.h),

            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _working ? null : _geocode,
                icon: const Icon(Icons.location_searching),
                label: Text(AppStrings.findCoordinates.tr(context)),
              ),
            ),
            if (_latitude != null && _longitude != null)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Text(
                  '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
                  style: TextStyle(
                    color: AppColors.roadikYellow,
                    fontSize: 11.5.sp,
                  ),
                ),
              ),

            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF141720) : Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
                ),
              ),
              child: SwitchListTile(
                title: Text(
                  AppStrings.primaryBranch.tr(context),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'تعيين هذا الموقع كالفرع الرئيسي للنشاط التجاري',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black54,
                    fontSize: 11.sp,
                  ),
                ),
                activeTrackColor: AppColors.roadikYellow,
                value: _primary,
                onChanged: (value) => setState(() => _primary = value),
              ),
            ),
            SizedBox(height: 20.h),

            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.roadikYellow,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
                onPressed: _working ? null : _save,
                child: _working
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.black,
                        ),
                      )
                    : Text(
                        _working
                            ? AppStrings.saving.tr(context)
                            : AppStrings.saveChanges.tr(context),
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
    );
  }
}

class BusinessVerificationDocumentsScreen extends StatefulWidget {
  const BusinessVerificationDocumentsScreen({super.key, required this.api});
  final BusinessWriteApi api;
  @override
  State<BusinessVerificationDocumentsScreen> createState() =>
      _BusinessVerificationDocumentsScreenState();
}

class _BusinessVerificationDocumentsScreenState
    extends State<BusinessVerificationDocumentsScreen> {
  BusinessVerification? _verification;
  bool _loading = true;
  bool _working = false;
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
      final value = await widget.api.getVerification();
      if (mounted) setState(() => _verification = value);
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _upload(BusinessDocument document) async {
    if (_working || _verification?.canUpload != true) return;
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;
    setState(() => _working = true);
    try {
      await widget.api.uploadDocument(document.slug, image.path);
      await _load();
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _submit() async {
    if (_working || _verification?.canSubmit != true) return;
    setState(() => _working = true);
    try {
      await widget.api.submitVerification();
      await _load();
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.of(context).surface,
      appBar: MainAppbar(
        title: AppStrings.verification.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: _loading && _verification == null
          ? _buildVerificationShimmer(isDark)
          : _error != null && _verification == null
              ? _BusinessError(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                    children: [
                      if (_error != null) _InlineError(_error!),

                      // Verification Status Card
                      _buildStatusCard(isDark),
                      SizedBox(height: 16.h),

                      // Section Title
                      Text(
                        'المستندات المطلوبة للتوثيق',
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10.h),

                      // Document Cards
                      for (final document in _verification!.documents) ...[
                        Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(14.r),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF141720) : Colors.white,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: isDark ? const Color(0xFF262C3A) : Colors.grey.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42.r,
                                height: 42.r,
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1F2533) : const Color(0xFFEFF2F8),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.description_outlined,
                                    color: AppColors.roadikYellow,
                                    size: 22.sp,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      document.label,
                                      style: TextStyle(
                                        color: isDark ? Colors.white : Colors.black87,
                                        fontSize: 13.5.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    _buildDocumentStatusPill(document.status),
                                  ],
                                ),
                              ),
                              if (_verification!.canUpload)
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                                    side: BorderSide(
                                      color: isDark ? const Color(0xFF2E3547) : Colors.grey.shade300,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                  ),
                                  icon: const Icon(Icons.upload_file_rounded, size: 16),
                                  label: Text(
                                    document.status.isNotEmpty
                                        ? 'استبدال'
                                        : AppStrings.uploadDocument.tr(context),
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  onPressed: _working ? null : () => _upload(document),
                                ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: 16.h),

                      // Submit for Review Button
                      SizedBox(
                        width: double.infinity,
                        height: 48.h,
                        child: ElevatedButton(
                          key: const ValueKey('business-verification-submit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.roadikYellow,
                            foregroundColor: Colors.black,
                            disabledBackgroundColor: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
                            disabledForegroundColor: isDark ? Colors.white30 : Colors.black38,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _working || !_verification!.canSubmit ? null : _submit,
                          child: _working
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.black,
                                  ),
                                )
                              : Text(
                                  AppStrings.submitForReview.tr(context),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: 40.h),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatusCard(bool isDark) {
    final status = _verification?.status.toLowerCase() ?? '';
    final isVerified = status == 'verified' || status == 'approved';
    final isPending = status == 'pending' || status == 'under_review';

    if (isVerified) {
      return Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: const Color(0xFF0D281E),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFF10B981).withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            RoadikVerifiedBadge(size: 32.sp),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'نشاط تجاري موثّق',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'تم التحقق من بيانات النشاط والوثائق الرسمية بنجاح، وشارة التوثيق مفعّلة في ملفك التجاري.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (isPending) {
      return Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: const Color(0xFF2B2008),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.hourglass_top_rounded, color: const Color(0xFFF59E0B), size: 30.sp),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الوثائق قيد المراجعة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'تم استلام المستندات وجاري مراجعتها من قبل فريق العمل للتحقق من نشاطك التجاري.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : const Color(0xFFD6E2FF),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined, color: AppColors.roadikYellow, size: 28.sp),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.businessStatusPrefix.tr(context)}: ${_verification!.status.isNotEmpty ? _verification!.status : "غير موثّق"}',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'ارفع المستندات المطلوبة (السجل التجاري أو البطاقة الضريبية) لتأكيد نشاطك وتفعيل شارة التوثيق.',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.black54,
                    fontSize: 11.sp,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentStatusPill(String status) {
    final lower = status.toLowerCase();
    Color bg;
    Color fg;
    String label = status;

    if (lower == 'approved' || lower == 'accepted' || lower == 'verified') {
      bg = const Color(0xFF0F2F24);
      fg = const Color(0xFF27D796);
      label = 'معتمد';
    } else if (lower == 'pending' || lower == 'uploaded' || lower == 'under_review') {
      bg = const Color(0xFF2B2008);
      fg = const Color(0xFFF59E0B);
      label = 'قيد المراجعة';
    } else {
      bg = const Color(0xFF1F2430);
      fg = Colors.white54;
      label = status.isNotEmpty ? status : 'مطلوب';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 10.5.sp, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildVerificationShimmer(bool isDark) {
    final baseColor = isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC);
    final highlightColor = isDark ? const Color(0xFF262C3A) : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Container(
            height: 90.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            height: 110.h,
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          Container(
            height: 110.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
        ],
      ),
    );
  }
}


class _BusinessError extends StatelessWidget {
  const _BusinessError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(
            onPressed: onRetry,
            child: Builder(
              builder: (context) => Text(AppStrings.retry.tr(context)),
            ),
          ),
        ],
      ),
    ),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}

String businessErrorText(Object error, {BuildContext? context}) {
  String translate(String key) => context == null
      ? key
      : AppLocalizations.of(context)?.translate(key) ?? key;
  final apiError = error is DioException
      ? ApiResponseParser.exceptionFromDio(error)
      : error is ApiException
      ? error
      : null;
  if (apiError == null) {
    return error is FormatException
        ? translate(AppStrings.businessServerUnexpected)
        : translate(AppStrings.businessRetryError);
  }
  final fields = <String>[];
  if (apiError.errors is Map) {
    (apiError.errors as Map).forEach((key, value) {
      if (value is List) {
        fields.addAll(value.map((item) => item.toString()));
      } else if (value != null) {
        fields.add(value.toString());
      }
    });
  }
  return [
    apiError.message,
    ...fields,
  ].where((part) => part.isNotEmpty).toSet().join('\n');
}
