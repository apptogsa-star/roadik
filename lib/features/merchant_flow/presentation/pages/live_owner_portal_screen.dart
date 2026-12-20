import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/utils/media_url_resolver.dart';
import 'package:roadik/features/chat/presentation/pages/chat_screen.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:roadik/injection_container.dart';
import '../owner_portal_section.dart';
import '../widgets/owner_portal_dashboard_overview.dart';
import '../widgets/owner_portal_empty_leads.dart';
import '../widgets/owner_portal_lead_card.dart';
import '../widgets/owner_portal_lead_filter_tabs.dart';
import '../widgets/owner_portal_loading_shimmer.dart';
import '../widgets/owner_portal_channels_chart_card.dart';
import '../widgets/owner_portal_funnel_chart_card.dart';
import '../widgets/owner_portal_generic_bar_chart_card.dart';
import '../widgets/owner_portal_pipeline_chart_card.dart';
import '../widgets/owner_portal_top_listings_card.dart';
import '../widgets/owner_portal_trend_chart_card.dart';

export '../owner_portal_section.dart';

class LiveOwnerPortalScreen extends StatefulWidget {
  const LiveOwnerPortalScreen({
    super.key,
    required this.section,
    this.portalApi,
    this.initialLeadReference,
    this.embedded = false,
    this.onSelectTab,
    this.refreshTrigger = 0,
  });

  final OwnerPortalSection section;
  final OwnerPortalApi? portalApi;
  final String? initialLeadReference;
  final bool embedded;
  final ValueChanged<int>? onSelectTab;
  final int refreshTrigger;

  @override
  State<LiveOwnerPortalScreen> createState() => _LiveOwnerPortalScreenState();
}

class _LiveOwnerPortalScreenState extends State<LiveOwnerPortalScreen> {
  void _updatePortalState(VoidCallback update) => setState(update);

  late final OwnerPortalApi _api = widget.portalApi ?? sl<OwnerPortalApi>();
  List<PortalReel> _reels = const [];
  List<PortalLead> _leads = const [];
  Map<String, dynamic> _dashboard = const {};
  PortalAnalytics? _analytics;
  bool _loading = true;
  bool _working = false;
  bool _hasMore = false;
  int _page = 0;
  String? _error;
  bool _isForbidden = false;
  bool _deepLinkOpened = false;
  String _leadsFilter = 'all';
  String _leadsSourceFilter = 'all';
  String _leadsChannelFilter = 'all';
  bool _showAdvancedLeadsFilters = false;
  final TextEditingController _leadsSearchController = TextEditingController();
  String _leadsSearchQuery = '';
  String _reelsStatusFilter = 'all';
  String _reelsTypeFilter = 'all';
  bool _hasBusinessProfile = AppPreferences().hasBusinessProfile;
  String? _unpublishedBusinessNotice;

