import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/chat/data/seller_api.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/chat/presentation/widgets/live_seller_profile_body.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_report_sheet.dart';
import 'package:roadik/injection_container.dart';

class LiveSellerProfileScreen extends StatefulWidget {
  const LiveSellerProfileScreen({
    super.key,
    required this.publicId,
    required this.name,
    this.category,
    this.city,
    this.phoneUrl,
    this.sellerApi,
    this.isOwnProfile = false,
    this.unpublishedBusinessNotice,
  });

  final String publicId;
  final String name;
  final String? category;
  final String? city;
  final String? phoneUrl;
  final SellerApi? sellerApi;
  final bool isOwnProfile;
  final String? unpublishedBusinessNotice;

  @override
  State<LiveSellerProfileScreen> createState() =>
      _LiveSellerProfileScreenState();
}

class _LiveSellerProfileScreenState extends State<LiveSellerProfileScreen> {
  late final SellerApi _api =
      widget.sellerApi ??
      (sl.isRegistered<SellerApi>()
          ? sl<SellerApi>()
          : SellerApi(apiClient: sl<ApiClient>()));
  SellerDetail? _seller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _api.getSeller(widget.publicId);
      if (!mounted) return;
      final businessSlug = result.redirectBusinessSlug;
      if (businessSlug != null) {
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.sellerProfile,
          arguments: {'business_slug': businessSlug},
        );
        return;
      }
      setState(() {
        _seller = result.seller;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is DioException
            ? ApiResponseParser.exceptionFromDio(error).message
            : error is ApiException
            ? error.message
            : error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _showReportSheet(SellerDetail seller) async {
    if (!AppPreferences().isLoggedIn) {
      Navigator.pushNamed(context, AppRoutes.login);
      return;
    }

    final feedApi = sl.isRegistered<FeedApi>()
        ? sl<FeedApi>()
        : FeedApi(apiClient: sl<ApiClient>());

    final draft = await showModalBottomSheet<ContentReportDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReelReportSheet(
        target: ContentReportTarget.seller,
        targetTitle: AppStringsCatalog06.reportSeller,
        targetDescription: AppStringsCatalog06.reportSellerDescription,
        feedApi: feedApi,
      ),
    );

    if (draft == null || !mounted) return;

    try {
      final result = await feedApi.submitReport(
        target: ContentReportTarget.seller,
        targetSlugOrId: seller.publicId,
        reason: draft.effectiveReason,
        note: draft.details,
      );
      if (!mounted) return;
      if (result.success) {
        AppToast.showSuccess(
          context,
          result.message ?? AppStringsCatalog10.reportSubmitted.tr(context),
        );
      } else if (result.redirectBusinessSlug != null) {
        AppToast.showInfo(
          context,
          result.message ?? 'يرجى تقديم البلاغ عبر صفحة النشاط التجاري للبائع',
        );
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.sellerProfile,
          arguments: {'business_slug': result.redirectBusinessSlug},
        );
      } else {
        AppToast.showError(
          context,
          result.message ?? AppStringsCatalog04.error.tr(context),
        );
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final seller = _seller;
    final displayName = seller?.name ?? widget.name;
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: MainAppbar(
        title: displayName,
        showBottomBorder: true,
        actions: [
          if (seller != null && !widget.isOwnProfile)
            PopupMenuButton<String>(
              key: const ValueKey('seller-more-actions'),
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                if (value == 'report') {
                  _showReportSheet(seller);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  key: const ValueKey('seller-action-report'),
                  value: 'report',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.flag_outlined,
                        size: 20,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(width: 8),
                      Text(AppStringsCatalog06.reportSeller.tr(context)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: LiveSellerProfileBody(
        seller: seller,
        loading: _loading,
        error: _error,
        displayName: displayName,
        fallbackCategory: widget.category,
        fallbackCity: widget.city,
        isOwnProfile: widget.isOwnProfile,
        topBanner: widget.unpublishedBusinessNotice != null
            ? _buildUnpublishedBusinessBanner(context)
            : null,
        onRetry: _load,
        onRefresh: _load,
        onChat: () => LeadContactCoordinator.instance.startChat(
          context: context,
          isDemo: false,
          targetType: LeadTargetType.seller,
          targetReference: seller!.publicId,
          counterpartyName: displayName,
          contextLabel: displayName,
        ),
        onPhone: seller?.phoneUrl == null
            ? null
            : () => LeadContactCoordinator.instance.startPhoneContact(
                context: context,
                isDemo: false,
                targetType: LeadTargetType.seller,
                targetReference: seller!.publicId,
                phoneUrl: seller.phoneUrl!,
                counterpartyName: displayName,
                contextLabel: displayName,
              ),
      ),
    );
  }

  Widget _buildUnpublishedBusinessBanner(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final title = isAr
        ? 'ملف نشاطك التجاري غير منشور بعد'
        : 'Business profile not published yet';
    final actionLabel = isAr ? 'إدارة النشاط' : 'Manage';
    return Container(
      key: const ValueKey('seller-profile-unpublished-business-banner'),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF2B2008).withValues(alpha: 0.72)
            : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.45 : 0.5),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.storefront_rounded,
            color: const Color(0xFFF59E0B),
            size: 16.sp,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF78350F),
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          InkWell(
            key: const ValueKey('seller-banner-open-business-management'),
            borderRadius: BorderRadius.circular(7.r),
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.businessManagement,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                borderRadius: BorderRadius.circular(7.r),
              ),
              child: Text(
                actionLabel,
                style: TextStyle(
                  color: isDark ? Colors.black : Colors.white,
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
