import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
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
  });

  final String publicId;
  final String name;
  final String? category;
  final String? city;
  final String? phoneUrl;
  final SellerApi? sellerApi;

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
}