  List<PortalLead> get _filteredLeads {
    final query = _leadsSearchQuery.trim().toLowerCase();
    if (query.isEmpty) return _leads;
    return _leads.where((lead) {
      final name = (lead.customerName ?? '').toLowerCase();
      final msg = (lead.message ?? '').toLowerCase();
      final contextLabel = (lead.contextLabel ?? '').toLowerCase();
      final phone = (lead.phoneUrl ?? '').toLowerCase();
      final ref = (lead.reference ?? '').toLowerCase();
      return name.contains(query) ||
          msg.contains(query) ||
          contextLabel.contains(query) ||
          phone.contains(query) ||
          ref.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _leadsSearchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant LiveOwnerPortalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTrigger != oldWidget.refreshTrigger) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasContent = switch (widget.section) {
      OwnerPortalSection.reels => _reels.isNotEmpty,
      OwnerPortalSection.leads => _leads.isNotEmpty,
      OwnerPortalSection.reports => _dashboard.isNotEmpty || _analytics != null,
    };
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: MainAppbar(
        title: _title(context),
        backBtn: !widget.embedded && Navigator.canPop(context),
        showBottomBorder: true,
        actions: [
          if (widget.section == OwnerPortalSection.reports)
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: colors.isDark
                      ? const Color(0xFF1E222D)
                      : const Color(0xFFEFF1F4),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.border.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.storefront_rounded,
                  color: colors.textPrimary,
                  size: 17,
                ),
              ),
              tooltip: AppStringsCatalog08.businessManagement.tr(context),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.businessManagement),
            ),
        ],
      ),
      body: !AppPreferences().isLoggedIn && widget.portalApi == null
          ? RoadikGuestPlaceholder(
              icon: Icons.store_rounded,
              title: _title(context),
              message: AppStringsCatalog10.merchantPortalGuestNotice.tr(
                context,
              ),
              onLoggedIn: _load,
            )
          : _loading && !hasContent
          ? OwnerPortalLoadingShimmer(section: widget.section)
          : _error != null && !hasContent
          ? _errorView()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  if (_unpublishedBusinessNotice != null)
                    _unpublishedBusinessBanner(),
                  if (_error != null) _errorView(compact: true),
                  switch (widget.section) {
                    OwnerPortalSection.reels => _reelsList(),
                    OwnerPortalSection.leads => _leadsList(),
                    OwnerPortalSection.reports => _report(),
                  },
                  if (_hasMore && widget.section != OwnerPortalSection.reports)
                    TextButton(
                      onPressed: _loading ? null : () => _load(next: true),
                      child: Text(AppStringsCatalog02.more.tr(context)),
                    ),
                  if (_loading && hasContent)
                    const OwnerPortalPaginationShimmer(),
                ],
              ),
            ),
    );
  }

  Widget _errorView({bool compact = false}) {
    final colors = AppColors.of(context);
    final isDark = colors.isDark;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? 8 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isForbidden && !compact) ...[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_user_outlined,
                  color: Color(0xFFF59E0B),
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
            ],
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _isForbidden ? colors.textPrimary : colors.textSecondary,
                fontSize: _isForbidden ? 15 : 13.5,
                fontWeight: _isForbidden ? FontWeight.bold : FontWeight.normal,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            if (_isForbidden)
              ElevatedButton.icon(
                key: const ValueKey('portal-open-business-management'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.roadikYellow
                      : AppColors.roadikRed,
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: () async {
                  await Navigator.pushNamed(
                    context,
                    AppRoutes.businessManagement,
                  );
                  if (mounted) _load();
                },
                icon: const Icon(Icons.storefront_rounded, size: 18),
                label: Text(
                  AppStringsCatalog08.businessManagement.tr(context),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              )
            else
              TextButton(
                key: const ValueKey('portal-retry'),
                onPressed: _load,
                child: Text(AppStringsCatalog04.retry.tr(context)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _unpublishedBusinessBanner() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final title = isAr
        ? 'ملف نشاطك التجاري غير منشور بعد'
        : 'Business profile not published yet';
    final actionLabel = isAr ? 'إدارة النشاط' : 'Manage';
    return Container(
      key: const ValueKey('portal-unpublished-business-banner'),
      margin: EdgeInsets.only(bottom: 10.h),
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
            key: const ValueKey('portal-banner-open-business-management'),
            borderRadius: BorderRadius.circular(7.r),
            onTap: () async {
              await Navigator.pushNamed(
                context,
                AppRoutes.businessManagement,
              );
              if (mounted) _load();
            },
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

  Widget _buildOwnerReelCard(PortalReel reel) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPublished = reel.status == 'published';
    final isSold = reel.status == 'sold';
    final isDraft = reel.status == 'draft';

    Color statusBg;
    Color statusFg;
    if (isPublished) {
      statusBg = const Color(0xFF0F2F24);
      statusFg = const Color(0xFF22C55E);
    } else if (isDraft) {
      statusBg = const Color(0xFF2B2008);
      statusFg = const Color(0xFFF59E0B);
    } else if (isSold) {
      statusBg = const Color(0xFF261E0A);
      statusFg = AppColors.roadikYellow;
    } else {
      statusBg = isDark ? const Color(0xFF1E222D) : Colors.grey.shade200;
      statusFg = isDark ? Colors.white60 : Colors.black54;
    }

    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final typeLabel = _publishKindLabel(reel.publishKind, isAr: isAr);

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark
              ? const Color(0xFF262C3A)
              : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section: Thumbnail + Metadata
            _buildOwnerReelCardHeader(
              reel,
              isDark: isDark,
              isPublished: isPublished,
              statusBg: statusBg,
              statusFg: statusFg,
              typeLabel: typeLabel,
            ),
            SizedBox(height: 12.h),

            // Performance & Analytics 3-Tile Row (المشاهدات | الإعجابات | العملاء)
            _buildOwnerReelCardMetrics(reel, isDark),
            SizedBox(height: 10.h),
            Divider(
              height: 1,
              color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
            ),
            SizedBox(height: 10.h),

            // Actions Row - Unified, sleek horizontal bar
            _buildOwnerReelCardActions(reel, isDark),
          ],
        ),
      ),
    );
  }

  // ─── Merged from owner_portal_report_metrics.part.dart ───

  Widget _buildKpisGrid({
    required num views,
    num? viewsLast30Days,
    required num leads,
    num? leadsLast30Days,
    required num responseRate,
    required num winRate,
    required num wonCount,
  }) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final viewsSub = viewsLast30Days != null
        ? (isAr
              ? '+$viewsLast30Days في آخر 30 يوم'
              : '+$viewsLast30Days in last 30d')
        : (isAr ? 'مشاهدة إعلانات وريلز' : 'Ad & reel views');
    final leadsSub = leadsLast30Days != null
        ? (isAr
              ? 'آخر 30 يوم: $leadsLast30Days'
              : 'Last 30d: $leadsLast30Days')
        : (isAr ? 'استفسارات وطلبات تواصل' : 'Customer inquiries');

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: AppStringsCatalog03.totalViews.tr(context),
                value: '$views',
                subtitle: viewsSub,
                icon: Icons.visibility_rounded,
                accentColor: AppColors.roadikYellow,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: AppStringsCatalog02.leads.tr(context),
                value: '$leads',
                subtitle: leadsSub,
                icon: Icons.chat_bubble_outline_rounded,
                accentColor: const Color(0xFF38BDF8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: AppStringsCatalog03.responseRate.tr(context),
                value: '$responseRate%',
                subtitle: isAr ? 'سرعة الرد على العملاء' : 'Lead response rate',
                icon: Icons.speed_rounded,
                accentColor: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: AppStringsCatalog03.completedDeals.tr(context),
                value: wonCount > 0 ? '$wonCount' : '$winRate%',
                subtitle: wonCount > 0
                    ? (isAr ? 'صفقات تمت بنجاح' : 'Deals won')
                    : (isAr ? 'نسبة إتمام الصفقات' : 'Deal win rate'),
                icon: Icons.verified_rounded,
                accentColor: const Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEngagementStrip({
    required num reviewsAvg,
    required num reviewsCount,
    required num totalLikes,
    required num totalSaves,
  }) {
    final c = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final avgText = reviewsCount > 0
        ? (reviewsAvg % 1 == 0
              ? reviewsAvg.toStringAsFixed(1)
              : reviewsAvg.toStringAsFixed(1))
        : '—';

    Widget item({
      required IconData icon,
      required Color color,
      required String value,
      required String label,
    }) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      label,
                      style: TextStyle(color: c.textMuted, fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        item(
          icon: Icons.star_rounded,
          color: const Color(0xFFF59E0B),
          value: avgText,
          label: isAr ? 'التقييم ($reviewsCount)' : 'Rating ($reviewsCount)',
        ),
        const SizedBox(width: 8),
        item(
          icon: Icons.favorite_rounded,
          color: const Color(0xFFEF4444),
          value: '$totalLikes',
          label: isAr ? 'الإعجابات' : 'Likes',
        ),
        const SizedBox(width: 8),
        item(
          icon: Icons.bookmark_rounded,
          color: const Color(0xFF38BDF8),
          value: '$totalSaves',
          label: isAr ? 'المحفوظات' : 'Saves',
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
  }) {
    final c = AppColors.of(context);
    final effectiveAccent =
        !c.isDark && accentColor == AppColors.roadikYellow
            ? c.primary
            : accentColor;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: effectiveAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: effectiveAccent),
              ),
              const Spacer(),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: effectiveAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtitle,
            style: TextStyle(color: c.textMuted, fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildUsageQuotaCard({
    required dynamic activeListings,
    required dynamic maxListings,
    dynamic maxPhotosPerListing,
    dynamic canUploadVideos,
  }) {
    final c = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    final active = (activeListings as num).toDouble();
    final isUnlimited = maxListings == null ||
        (maxListings is num && maxListings > 1000);
    final max = maxListings is num ? maxListings.toDouble() : 0.0;
    final percent = isUnlimited
        ? (active > 0 ? 0.25 : 0.0)
        : (max > 0 ? (active / max).clamp(0.0, 1.0) : 0.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                color: activeCol,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                AppStringsCatalog07.analyticsActiveListings.tr(context),
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${active.toInt()} / ${isUnlimited ? (isAr ? 'غير محدود' : 'Unlimited') : max.toInt()}',
                style: TextStyle(
                  color: activeCol,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 7,
              backgroundColor: c.border,
              valueColor: AlwaysStoppedAnimation<Color>(activeCol),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                isUnlimited
                    ? (isAr
                          ? 'باقة غير محدودة لنشر الإعلانات والريلز'
                          : 'Unlimited active listings on your plan')
                    : (isAr
                          ? 'استهلكت ${(percent * 100).toInt()}% من سعة إعلاناتك النشطة'
                          : 'Used ${(percent * 100).toInt()}% of your active listing quota'),
                style: TextStyle(color: c.textMuted, fontSize: 10.5),
              ),
              if (maxPhotosPerListing is num)
                _usageChip(
                  c,
                  icon: Icons.photo_library_outlined,
                  label: isAr
                      ? '${maxPhotosPerListing.toInt()} صور / إعلان'
                      : '${maxPhotosPerListing.toInt()} photos / listing',
                ),
              if (canUploadVideos is bool)
                _usageChip(
                  c,
                  icon: canUploadVideos
                      ? Icons.videocam_outlined
                      : Icons.videocam_off_outlined,
                  label: canUploadVideos
                      ? (isAr ? 'رفع الفيديو متاح' : 'Video enabled')
                      : (isAr ? 'صور فقط' : 'Photos only'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _usageChip(
    RoadikThemeColors c, {
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: c.isDark ? Colors.white.withValues(alpha: 0.06) : c.chipBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: c.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedHeader(dynamic periodDays) {
    final c = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    final days = periodDays is num ? periodDays.toInt() : 30;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.isDark ? const Color(0xFF1A1F2B) : c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.insights_rounded,
            color: activeCol,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            isAr ? 'تحليلات ومخططات الأداء' : 'Performance Analytics',
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: c.isDark ? Colors.white10 : c.chipBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 11,
                  color: c.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  isAr ? 'آخر $days يوم' : 'Last $days days',
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Merged from owner_portal_report_charts.part.dart ───

  Widget? _chartCard(String key, String title, dynamic value) {
    if (key == 'trend' && value is Map) {
      final map = Map<String, dynamic>.from(value);
      final labels = map['labels'];
      final rawViews = map['views'] ?? map['values'] ?? map['data'];
      final rawLeads = map['leads'];
      if (labels is List && rawViews is List && rawViews.isNotEmpty) {
        final viewsRows = _pairSeries(labels, rawViews);
        final leadsRows = rawLeads is List
            ? _pairSeries(labels, rawLeads)
            : const <(String, double)>[];
        if (viewsRows.isNotEmpty) {
          return OwnerPortalTrendChartCard(
            title: title,
            rows: viewsRows,
            leadsRows: leadsRows,
          );
        }
      }
    }

    final rows = _parseChartRows(value);
    if (rows.isEmpty) return null;

    if (key == 'trend') {
      return OwnerPortalTrendChartCard(title: title, rows: rows);
    } else if (key == 'funnel') {
      return OwnerPortalFunnelChartCard(title: title, rows: rows);
    } else if (key == 'channels') {
      return OwnerPortalChannelsChartCard(title: title, rows: rows);
    } else if (key == 'pipeline') {
      return OwnerPortalPipelineChartCard(title: title, rows: rows);
    }

    return OwnerPortalGenericBarChartCard(title: title, rows: rows);
  }

  List<(String, double)> _pairSeries(List<dynamic> labels, List<dynamic> vals) {
    final rows = <(String, double)>[];
    for (var i = 0; i < vals.length; i++) {
      final raw = vals[i];
      final number = raw is num
          ? raw.toDouble()
          : double.tryParse(raw?.toString() ?? '');
      if (number != null) {
        rows.add((i < labels.length ? labels[i].toString() : '${i + 1}', number));
      }
    }
    return rows;
  }

  List<(String, double)> _parseChartRows(dynamic value) {
    final rows = <(String, double)>[];
    void add(String label, dynamic raw) {
      final number = raw is num
          ? raw.toDouble()
          : double.tryParse(raw?.toString() ?? '');
      if (number != null) rows.add((label, number));
    }

    if (value is List) {
      for (var index = 0; index < value.length; index++) {
        final item = value[index];
        if (item is num || item is String) {
          add('${index + 1}', item);
        } else if (item is Map) {
          final row = Map<String, dynamic>.from(item);
          final label =
              (row['label'] ??
                      row['date'] ??
                      row['period'] ??
                      row['name'] ??
                      '${index + 1}')
                  .toString();
          add(
            label,
            row['value'] ??
                row['count'] ??
                row['views'] ??
                row['leads'] ??
                row['total'],
          );
        }
      }
    } else if (value is Map) {
      final map = Map<String, dynamic>.from(value);
      final labels = map['labels'];
      final values = map['values'] ?? map['data'];
      if (labels is List && values is List) {
        for (var index = 0; index < values.length; index++) {
          add(
            index < labels.length ? labels[index].toString() : '${index + 1}',
            values[index],
          );
        }
      } else {
        map.forEach((key, item) {
          if (item is num || item is String) add(key, item);
        });
      }
    }
    return rows;
  }

  // ─── Merged from live_owner_portal_data.part.dart ───

  bool _resolveHasBusinessProfile({
    String? resolvedPrefix,
    required Map<String, dynamic> dashboard,
  }) {
    if (resolvedPrefix == 'business-portal') return true;
    if (resolvedPrefix == 'seller-portal') return false;
    if (dashboard['business'] is Map || dashboard['inbox_type'] == 'business') {
      return true;
    }
    return AppPreferences().hasBusinessProfile;
  }

  String _publishKindLabel(String? publishKind, {required bool isAr}) {
    final normalized = publishKind?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty) return '';
    if (normalized == 'commercial' || normalized == 'vehicle') {
      return isAr ? 'مركبات' : 'Vehicles';
    }
    if (normalized == 'service') {
      return isAr ? 'خدمات' : 'Services';
    }
    if (normalized == 'general') {
      return isAr ? 'عام' : 'General';
    }
    return publishKind!.trim();
  }

  Future<void> _load({bool next = false}) async {
    if (_working) return;
    if (!AppPreferences().isLoggedIn && widget.portalApi == null) {
      if (mounted) _updatePortalState(() => _loading = false);
      return;
    }
    _updatePortalState(() {
      _loading = true;
      _error = null;
      _isForbidden = false;
    });
    try {
      switch (widget.section) {
        case OwnerPortalSection.reels:
          final page = await _api.getReels(
            page: next ? _page + 1 : 1,
            status: _reelsStatusFilter == 'all'
                ? null
                : _reelsStatusFilter,
            type: _reelsTypeFilter == 'all' ? null : _reelsTypeFilter,
          );
          if (!mounted) return;
          String? resolvedPrefix = _api.lastEffectivePrefix;
          if (resolvedPrefix == null) {
            try {
              resolvedPrefix = await _api.portalPrefix;
            } catch (_) {}
          }
          if (!next && _dashboard.isEmpty) {
            try {
              final dash = await _api.getDashboard();
              if (mounted && dash.isNotEmpty) {
                _dashboard = dash;
              }
            } catch (_) {}
          }
          final hasBusiness = _api.isUsingUnpublishedBusinessFallback
              ? false
              : _resolveHasBusinessProfile(
                  resolvedPrefix: resolvedPrefix,
                  dashboard: _dashboard,
                );
          _updatePortalState(() {
            _unpublishedBusinessNotice = _api.unpublishedBusinessNotice;
            _hasBusinessProfile = hasBusiness;
            if (!_hasBusinessProfile && _reelsTypeFilter == 'service') {
              _reelsTypeFilter = 'all';
            }
            _reels = next ? [..._reels, ...page.items] : page.items;
            _page = page.page;
            _hasMore = page.hasMore;
          });
        case OwnerPortalSection.leads:
          final page = await _api.getLeads(
            page: next ? _page + 1 : 1,
            status: _leadsFilter == 'all' ? null : _leadsFilter,
            source: _leadsSourceFilter == 'all'
                ? null
                : _leadsSourceFilter,
            channel: _leadsChannelFilter == 'all'
                ? null
                : _leadsChannelFilter,
          );
          if (!mounted) return;
          _updatePortalState(() {
            _unpublishedBusinessNotice = _api.unpublishedBusinessNotice;
            _leads = next ? [..._leads, ...page.items] : page.items;
            _page = page.page;
            _hasMore = page.hasMore;
          });
          final target = widget.initialLeadReference;
          if (!_deepLinkOpened && target != null && target.isNotEmpty) {
            _deepLinkOpened = true;
            final listed = _leads
                .where((lead) => lead.id == target || lead.reference == target)
                .firstOrNull;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _showLead(
                  listed ?? PortalLead(id: target, channel: '', status: ''),
                );
              }
            });
          }
        case OwnerPortalSection.reports:
          if (kDebugMode) {
            debugPrint(
              '[OWNER PORTAL LOAD] section=reports '
              'prefsHasBusiness=${AppPreferences().hasBusinessProfile} '
              'role=${AppPreferences().role}',
            );
          }
          final dashboard = await _api.getDashboard();
          PortalAnalytics? analytics;
          try {
            analytics = await _api.getAnalytics();
          } catch (analyticsErr) {
            if (kDebugMode && analyticsErr is DioException) {
              debugPrint(
                '[PORTAL ANALYTICS ERROR] status=${analyticsErr.response?.statusCode} '
                'url=${analyticsErr.requestOptions.uri} response=${analyticsErr.response?.data}',
              );
            }
          }
          if (!mounted) return;
          _updatePortalState(() {
            _unpublishedBusinessNotice = _api.unpublishedBusinessNotice;
            _dashboard = dashboard;
            _analytics = analytics;
          });
      }
      if (mounted) _updatePortalState(() => _loading = false);
    } catch (error) {
      if (kDebugMode && error is DioException) {
        debugPrint(
          '[OWNER PORTAL ERROR] section=${widget.section.name} '
          'status=${error.response?.statusCode} '
          'url=${error.requestOptions.uri} response=${error.response?.data}',
        );
      }
      final statusCode = error is DioException
          ? error.response?.statusCode
          : (error is ApiException ? error.statusCode : null);
      if (!mounted) return;
      _updatePortalState(() {
        _error = _errorText(error);
        _isForbidden = statusCode == 403;
        _loading = false;
      });
    }
  }

  String _errorText(Object error) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final apiError = error is DioException
        ? ApiResponseParser.exceptionFromDio(error)
        : error;
    if (apiError is ApiException) {
      final code = apiError.statusCode;
      final lower = apiError.message.trim().toLowerCase();
      if (code == 404 || lower == 'route not found' || lower == 'not found') {
        return isAr
            ? 'هذه الصفحة غير متاحة حالياً لهذا الحساب. تأكد من تفعيل النشاط التجاري.'
            : 'This portal section is currently unavailable for your account.';
      }
      if ((code != null && code >= 500) || lower == 'server error') {
        return isAr
            ? 'حدث خطأ مؤقت في الخادم أثناء تحميل لوحة التحكم. حاول مرة أخرى.'
            : 'Temporary server error while loading the portal. Please try again.';
      }
      return [
        apiError.message,
        if (apiError.upgradeHint)
          AppStringsCatalog07.viewPlans.tr(context),
      ].join('\n');
    }
    return apiError.toString().replaceFirst('Bad state: ', '');
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_working) return;
    _updatePortalState(() => _working = true);
    try {
      await action();
      if (mounted) {
        _updatePortalState(() => _working = false);
        await _load();
      }
    } catch (error) {
      if (mounted) {
        _updatePortalState(() => _working = false);
        AppToast.showError(context, _errorText(error));
      }
    }
  }

  String _title(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return switch (widget.section) {
      OwnerPortalSection.reels =>
        isAr ? 'ريلاتي' : AppStringsCatalog02.myReels.tr(context),
      OwnerPortalSection.leads => isAr ? 'استفسارات العملاء' : 'Customer Leads',
      OwnerPortalSection.reports => AppStringsCatalog02.merchantReports.tr(
        context,
      ),
    };
  }

  // ─── Merged from live_owner_portal_reels.part.dart ───

  Widget _reelsList() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildReelsHeader(isDark),
        if (_reels.isEmpty)
          _buildReelsEmptyState(isDark)
        else
          for (final reel in _reels) _buildOwnerReelCard(reel),
      ],
    );
  }

  Widget _buildReelsHeader(bool isDark) {
    final subscription = _dashboard['subscription'] is Map
        ? Map<String, dynamic>.from(_dashboard['subscription'] as Map)
        : const <String, dynamic>{};
    final planName =
        _dashboard['plan_name']?.toString() ??
        _dashboard['package']?.toString() ??
        subscription['plan_name']?.toString() ??
        _dashboard['tier_label']?.toString() ??
        'باقة الأعمال المضمّنة';
    final tier =
        _dashboard['tier']?.toString() ??
        subscription['tier']?.toString() ??
        'free';
    final isFreeTier =
        tier.toLowerCase().contains('free') ||
        planName.contains('مجاني') ||
        planName.contains('المضمّنة');

    final boostCount =
        _dashboard['boost_credits'] ??
        _dashboard['boost_slots'] ??
        _dashboard['available_boosts'] ??
        _dashboard['boosts_left'] ??
        3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Visibility & Promotions Card (الظهور والتعزيزات) — Business accounts only
        if (_hasBusinessProfile) ...[
          Container(
            key: const ValueKey('portal-promotions-card'),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF141720) : Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF262C3A)
                    : Colors.grey.withValues(alpha: 0.22),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الظهور والتعزيزات',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'روّج لإعلاناتك أو حسابك عبر خطط وظهور إضافي.',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black54,
                    fontSize: 10.sp,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8.h),

                // Plan Badge Pill + Action Buttons
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 7.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1A1E29)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF283144)
                              : Colors.grey.shade300,
                          width: 0.8,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 5.w,
                                vertical: 1.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F2F24),
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(
                                  color: const Color(0xFF1F5C46),
                                ),
                              ),
                              child: Text(
                                isFreeTier ? 'مجاني' : 'نشط',
                                style: TextStyle(
                                  color: const Color(0xFF22C55E),
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              '${isFreeTier ? 'مجاني · ' : ''}$planName',
                              style: TextStyle(
                                color: isDark ? Colors.white70 : Colors.black87,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 28.h,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFE11D48),
                              side: const BorderSide(
                                color: Color(0xFFE11D48),
                                width: 1,
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 8.w),
                              visualDensity: VisualDensity.compact,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                            ),
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.planAndLimits,
                            ),
                            child: Text(
                              'الخطة والحدود',
                              style: TextStyle(
                                fontSize: 10.5.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (AppBootstrapService
                            .instance
                            .isInAppBillingCheckoutEnabled) ...[
                          SizedBox(width: 6.w),
                          SizedBox(
                            height: 28.h,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFE11D48),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(horizontal: 10.w),
                                visualDensity: VisualDensity.compact,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                              ),
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.plansAndPricing,
                              ),
                              child: Text(
                                'ترقية',
                                style: TextStyle(
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 7.h),
                Divider(
                  height: 1,
                  color: isDark
                      ? const Color(0xFF262C3A)
                      : Colors.grey.shade200,
                ),
                SizedBox(height: 6.h),

                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 12.sp,
                      color: AppColors.roadikYellow,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      'عزّز $boostCount إعلان لظهور إضافي.',
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black87,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
        ],

        // Status Filter Pills (الكل 2، نشط 2، المسودات، مباع، مخفي)
        _buildStatusFilterRow(isDark),
        SizedBox(height: 8.h),

        // Type Filter Pills (الكل، مركبات، خدمات [للنشاط التجاري فقط]، عام)
        _buildTypeFilterRow(isDark),
        SizedBox(height: 12.h),
      ],
    );
  }

  // ─── Merged from live_owner_portal_reel_filters.part.dart ───

  Widget _buildStatusFilterRow(bool isDark) {
    final totalCount = _reels.length;
    final activeCount = _reels
        .where((r) => r.status == 'published')
        .length;
    final draftCount = _reels.where((r) => r.status == 'draft').length;
    final soldCount = _reels.where((r) => r.status == 'sold').length;
    final hiddenCount = _reels.where((r) => r.status == 'hidden').length;

    final filters = [
      {
        'id': 'all',
        'label': 'الكل',
        'count': totalCount > 0 ? totalCount : null,
      },
      {
        'id': 'published',
        'label': 'نشط',
        'count': activeCount > 0 ? activeCount : null,
      },
      {
        'id': 'draft',
        'label': 'المسودات',
        'count': draftCount > 0 ? draftCount : null,
      },
      {
        'id': 'sold',
        'label': 'مباع',
        'count': soldCount > 0 ? soldCount : null,
      },
      {
        'id': 'hidden',
        'label': 'مخفي',
        'count': hiddenCount > 0 ? hiddenCount : null,
      },
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in filters) ...[
            Padding(
              padding: EdgeInsets.only(left: 6.w),
              child: InkWell(
                borderRadius: BorderRadius.circular(8.r),
                onTap: () {
                  if (_reelsStatusFilter != item['id']) {
                    _updatePortalState(() {
                      _reelsStatusFilter = item['id'] as String;
                      _page = 0;
                    });
                    _load();
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: _reelsStatusFilter == item['id']
                        ? (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                        : (isDark ? const Color(0xFF141720) : Colors.white),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: _reelsStatusFilter == item['id']
                          ? (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                          : (isDark
                                ? const Color(0xFF262C3A)
                                : Colors.grey.shade300),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: _reelsStatusFilter == item['id']
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: _reelsStatusFilter == item['id']
                              ? (isDark ? Colors.black : Colors.white)
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                      if (item['count'] != null) ...[
                        SizedBox(width: 5.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 5.w,
                            vertical: 1.h,
                          ),
                          decoration: BoxDecoration(
                            color: _reelsStatusFilter == item['id']
                                ? (isDark
                                      ? Colors.black.withValues(alpha: 0.14)
                                      : Colors.white.withValues(alpha: 0.22))
                                : (isDark
                                      ? const Color(0xFF222838)
                                      : Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            '${item['count']}',
                            style: TextStyle(
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.bold,
                              color: _reelsStatusFilter == item['id']
                                  ? (isDark ? Colors.black : Colors.white)
                                  : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypeFilterRow(bool isDark) {
    final types = [
      {'id': 'all', 'label': 'أي نوع', 'icon': Icons.tune_rounded},
      {
        'id': 'commercial',
        'label': 'المركبات',
        'icon': Icons.directions_car_rounded,
      },
      if (_hasBusinessProfile)
        {'id': 'service', 'label': 'الخدمات', 'icon': Icons.build_rounded},
      {'id': 'general', 'label': 'عام', 'icon': Icons.campaign_rounded},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in types) ...[
            Padding(
              padding: EdgeInsets.only(left: 6.w),
              child: InkWell(
                borderRadius: BorderRadius.circular(8.r),
                onTap: () {
                  if (_reelsTypeFilter != item['id']) {
                    _updatePortalState(() {
                      _reelsTypeFilter = item['id'] as String;
                      _page = 0;
                    });
                    _load();
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: _reelsTypeFilter == item['id']
                        ? (isDark
                              ? const Color(0xFF222838)
                              : const Color(0xFFEFF2F8))
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: _reelsTypeFilter == item['id']
                          ? (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                          : (isDark
                                ? const Color(0xFF262C3A)
                                : Colors.grey.shade300),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 13.sp,
                        color: _reelsTypeFilter == item['id']
                            ? (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                            : (isDark ? Colors.white54 : Colors.black45),
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: _reelsTypeFilter == item['id']
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: _reelsTypeFilter == item['id']
                              ? (isDark ? Colors.white : Colors.black87)
                              : (isDark ? Colors.white54 : Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Merged from live_owner_portal_reel_states.part.dart ───

  Widget _buildReelsEmptyState(bool isDark) {
    final hasFilters =
        _reelsStatusFilter != 'all' || _reelsTypeFilter != 'all';

    return Container(
      margin: EdgeInsets.symmetric(vertical: 16.h),
      padding: EdgeInsets.all(28.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.movie_creation_outlined,
            size: 48.sp,
            color: isDark ? Colors.white24 : Colors.black26,
          ),
          SizedBox(height: 12.h),
          Text(
            hasFilters
                ? 'لا توجد إعلانات مطابقة'
                : 'لا توجد ريلات منشورة حتى الآن',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            hasFilters
                ? 'جرّب اختيار حالة أو نوعًا آخر، أو امسح الفلاتر لعرض جميع النتائج.'
                : 'انشر ريلك الأول للوصول إلى آلاف المشترين وزيادة المبيعات.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? Colors.white54 : Colors.black54,
              fontSize: 11.5.sp,
            ),
          ),
          SizedBox(height: 16.h),
          if (hasFilters)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                side: BorderSide(
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('عرض جميع الإعلانات'),
              onPressed: () {
                _updatePortalState(() {
                  _reelsStatusFilter = 'all';
                  _reelsTypeFilter = 'all';
                  _page = 0;
                });
                _load();
              },
            )
          else
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('نشر أول ريل'),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.reelPublish),
            ),
        ],
      ),
    );
  }

  Widget _buildReelMetricTile({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required bool isDark,
    String? badge,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14.sp, color: iconColor),
              SizedBox(width: 4.w),
              Text(
                value,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (badge != null) ...[
                SizedBox(width: 3.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(badge, style: TextStyle(color: iconColor)),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white38 : Colors.black45,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(PortalReel reel) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStringsCatalog08.deleteReelConfirm.tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppStringsCatalog08.cancelAction.tr(context)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppStringsCatalog08.deleteAction.tr(context)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _perform(() => _api.deleteReel(reel));
    }
  }

  // ─── Merged from live_owner_portal_leads.part.dart ───

  Widget _leadsList() {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayedLeads = _filteredLeads;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isAr
              ? 'الأشخاص الذين تواصلوا بشأن ريلاتك أو ملفك الشخصي.'
              : 'People who reached out about your reels or profile.',
          style: TextStyle(
            color: isDark ? Colors.white54 : Colors.black54,
            fontSize: 12.sp,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          margin: EdgeInsets.only(bottom: 10.h),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161922) : const Color(0xFFF4F5F7),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isDark ? const Color(0xFF262C3A) : const Color(0xFFE5E7EB),
              width: 1,
            ),
          ),
          child: TextField(
            controller: _leadsSearchController,
            onChanged: (val) =>
                _updatePortalState(() => _leadsSearchQuery = val),
            style: TextStyle(
              fontSize: 13.sp,
              color: isDark ? Colors.white : Colors.black87,
            ),
            decoration: InputDecoration(
              hintText: isAr
                  ? 'بحث في استفسارات العملاء...'
                  : 'Search leads...',
              hintStyle: TextStyle(
                fontSize: 13.sp,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 20.sp,
                color: isDark ? Colors.white54 : Colors.black45,
              ),
              suffixIcon: _leadsSearchQuery.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _leadsSearchController.clear();
                        _updatePortalState(
                          () => _leadsSearchQuery = '',
                        );
                      },
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18.sp,
                        color: isDark ? Colors.white54 : Colors.black45,
                      ),
                    ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                vertical: 9.h,
                horizontal: 12.w,
              ),
            ),
          ),
        ),
        OwnerPortalLeadFilterTabs(
          isArabic: Localizations.localeOf(context).languageCode == 'ar',
          resultCount: _leads.length,
          status: _leadsFilter,
          source: _leadsSourceFilter,
          channel: _leadsChannelFilter,
          showAdvanced: _showAdvancedLeadsFilters,
          onStatusChanged: (value) {
            _updatePortalState(() {
              _leadsFilter = value;
              _page = 0;
            });
            _load();
          },
          onSourceChanged: (value) {
            _updatePortalState(() {
              _leadsSourceFilter = value;
              _page = 0;
            });
            _load();
          },
          onChannelChanged: (value) {
            _updatePortalState(() {
              _leadsChannelFilter = value;
              _page = 0;
            });
            _load();
          },
          onAdvancedChanged: (value) {
            _updatePortalState(
              () => _showAdvancedLeadsFilters = value,
            );
          },
          onResetAdvanced: () {
            _updatePortalState(() {
              _leadsSourceFilter = 'all';
              _leadsChannelFilter = 'all';
              _page = 0;
            });
            _load();
          },
        ),
        const SizedBox(height: 12),
        if (displayedLeads.isEmpty)
          const OwnerPortalEmptyLeads()
        else
          for (final lead in displayedLeads)
            OwnerPortalLeadCard(lead: lead, onTap: () => _showLead(lead)),
      ],
    );
  }

  // ─── Merged from live_owner_portal_lead_detail.part.dart ───

  Widget _buildLeadDetailContent(PortalLead lead, BuildContext sheet) {
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    final activeFg = c.isDark ? Colors.black : Colors.white;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Customer Header Card
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: activeCol.withValues(alpha: 0.15),
                  child: Text(
                    (lead.customerName?.isNotEmpty == true
                            ? lead.customerName![0]
                            : 'ع')
                        .toUpperCase(),
                    style: TextStyle(
                      color: activeCol,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead.customerName?.isNotEmpty == true
                            ? lead.customerName!
                            : (Localizations.localeOf(
                                        context,
                                      ).languageCode ==
                                      'ar'
                                  ? 'عميل روديك'
                                  : 'Roadik Customer'),
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (lead.contextLabel != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          lead.contextLabel!,
                          style: TextStyle(
                            color: activeCol,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _leadStatusColor(lead.status)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _leadStatusColor(lead.status)
                          .withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    _leadStatusText(lead.status),
                    style: TextStyle(
                      color: _leadStatusColor(lead.status),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (lead.isVerified) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF10B981),
                          size: 12,
                        ),
                        SizedBox(width: 3),
                        Text(
                          'تمت المصادقة',
                          style: TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            // Message Quote Container
            if (lead.message != null && lead.message!.trim().isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.isDark ? const Color(0xFF1B202B) : c.inputBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رسالة العميل:',
                      style: TextStyle(color: c.textMuted, fontSize: 10.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lead.message!,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Action to reply in chat or call
            if (lead.channel == 'chat' &&
                (lead.reference != null || lead.canReplyChat))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: activeCol,
                      foregroundColor: activeFg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(sheet);
                      if (lead.reference != null) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ChatScreen(reference: lead.reference!),
                          ),
                        );
                      } else {
                        await _replyToLead(lead);
                      }
                      if (mounted) await _load();
                    },
                    icon: const Icon(Icons.forum_rounded, size: 18),
                    label: Text(
                      (lead.canReplyChat
                              ? AppStringsCatalog02.replyToCustomer
                              : AppStringsCatalog07.chatTitle)
                          .tr(context),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),

            if (lead.channel == 'phone' && lead.phoneUrl != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: activeCol,
                      side: BorderSide(color: activeCol),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {},
                    icon: const Icon(Icons.phone_in_talk_rounded, size: 18),
                    label: Text('اتصال: ${lead.phoneUrl!}'),
                  ),
                ),
              ),

            // Deal Pipeline Management Section
            if (lead.terminalActions.isNotEmpty) ...[
              Divider(color: c.divider, height: 20),
              Text(
                'إدارة حالة الصفقة:',
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in lead.terminalActions)
                    if (lead.canSetStatus(status))
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: status == 'won'
                              ? const Color(0xFF10B981)
                              : (status == 'lost'
                                    ? AppColors.roadikRed
                                    : const Color(0xFF334155)),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(sheet);
                          _perform(
                            () => _api.updateLeadStatus(lead, status),
                          );
                        },
                        icon: Icon(
                          status == 'won'
                              ? Icons.check_circle_outline_rounded
                              : status == 'lost'
                              ? Icons.cancel_outlined
                              : Icons.report_gmailerrorred_rounded,
                          size: 16,
                        ),
                        label: Text(
                          status == 'won'
                              ? 'تمت الصفقة بنجاح'
                              : (status == 'lost'
                                    ? 'لم تتم الصفقة'
                                    : _terminalLabel(status)),
                        ),
                      ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'عند تحديد الصفقة كمكتملة، سيتم توجيه دعوة للعميل لتقييمك عبر البريد أو واتساب.',
                style: TextStyle(color: c.textMuted, fontSize: 10.5),
              ),
            ] else if (const {'won', 'lost', 'spam'}.contains(lead.status)) ...[
              Divider(color: c.divider, height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _leadStatusColor(lead.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _leadStatusColor(lead.status).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: _leadStatusColor(lead.status),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'تم إغلاق هذا الاستفسار بحالة «${_leadStatusText(lead.status)}» ولا يمكن تعديل حالته.',
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ─── Merged from live_owner_portal_lead_reply.part.dart ───

  Future<void> _replyToLead(PortalLead lead) async {
    final controller = TextEditingController();
    final message = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(AppStringsCatalog02.replyToCustomer.tr(context)),
        content: TextField(
          controller: controller,
          maxLength: 2000,
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(AppStringsCatalog02.cancel.tr(context)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, controller.text.trim()),
            child: Text(AppStringsCatalog02.sendLeadReply.tr(context)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (message?.isNotEmpty == true) {
      await _perform(() => _api.replyToLead(lead, message!));
    }
  }

  // ─── Merged from live_owner_portal_lead_open.part.dart ───

  Future<void> _showLead(PortalLead listed) async {
    try {
      final lead = await _api.getLead(listed.id);
      if (!mounted) return;
      try {
        await _api.markLeadRead(lead.id);
      } catch (_) {
        // A failed receipt must not hide an otherwise readable lead.
      }
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.of(context).surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        showDragHandle: true,
        builder: (sheet) => _buildLeadDetailContent(lead, sheet),
      );
    } catch (error) {
      if (mounted) {
        AppToast.showError(context, _errorText(error));
      }
    }
  }

  // ─── Merged from live_owner_portal_lead_status.part.dart ───

  Color _leadStatusColor(String status) => switch (status) {
    'won' => const Color(0xFF10B981),
    'new' => AppColors.roadikYellow,
    'contacted' => Colors.lightBlueAccent,
    'negotiating' => Colors.orangeAccent,
    'lost' => AppColors.roadikRed,
    'spam' => const Color(0xFF94A3B8),
    _ => Colors.grey,
  };

  String _leadStatusText(String status) => switch (status) {
    'won' => 'تمت الصفقة',
    'new' => 'قيد الانتظار',
    'contacted' => 'تم الرد',
    'negotiating' => 'قيد النقاش',
    'lost' => 'لم تتم الصفقة',
    'spam' => 'بريد مزعج',
    _ => status,
  };

  String _terminalLabel(String status) => switch (status) {
    'won' => AppStringsCatalog07.leadActionWon.tr(context),
    'lost' => AppStringsCatalog07.leadActionLost.tr(context),
    'spam' => AppStringsCatalog07.leadActionSpam.tr(context),
    _ => status,
  };

  // ─── Merged from live_owner_portal_reel_card_header.part.dart ───

  Widget _buildOwnerReelCardHeader(
    PortalReel reel, {
    required bool isDark,
    required bool isPublished,
    required Color statusBg,
    required Color statusFg,
    required String typeLabel,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 9:16 Vertical Video Thumbnail Box
        GestureDetector(
          onTap: () {
            // Quick launch in feed
            Navigator.pushNamed(
              context,
              AppRoutes.main,
              arguments: {'initialIndex': 0, 'initialReelSlug': reel.id},
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              width: 84.w,
              height: 118.h,
              color: isDark ? const Color(0xFF0C0E14) : const Color(0xFFE2E8F0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (MediaUrlResolver.isRemoteUrl(
                    MediaUrlResolver.resolve(reel.posterUrl),
                  ))
                    Image.network(
                      MediaUrlResolver.resolve(reel.posterUrl)!,
                      width: 84.w,
                      height: 118.h,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Center(
                        child: Icon(
                          Icons.play_circle_fill_rounded,
                          color: AppColors.roadikYellow,
                          size: 32.sp,
                        ),
                      ),
                    )
                  else
                    Center(
                      child: Icon(
                        Icons.play_circle_fill_rounded,
                        color: AppColors.roadikYellow,
                        size: 32.sp,
                      ),
                    ),
                  // Center Play Disc
                  Container(
                    width: 32.r,
                    height: 32.r,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.roadikYellow,
                        size: 20.sp,
                      ),
                    ),
                  ),
                  // Bottom view in feed badge
                  Positioned(
                    bottom: 4.h,
                    left: 4.w,
                    right: 4.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.remove_red_eye_outlined,
                              size: 10.sp,
                              color: AppColors.roadikYellow,
                            ),
                            SizedBox(width: 3.w),
                            Text(
                              'عرض بالخلاصة',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8.5.sp,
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
          ),
        ),
        SizedBox(width: 14.w),

        // Title, Badges & Date
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badges Row
              Wrap(
                spacing: 6.w,
                runSpacing: 4.h,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 7.w,
                      vertical: 2.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(
                        color: statusFg.withValues(alpha: 0.4),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      _reelStatus(reel.status),
                      style: TextStyle(
                        color: statusFg,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (typeLabel.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 7.w,
                        vertical: 2.5.h,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1F2432)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF2E364A)
                              : Colors.grey.shade300,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black87,
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6.h),

              // Title / Caption - Scaled for better mobile elegance
              Text(
                reel.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 6.h),

              // Date stamp
              Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 12.sp,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    reel.createdAt != null && reel.createdAt!.isNotEmpty
                        ? reel.createdAt!.split('T').first
                        : (isPublished ? 'معروض للبيع' : 'إعلان'),
                    style: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38,
                      fontSize: 10.5.sp,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _reelStatus(String status) => switch (status) {
    'published' => AppStringsCatalog02.reelStatusPublished.tr(context),
    'draft' => AppStringsCatalog02.reelStatusDraft.tr(context),
    'sold' => AppStringsCatalog02.reelStatusSold.tr(context),
    'hidden' => AppStringsCatalog02.reelStatusHidden.tr(context),
    _ => status,
  };

  // ─── Merged from live_owner_portal_reel_card_metrics.part.dart ───

  Widget _buildOwnerReelCardMetrics(PortalReel reel, bool isDark) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final viewsLocked = reel.isViewsLocked;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 6.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0C0E14) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isDark ? const Color(0xFF1E2330) : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          // 1: الإعجابات (دائمًا)
          Expanded(
            child: _buildReelMetricTile(
              icon: Icons.favorite_border_rounded,
              iconColor: Colors.redAccent,
              value: '${reel.likes ?? 0}',
              label: isAr ? 'الإعجابات' : 'Likes',
              isDark: isDark,
            ),
          ),
          Container(
            height: 24.h,
            width: 1,
            color: isDark ? const Color(0xFF1E2330) : Colors.grey.shade300,
          ),
          // 2: المشاهدات (رقم فقط عند وجود الصلاحية، وإلا قفل وليس صفرًا)
          Expanded(
            child: KeyedSubtree(
              key: ValueKey(
                viewsLocked
                    ? 'portal-reel-views-locked-${reel.id}'
                    : 'portal-reel-views-${reel.id}',
              ),
              child: _buildReelMetricTile(
                icon: viewsLocked
                    ? Icons.lock_outline_rounded
                    : Icons.visibility_outlined,
                iconColor: viewsLocked
                    ? (isDark ? Colors.white54 : Colors.black45)
                    : AppColors.roadikYellow,
                value: viewsLocked
                    ? (isAr ? 'مقفل' : 'Locked')
                    : '${reel.views}',
                label: isAr ? 'المشاهدات' : 'Views',
                isDark: isDark,
              ),
            ),
          ),
          Container(
            height: 24.h,
            width: 1,
            color: isDark ? const Color(0xFF1E2330) : Colors.grey.shade300,
          ),
          // 3: الرسائل (دائمًا لكل مالك: فرد أو نشاط تجاري)
          Expanded(
            child: InkWell(
              key: ValueKey('portal-reel-leads-${reel.id}'),
              borderRadius: BorderRadius.circular(6.r),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.leads,
                  arguments: {'reel_id': reel.id},
                );
              },
              child: _buildReelMetricTile(
                icon: Icons.forum_outlined,
                iconColor: const Color(0xFF38BDF8),
                value: '${reel.inquiries ?? 0}',
                label: isAr ? 'الرسائل' : 'Messages',
                isDark: isDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Merged from live_owner_portal_reel_card_actions.part.dart ───

  Widget _buildOwnerReelCardActions(PortalReel reel, bool isDark) {
    final canBoost =
        _hasBusinessProfile &&
        reel.status == 'published' &&
        reel.publishKind != 'general' &&
        reel.publishKind != 'عام';
    final hasOtherPrimary = reel.canPublish || canBoost || reel.canMarkSold;

    Widget editBtn = SizedBox(
      height: 34.h,
      child: OutlinedButton.icon(
        key: ValueKey('portal-edit-${reel.id}'),
        onPressed: _working
            ? null
            : () async {
                final updated = await Navigator.pushNamed(
                  context,
                  AppRoutes.reelPublish,
                  arguments: {'reel_id': reel.id},
                );
                if (updated != null && mounted) await _load();
              },
        icon: Icon(
          Icons.edit_outlined,
          size: 14,
          color: isDark ? Colors.white70 : Colors.black87,
        ),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppStringsCatalog02.editReel.tr(context),
            style: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: isDark ? const Color(0xFF2E364A) : Colors.grey.shade300,
          ),
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
      ),
    );

    return Row(
      children: [
        // 1. Primary Action Buttons
        if (reel.canPublish) ...[
          Expanded(
            child: SizedBox(
              height: 34.h,
              child: FilledButton.icon(
                key: ValueKey('portal-publish-${reel.id}'),
                onPressed: _working
                    ? null
                    : () => _perform(() => _api.publishReel(reel)),
                icon: const Icon(Icons.send_rounded, size: 14),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppStringsCatalog02.publishNow.tr(context),
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
        ] else if (canBoost &&
            AppBootstrapService.instance.isInAppBillingCheckoutEnabled) ...[
          Expanded(
            child: SizedBox(
              height: 34.h,
              child: FilledButton.icon(
                key: ValueKey('portal-boost-${reel.id}'),
                onPressed: _working
                    ? null
                    : () => Navigator.of(context).pushNamed(
                        AppRoutes.plansAndPricing,
                        arguments: {'reel_id': reel.id},
                      ),
                icon: const Icon(Icons.rocket_launch_rounded, size: 14),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'تعزيز الظهور',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE11D48),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
        ],
        if (reel.canMarkSold) ...[
          Expanded(
            child: SizedBox(
              height: 34.h,
              child: OutlinedButton.icon(
                key: ValueKey('portal-sold-${reel.id}'),
                onPressed: _working
                    ? null
                    : () => _perform(() => _api.markReelSold(reel)),
                icon: const Icon(Icons.check_circle_outline, size: 14),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppStringsCatalog02.markAsSold.tr(context),
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark
                      ? AppColors.roadikYellow
                      : const Color(0xFFB45309),
                  side: BorderSide(
                    color: isDark
                        ? AppColors.roadikYellow
                        : const Color(0xFFD97706),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
        ],

        // 2. Edit Action
        if (reel.canEdit) ...[
          if (!hasOtherPrimary) Expanded(child: editBtn) else editBtn,
          SizedBox(width: 6.w),
        ],

        // 3. Delete Action
        if (reel.canDelete)
          Container(
            height: 34.h,
            width: 34.h,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF221518) : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF4C1D24)
                    : const Color(0xFFFECACA),
                width: 0.8,
              ),
            ),
            child: IconButton(
              key: ValueKey('portal-delete-${reel.id}'),
              padding: EdgeInsets.zero,
              onPressed: _working ? null : () => _confirmDelete(reel),
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFEF4444),
                size: 16,
              ),
              tooltip: AppStringsCatalog08.deleteAction.tr(context),
            ),
          ),
      ],
    );
  }

  // ─── Merged from owner_portal_reports.part.dart ───

  Widget _report() {
    final source = _dashboard['summary'] is Map
        ? Map<String, dynamic>.from(_dashboard['summary'] as Map)
        : _dashboard['metrics'] is Map
        ? Map<String, dynamic>.from(_dashboard['metrics'] as Map)
        : _dashboard;
    final summary = _analytics?.summary ?? const <String, dynamic>{};
    final advanced = _analytics?.advanced;
    final hasAdvanced =
        advanced != null &&
        _analytics?.gates['has_live_presence'] != false;
    final usage = _analytics?.usage ?? const <String, dynamic>{};
    final activeListings = usage['active_listings'];
    final maxListings = usage['max_listings'];
    final hasUsage = activeListings is num;

    Map<String, dynamic>? nestedMap(String key) {
      final fromSummary = summary[key];
      if (fromSummary is Map) return Map<String, dynamic>.from(fromSummary);
      final fromSource = source[key];
      if (fromSource is Map) return Map<String, dynamic>.from(fromSource);
      return null;
    }

    num? parseNum(dynamic val) {
      if (val is num) return val;
      if (val is String) return num.tryParse(val);
      return null;
    }

    final leadsMap = nestedMap('leads');
    final reelsMap = nestedMap('reels');
    final pipelineMap = leadsMap?['pipeline'] is Map
        ? Map<String, dynamic>.from(leadsMap!['pipeline'] as Map)
        : null;

    // Extract core KPIs (supporting both flat analytics & nested portal dashboard shapes)
    num getNum(List<String> keys, {num fallback = 0}) {
      for (final k in keys) {
        final val = summary[k] ?? source[k] ?? advanced?[k];
        final parsed = parseNum(val);
        if (parsed != null) return parsed;
      }
      return fallback;
    }

    final viewsCount = getNum([
      'total_listing_views',
      'total_views',
      'views_last_30_days',
      'views',
    ]);
    final viewsLast30Days = parseNum(advanced?['views_last_30_days']);
    final leadsCount =
        parseNum(leadsMap?['total']) ??
        getNum([
          'total_leads',
          'leads',
          'total_messages',
          'messages',
        ]);
    final leadsLast30Days = parseNum(advanced?['leads_last_30_days']);
    final reviewsAvg = parseNum(advanced?['reviews_avg']) ?? 0;
    final reviewsCount = parseNum(advanced?['reviews_count']) ?? 0;
    final totalLikes = parseNum(advanced?['total_likes']) ?? 0;
    final totalSaves = parseNum(advanced?['total_saves']) ?? 0;
    final openLeadsCount = parseNum(leadsMap?['open']) ?? leadsCount;
    final unreadLeadsCount = parseNum(leadsMap?['unread']) ?? 0;
    final publishedReelsCount =
        parseNum(reelsMap?['published']) ??
        getNum(['published_listings', 'published_reels', 'reels_count']);
    final draftReelsCount = parseNum(reelsMap?['draft']) ?? 0;
    final responseRate = getNum(['lead_response_rate'], fallback: 100);
    final wonDealsCount =
        parseNum(pipelineMap?['won']) ??
        getNum(['won_leads_count', 'won']);
    final winRate = getNum(
      ['lead_win_rate'],
      fallback: leadsCount > 0
          ? ((wonDealsCount * 100) / leadsCount).round()
          : 0,
    );

    final metrics = <MapEntry<String, dynamic>>[];
    void addMetric(List<String> keys, String label) {
      dynamic value;
      for (final key in keys) {
        value = summary[key] ?? source[key];
        if (value != null) break;
      }
      if (parseNum(value) != null) {
        metrics.add(MapEntry(label, value));
      }
    }

    addMetric([
      'total_views',
      'views',
    ], AppStringsCatalog03.totalViews.tr(context));
    addMetric([
      'total_leads',
      'leads',
    ], AppStringsCatalog02.leads.tr(context));
    addMetric([
      'total_messages',
      'messages',
    ], AppStringsCatalog03.totalMessages.tr(context));
    addMetric([
      'won_leads_count',
      'won',
    ], AppStringsCatalog03.completedDeals.tr(context));
    addMetric([
      'published_reels',
      'reels_count',
    ], AppStringsCatalog02.publishedReels.tr(context));

    final advancedMetrics = <MapEntry<String, dynamic>>[];
    if (hasAdvanced) {
      for (final (key, label) in [
        ('views_last_30_days', AppStringsCatalog03.totalViews.tr(context)),
        (
          'total_listing_views',
          AppStringsCatalog03.totalViews.tr(context),
        ),
        (
          'published_listings',
          AppStringsCatalog02.publishedReels.tr(context),
        ),
        (
          'lead_response_rate',
          AppStringsCatalog03.responseRate.tr(context),
        ),
        (
          'lead_win_rate',
          AppStringsCatalog07.analyticsWinRate.tr(context),
        ),
        (
          'reviews_count',
          AppStringsCatalog08.analyticsReviewCount.tr(context),
        ),
      ]) {
        final value = advanced[key];
        if (parseNum(value) != null) {
          advancedMetrics.add(MapEntry(label, value));
        }
      }
    }

    final advancedWidgets = <Widget>[];
    if (hasAdvanced) {
      final charts = advanced['charts'];
      for (final (key, label) in [
        ('trend', AppStringsCatalog08.analyticsTrend.tr(context)),
        ('funnel', AppStringsCatalog08.analyticsFunnel.tr(context)),
        ('channels', AppStringsCatalog08.analyticsChannels.tr(context)),
        ('pipeline', AppStringsCatalog08.analyticsPipeline.tr(context)),
      ]) {
        final card = _chartCard(
          key,
          label,
          charts is Map ? charts[key] : null,
        );
        if (card != null) advancedWidgets.add(card);
      }
      final rawTop = advanced['top_listings'] ?? advanced['top_listing'];
      final topListings = rawTop is List
          ? rawTop
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList()
          : rawTop is Map
          ? <Map<String, dynamic>>[Map<String, dynamic>.from(rawTop)]
          : const <Map<String, dynamic>>[];
      if (topListings.isNotEmpty) {
        advancedWidgets.add(
          OwnerPortalTopListingsCard(topListings: topListings),
        );
      }
    }

    final hasDetailedMetrics =
        metrics.isNotEmpty ||
        advancedMetrics.isNotEmpty ||
        advancedWidgets.isNotEmpty ||
        hasUsage ||
        _analytics?.canSuggestUpgrade == true;

    final isSellerFallback =
        _unpublishedBusinessNotice != null ||
        _dashboard['inbox_type'] == 'seller';
    final hasBusiness =
        !isSellerFallback &&
        (_analytics != null ||
            _dashboard['business'] is Map ||
            _dashboard['inbox_type'] == 'business' ||
            AppPreferences().hasBusinessProfile);
    final totalReelsCount = parseNum(reelsMap?['total']) ?? publishedReelsCount;

    if (!hasDetailedMetrics) {
      if (!hasBusiness) {
        return IndividualDashboardOverview(
          publishedReels: publishedReelsCount,
          totalReels: totalReelsCount,
          draftReels: draftReelsCount,
          openLeads: openLeadsCount,
          unreadLeads: unreadLeadsCount,
          hasUnpublishedBusiness: _unpublishedBusinessNotice != null,
          onOpenReels: widget.onSelectTab != null
              ? () => widget.onSelectTab!(1)
              : null,
          onOpenLeads: widget.onSelectTab != null
              ? () => widget.onSelectTab!(3)
              : null,
        );
      }
      return const BusinessReportsEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top 2x2 KPI Automotive Grid
        _buildKpisGrid(
          views: viewsCount,
          viewsLast30Days: viewsLast30Days,
          leads: leadsCount,
          leadsLast30Days: leadsLast30Days,
          responseRate: responseRate,
          winRate: winRate,
          wonCount: wonDealsCount,
        ),
        const SizedBox(height: 10),

        if (hasAdvanced) ...[
          _buildEngagementStrip(
            reviewsAvg: reviewsAvg,
            reviewsCount: reviewsCount,
            totalLikes: totalLikes,
            totalSaves: totalSaves,
          ),
          const SizedBox(height: 12),
        ] else
          const SizedBox(height: 2),

        // Active Listings Quota Card
        if (hasUsage) ...[
          _buildUsageQuotaCard(
            activeListings: activeListings,
            maxListings: maxListings,
            maxPhotosPerListing: usage['max_photos_per_listing'],
            canUploadVideos: usage['can_upload_videos'],
          ),
          const SizedBox(height: 12),
        ],

        // Advanced Analytics & Diagrams
        if (hasAdvanced)
          Column(
            key: const ValueKey('portal-advanced'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAdvancedHeader(advanced['period_days']),
              const SizedBox(height: 12),
              ...advancedWidgets,
            ],
          ),

        // Upgrade Hint Button/Card
        if (_analytics?.canSuggestUpgrade == true) ...[
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              final c = AppColors.of(context);
              final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: c.isDark
                        ? const [Color(0xFF1F2430), Color(0xFF14171E)]
                        : const [Color(0xFFFFF5F5), Color(0xFFFEE2E2)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: activeCol.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: activeCol.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.auto_graph_rounded,
                            color: activeCol,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  Localizations.localeOf(context).languageCode ==
                                          'ar'
                                      ? 'اكتشف تفاصيل الأداء الكاملة'
                                      : 'Unlock Full Performance Insights',
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  Localizations.localeOf(context).languageCode ==
                                          'ar'
                                      ? 'قم بالترقية للحصول على رسوم الاتجاه البيانية وتحليل مسار العملاء'
                                      : 'Upgrade for 30-day trend charts and lead funnel analytics',
                                  style: TextStyle(
                                    color: c.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                        ),
                      ],
                    ),
                if (AppBootstrapService
                    .instance
                    .isInAppBillingCheckoutEnabled) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton(
                      key: const ValueKey('portal-upgrade'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: activeCol,
                        foregroundColor: c.isDark ? Colors.black : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.plansAndPricing),
                      child: Text(
                        AppStringsCatalog07.viewPlans.tr(context),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
            },
          ),
        ],
      ],
    );
  }
}