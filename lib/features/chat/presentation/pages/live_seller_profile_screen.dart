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
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';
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
  });

  final String publicId;
  final String name;
  final String? category;
  final String? city;
  final String? phoneUrl;
  final SellerApi? sellerApi;

  @override
  State<LiveSellerProfileScreen> createState() => _LiveSellerProfileScreenState();
}

class _LiveSellerProfileScreenState extends State<LiveSellerProfileScreen> {
  late final SellerApi _api = widget.sellerApi ??
      (sl.isRegistered<SellerApi>() ? sl<SellerApi>() : SellerApi(apiClient: sl<ApiClient>()));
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
    setState(() { _loading = true; _error = null; });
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
      setState(() { _seller = result.seller; _loading = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is DioException
            ? ApiResponseParser.exceptionFromDio(error).message
            : error is ApiException ? error.message : error.toString();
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
        targetTitle: AppStrings.reportSeller,
        targetDescription: AppStrings.reportSellerDescription,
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
          result.message ?? AppStrings.reportSubmitted.tr(context),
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
          result.message ?? AppStrings.error.tr(context),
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
          if (seller != null)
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
                      const Icon(Icons.flag_outlined, size: 20, color: Colors.redAccent),
                      const SizedBox(width: 8),
                      Text(AppStrings.reportSeller.tr(context)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _loading && seller == null
          ? const Center(child: CircularProgressIndicator())
          : seller == null
              ? Center(
                  key: const ValueKey('live-seller-error'),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error ?? AppStrings.error.tr(context),
                          style: const TextStyle(color: Colors.white70)),
                      TextButton(onPressed: _load,
                          child: Text(AppStrings.retry.tr(context))),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: EdgeInsets.only(bottom: 24.h),
                    children: [
                      if (seller.coverUrl != null)
                        Image.network(seller.coverUrl!, height: 150.h,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => SizedBox(height: 80.h)),
                      Padding(
                        padding: EdgeInsets.all(20.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(child: CircleAvatar(
                              radius: 38.r,
                              backgroundColor: const Color(0xFF1B1E26),
                              backgroundImage: seller.avatarUrl == null
                                  ? null : NetworkImage(seller.avatarUrl!),
                              child: seller.avatarUrl == null
                                  ? Icon(Icons.person_outline_rounded, size: 38.r,
                                      color: const Color(0xFFF5C518)) : null,
                            )),
                            SizedBox(height: 16.h),
                            Text(displayName, textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white,
                                    fontSize: 20.sp, fontWeight: FontWeight.bold)),
                            if ((seller.category ?? widget.category)?.trim().isNotEmpty == true) ...[
                              SizedBox(height: 8.h),
                              Text(seller.category ?? widget.category!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white70, fontSize: 13.sp)),
                            ],
                            if ((seller.city ?? widget.city)?.trim().isNotEmpty == true) ...[
                              SizedBox(height: 6.h),
                              Text(seller.city ?? widget.city!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white54, fontSize: 12.sp)),
                            ],
                            SizedBox(height: 26.h),
                            ElevatedButton.icon(
                              key: const ValueKey('live-seller-chat'),
                              onPressed: () => LeadContactCoordinator.instance.startChat(
                                context: context, isDemo: false,
                                targetType: LeadTargetType.seller,
                                targetReference: seller.publicId,
                                counterpartyName: displayName, contextLabel: displayName,
                              ),
                              icon: const Icon(Icons.chat_bubble_outline_rounded),
                              label: Text(AppStrings.message.tr(context)),
                            ),
                            if (seller.phoneUrl != null) ...[
                              SizedBox(height: 10.h),
                              OutlinedButton.icon(
                                key: const ValueKey('live-seller-phone'),
                                onPressed: () => LeadContactCoordinator.instance.startPhoneContact(
                                  context: context, isDemo: false,
                                  targetType: LeadTargetType.seller,
                                  targetReference: seller.publicId,
                                  phoneUrl: seller.phoneUrl!,
                                  counterpartyName: displayName, contextLabel: displayName,
                                ),
                                icon: const Icon(Icons.call_outlined),
                                label: Text(AppStrings.callAction.tr(context)),
                              ),
                            ],
                            SizedBox(height: 24.h),
                            Text(AppStrings.carReelsAndVideos.tr(context),
                                style: TextStyle(color: Colors.white,
                                    fontSize: 17.sp, fontWeight: FontWeight.bold)),
                            for (final reel in seller.reels)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: reel.posterUrl.isEmpty
                                    ? const Icon(Icons.movie_outlined, color: Colors.white70)
                                    : Image.network(reel.posterUrl, width: 54, height: 72,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => const Icon(Icons.movie_outlined)),
                                title: Text(reel.caption, maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white)),
                                onTap: () => Navigator.push(context, MaterialPageRoute(
                                  builder: (_) => ReelsScreen(initialReelSlug: reel.slug),
                                )),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
