import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/chat/presentation/pages/chat_screen.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:roadik/injection_container.dart';

enum OwnerPortalSection { reels, leads, reports }

class LiveOwnerPortalScreen extends StatefulWidget {
  const LiveOwnerPortalScreen({
    super.key,
    required this.section,
    this.portalApi,
    this.initialLeadReference,
    this.embedded = false,
  });

  final OwnerPortalSection section;
  final OwnerPortalApi? portalApi;
  final String? initialLeadReference;
  final bool embedded;

  @override
  State<LiveOwnerPortalScreen> createState() => _LiveOwnerPortalScreenState();
}

class _LiveOwnerPortalScreenState extends State<LiveOwnerPortalScreen> {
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
  bool _deepLinkOpened = false;
  String _leadsFilter = 'all';
  String _leadsSourceFilter = 'all';
  String _leadsChannelFilter = 'all';
  bool _showAdvancedLeadsFilters = false;
  final TextEditingController _leadsSearchController = TextEditingController();
  String _leadsSearchQuery = '';
  String _reelsStatusFilter = 'all';
  String _reelsTypeFilter = 'all';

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

  Future<void> _load({bool next = false}) async {
    if (_working) return;
    if (!AppPreferences().isLoggedIn && widget.portalApi == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      switch (widget.section) {
        case OwnerPortalSection.reels:
          final page = await _api.getReels(
            page: next ? _page + 1 : 1,
            status: _reelsStatusFilter == 'all' ? null : _reelsStatusFilter,
            type: _reelsTypeFilter == 'all' ? null : _reelsTypeFilter,
          );
          if (!mounted) return;
          if (!next && _dashboard.isEmpty) {
            try {
              final dash = await _api.getDashboard();
              if (mounted && dash.isNotEmpty) {
                _dashboard = dash;
              }
            } catch (_) {}
          }
          setState(() {
            _reels = next ? [..._reels, ...page.items] : page.items;
            _page = page.page;
            _hasMore = page.hasMore;
          });
        case OwnerPortalSection.leads:
          final page = await _api.getLeads(
            page: next ? _page + 1 : 1,
            status: _leadsFilter == 'all' ? null : _leadsFilter,
            source: _leadsSourceFilter == 'all' ? null : _leadsSourceFilter,
            channel: _leadsChannelFilter == 'all' ? null : _leadsChannelFilter,
          );
          if (!mounted) return;
          setState(() {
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
          final dashboard = await _api.getDashboard();
          final analytics = await _api.getAnalytics();
          if (!mounted) return;
          setState(() {
            _dashboard = dashboard;
            _analytics = analytics;
          });
      }
      if (mounted) setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _errorText(error);
        _loading = false;
      });
    }
  }

  String _errorText(Object error) {
    final apiError = error is DioException
        ? ApiResponseParser.exceptionFromDio(error)
        : error;
    if (apiError is ApiException) {
      return [
        apiError.message,
        if (apiError.upgradeHint) AppStrings.viewPlans.tr(context),
      ].join('\n');
    }
    return apiError.toString().replaceFirst('Bad state: ', '');
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      await action();
      if (mounted) {
        setState(() => _working = false);
        await _load();
      }
    } catch (error) {
      if (mounted) {
        setState(() => _working = false);
        AppToast.showError(context, _errorText(error));
      }
    }
  }

  String _title(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return switch (widget.section) {
      OwnerPortalSection.reels => isAr ? 'ريلاتي' : AppStrings.myReels.tr(context),
      OwnerPortalSection.leads => isAr ? 'استفسارات العملاء' : 'Customer Leads',
      OwnerPortalSection.reports => AppStrings.merchantReports.tr(context),
    };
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
      backgroundColor: colors.surface,
      appBar: MainAppbar(
        title: _title(context),
        backBtn: Navigator.canPop(context),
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
              tooltip: AppStrings.businessManagement.tr(context),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.businessManagement),
            ),
        ],
      ),
      body: !AppPreferences().isLoggedIn && widget.portalApi == null
          ? RoadikGuestPlaceholder(
              icon: Icons.store_rounded,
              title: _title(context),
              message: AppStrings.merchantPortalGuestNotice.tr(context),
              onLoggedIn: _load,
            )
          : _loading && !hasContent
          ? _buildPortalShimmer(context)
          : _error != null && !hasContent
          ? _errorView()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  if (_error != null) _errorView(compact: true),
                  switch (widget.section) {
                    OwnerPortalSection.reels => _reelsList(),
                    OwnerPortalSection.leads => _leadsList(),
                    OwnerPortalSection.reports => _report(),
                  },
                  if (_hasMore && widget.section != OwnerPortalSection.reports)
                    TextButton(
                      onPressed: _loading ? null : () => _load(next: true),
                      child: Text(AppStrings.more.tr(context)),
                    ),
                  if (_loading && hasContent)
                    _buildPaginationShimmer(),
                ],
              ),
            ),
    );
  }

  Widget _buildPortalShimmer(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC);
    final highlightColor = isDark ? const Color(0xFF262C3A) : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          switch (widget.section) {
            OwnerPortalSection.reels => _buildReelsShimmer(),
            OwnerPortalSection.leads => _buildLeadsShimmer(),
            OwnerPortalSection.reports => _buildReportsShimmer(),
          },
        ],
      ),
    );
  }

  Widget _buildPaginationShimmer() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC);
    final highlightColor = isDark ? const Color(0xFF262C3A) : const Color(0xFFF2F4F7);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildReelsShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: List.generate(
            4,
            (index) => Expanded(
              child: Container(
                height: 34,
                margin: EdgeInsetsDirectional.only(end: index < 3 ? 8 : 0),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < 3; i++) ...[
          Container(
            height: 130,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 106,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 140,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 90,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            width: 50,
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 60,
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLeadsShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 76,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(
            3,
            (index) => Expanded(
              child: Container(
                height: 34,
                margin: EdgeInsetsDirectional.only(end: index < 2 ? 8 : 0),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < 4; i++) ...[
          Container(
            height: 96,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 110,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 50,
                            height: 18,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 80,
                        height: 11,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 200,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReportsShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 110,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          height: 170,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ],
    );
  }

  Widget _errorView({bool compact = false}) => Center(
    child: Padding(
      padding: EdgeInsets.all(compact ? 8 : 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.of(context).textSecondary),
          ),
          TextButton(
            key: const ValueKey('portal-retry'),
            onPressed: _load,
            child: Text(AppStrings.retry.tr(context)),
          ),
        ],
      ),
    ),
  );

  Widget _reelsList() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildReelsHeader(isDark),
        if (_reels.isEmpty)
          _buildReelsEmptyState(isDark)
        else
          for (final reel in _reels)
            _buildOwnerReelCard(reel),
      ],
    );
  }

  Widget _buildReelsHeader(bool isDark) {
    final subscription = _dashboard['subscription'] is Map
        ? Map<String, dynamic>.from(_dashboard['subscription'] as Map)
        : const <String, dynamic>{};
    final planName = _dashboard['plan_name']?.toString() ??
        _dashboard['package']?.toString() ??
        subscription['plan_name']?.toString() ??
        _dashboard['tier_label']?.toString() ??
        'باقة الأعمال المضمّنة';
    final tier = _dashboard['tier']?.toString() ?? subscription['tier']?.toString() ?? 'free';
    final isFreeTier = tier.toLowerCase().contains('free') ||
        planName.contains('مجاني') ||
        planName.contains('المضمّنة');

    final boostCount = _dashboard['boost_credits'] ??
        _dashboard['boost_slots'] ??
        _dashboard['available_boosts'] ??
        _dashboard['boosts_left'] ??
        3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Visibility & Promotions Card (الظهور والتعزيزات) - Web Parity
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF141720) : Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isDark ? const Color(0xFF262C3A) : Colors.grey.withValues(alpha: 0.22),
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
                    padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1A1E29) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: isDark ? const Color(0xFF283144) : Colors.grey.shade300,
                        width: 0.8,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F2F24),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(color: const Color(0xFF1F5C46)),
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
                            side: const BorderSide(color: Color(0xFFE11D48), width: 1),
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                          ),
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.plansAndPricing),
                          child: Text(
                            'الخطة والحدود',
                            style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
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
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.plansAndPricing),
                          child: Text(
                            'ترقية',
                            style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 7.h),
              Divider(
                height: 1,
                color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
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

        // Status Filter Pills (الكل 2، نشط 2، المسودات، مباع، مخفي)
        _buildStatusFilterRow(isDark),
        SizedBox(height: 8.h),

        // Type Filter Pills (الكل، مركبات، خدمات، عام)
        _buildTypeFilterRow(isDark),
        SizedBox(height: 12.h),
      ],
    );
  }

  Widget _buildStatusFilterRow(bool isDark) {
    final totalCount = _reels.length;
    final activeCount = _reels.where((r) => r.status == 'published').length;
    final draftCount = _reels.where((r) => r.status == 'draft').length;
    final soldCount = _reels.where((r) => r.status == 'sold').length;
    final hiddenCount = _reels.where((r) => r.status == 'hidden').length;

    final filters = [
      {'id': 'all', 'label': 'الكل', 'count': totalCount > 0 ? totalCount : null},
      {'id': 'published', 'label': 'نشط', 'count': activeCount > 0 ? activeCount : null},
      {'id': 'draft', 'label': 'المسودات', 'count': draftCount > 0 ? draftCount : null},
      {'id': 'sold', 'label': 'مباع', 'count': soldCount > 0 ? soldCount : null},
      {'id': 'hidden', 'label': 'مخفي', 'count': hiddenCount > 0 ? hiddenCount : null},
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
                    setState(() {
                      _reelsStatusFilter = item['id'] as String;
                      _page = 0;
                    });
                    _load();
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: _reelsStatusFilter == item['id']
                        ? AppColors.roadikYellow
                        : (isDark ? const Color(0xFF141720) : Colors.white),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: _reelsStatusFilter == item['id']
                          ? AppColors.roadikYellow
                          : (isDark ? const Color(0xFF262C3A) : Colors.grey.shade300),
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
                              ? Colors.black
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                      if (item['count'] != null) ...[
                        SizedBox(width: 5.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                          decoration: BoxDecoration(
                            color: _reelsStatusFilter == item['id']
                                ? Colors.black.withValues(alpha: 0.14)
                                : (isDark ? const Color(0xFF222838) : Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            '${item['count']}',
                            style: TextStyle(
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.bold,
                              color: _reelsStatusFilter == item['id']
                                  ? Colors.black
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
      {'id': 'commercial', 'label': 'المركبات', 'icon': Icons.directions_car_rounded},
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
                    setState(() {
                      _reelsTypeFilter = item['id'] as String;
                      _page = 0;
                    });
                    _load();
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: _reelsTypeFilter == item['id']
                        ? (isDark ? const Color(0xFF222838) : const Color(0xFFEFF2F8))
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: _reelsTypeFilter == item['id']
                          ? AppColors.roadikYellow
                          : (isDark ? const Color(0xFF262C3A) : Colors.grey.shade300),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 13.sp,
                        color: _reelsTypeFilter == item['id']
                            ? AppColors.roadikYellow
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

  Widget _buildReelsEmptyState(bool isDark) {
    final hasFilters = _reelsStatusFilter != 'all' || _reelsTypeFilter != 'all';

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
            hasFilters ? 'لا توجد إعلانات مطابقة' : 'لا توجد ريلات منشورة حتى الآن',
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
                foregroundColor: AppColors.roadikYellow,
                side: const BorderSide(color: AppColors.roadikYellow),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('عرض جميع الإعلانات'),
              onPressed: () {
                setState(() {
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
                backgroundColor: AppColors.roadikYellow,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('نشر أول ريل'),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.reelPublish),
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

    String typeLabel = '';
    if (reel.publishKind == 'commercial' || reel.publishKind == 'vehicle') {
      typeLabel = 'مركبات';
    } else if (reel.publishKind == 'service') {
      typeLabel = 'خدمات';
    } else if (reel.publishKind != null && reel.publishKind!.isNotEmpty) {
      typeLabel = reel.publishKind!;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section: Thumbnail + Metadata
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 9:16 Vertical Video Thumbnail Box
                GestureDetector(
                  onTap: () {
                    // Quick launch in feed
                    Navigator.pushNamed(
                      context,
                      AppRoutes.main,
                      arguments: {
                        'initialIndex': 0,
                        'initialReelSlug': reel.id,
                      },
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
                          if (reel.posterUrl != null && reel.posterUrl!.isNotEmpty)
                            Image.network(
                              reel.posterUrl!,
                              width: 84.w,
                              height: 118.h,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(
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
                              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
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
                            padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(color: statusFg.withValues(alpha: 0.4), width: 0.8),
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
                              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1F2432) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF2E364A) : Colors.grey.shade300,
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
            ),
            SizedBox(height: 12.h),

            // Performance & Analytics 3-Tile Row (المشاهدات | الإعجابات | العملاء)
            Container(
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
                  // 1: المشاهدات
                  Expanded(
                    child: _buildReelMetricTile(
                      icon: Icons.visibility_outlined,
                      iconColor: AppColors.roadikYellow,
                      value: '${reel.views ?? 0}',
                      label: 'مشاهدة',
                      isDark: isDark,
                    ),
                  ),
                  Container(
                    height: 24.h,
                    width: 1,
                    color: isDark ? const Color(0xFF1E2330) : Colors.grey.shade300,
                  ),
                  // 2: الإعجابات
                  Expanded(
                    child: _buildReelMetricTile(
                      icon: Icons.favorite_border_rounded,
                      iconColor: Colors.redAccent,
                      value: '${reel.likes ?? 0}',
                      label: 'إعجاب',
                      isDark: isDark,
                    ),
                  ),
                  Container(
                    height: 24.h,
                    width: 1,
                    color: isDark ? const Color(0xFF1E2330) : Colors.grey.shade300,
                  ),
                  // 3: العملاء والرسائل (Clickable to filtered leads)
                  Expanded(
                    child: InkWell(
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
                        label: 'عميل',
                        isDark: isDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Divider(
              height: 1,
              color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
            ),
            SizedBox(height: 10.h),

            // Actions Row - Unified, sleek horizontal bar
            () {
              final canBoost = reel.status == 'published' &&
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
                      AppStrings.editReel.tr(context),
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
                              AppStrings.publishNow.tr(context),
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.roadikYellow,
                            foregroundColor: Colors.black,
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
                  ] else if (canBoost) ...[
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
                              AppStrings.markAsSold.tr(context),
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? AppColors.roadikYellow : const Color(0xFFB45309),
                            side: BorderSide(
                              color: isDark ? AppColors.roadikYellow : const Color(0xFFD97706),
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
                          color: isDark ? const Color(0xFF4C1D24) : const Color(0xFFFECACA),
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
                        tooltip: AppStrings.deleteAction.tr(context),
                      ),
                    ),
                ],
              );
            }(),
          ],
        ),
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
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: iconColor,
                    ),
                  ),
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
        title: Text(AppStrings.deleteReelConfirm.tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppStrings.cancelAction.tr(context)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppStrings.deleteAction.tr(context)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _perform(() => _api.deleteReel(reel));
    }
  }

  String _reelStatus(String status) => switch (status) {
    'published' => AppStrings.reelStatusPublished.tr(context),
    'draft' => AppStrings.reelStatusDraft.tr(context),
    'sold' => AppStrings.reelStatusSold.tr(context),
    'hidden' => AppStrings.reelStatusHidden.tr(context),
    _ => status,
  };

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
            onChanged: (val) => setState(() => _leadsSearchQuery = val),
            style: TextStyle(
              fontSize: 13.sp,
              color: isDark ? Colors.white : Colors.black87,
            ),
            decoration: InputDecoration(
              hintText: isAr ? 'بحث في استفسارات العملاء...' : 'Search leads...',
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
                        setState(() => _leadsSearchQuery = '');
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
        _buildLeadsFilterTabs(),
        const SizedBox(height: 12),
        if (displayedLeads.isEmpty)
          _emptyLeadsView()
        else
          for (final lead in displayedLeads)
            _buildLeadCard(lead),
      ],
    );
  }

  Widget _buildLeadsFilterTabs() {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final count = _leads.length;
    final allLabel = isAr
        ? (count > 0 ? 'الكل $count' : 'الكل')
        : (count > 0 ? 'All $count' : 'All');

    final filters = [
      ('all', allLabel),
      ('new', isAr ? 'قيد الانتظار' : 'Pending'),
      ('contacted', isAr ? 'تم الرد' : 'Replied'),
      ('negotiating', isAr ? 'قيد النقاش' : 'Negotiating'),
      ('won', isAr ? 'تمت الصفقة' : 'Deal Won'),
      ('lost', isAr ? 'مغلق' : 'Closed'),
    ];

    final hasAdvancedFilters = _leadsSourceFilter != 'all' || _leadsChannelFilter != 'all';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (id, label) in filters)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: _leadsFilter == id,
                    selectedColor: AppColors.roadikYellow,
                    backgroundColor: const Color(0xFF14171E),
                    labelStyle: TextStyle(
                      color: _leadsFilter == id ? Colors.black : Colors.white70,
                      fontSize: 12,
                      fontWeight: _leadsFilter == id ? FontWeight.bold : FontWeight.w500,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: _leadsFilter == id
                            ? AppColors.roadikYellow
                            : const Color(0xFF262C3A),
                      ),
                    ),
                    showCheckmark: false,
                    onSelected: (selected) {
                      if (selected && _leadsFilter != id) {
                        setState(() {
                          _leadsFilter = id;
                          _page = 0;
                        });
                        _load();
                      }
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ActionChip(
                  avatar: Icon(
                    _showAdvancedLeadsFilters
                        ? Icons.tune_rounded
                        : Icons.filter_list_rounded,
                    size: 14,
                    color: _showAdvancedLeadsFilters || hasAdvancedFilters
                        ? Colors.black
                        : AppColors.roadikYellow,
                  ),
                  label: Text(
                    isAr ? 'مزيد من الفلاتر' : 'More Filters',
                    style: TextStyle(
                      color: _showAdvancedLeadsFilters || hasAdvancedFilters
                          ? Colors.black
                          : Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: _showAdvancedLeadsFilters || hasAdvancedFilters
                      ? AppColors.roadikYellow
                      : const Color(0xFF14171E),
                  side: BorderSide(
                    color: _showAdvancedLeadsFilters || hasAdvancedFilters
                        ? AppColors.roadikYellow
                        : const Color(0xFF262C3A),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onPressed: () {
                    setState(() {
                      _showAdvancedLeadsFilters = !_showAdvancedLeadsFilters;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        if (_showAdvancedLeadsFilters)
          _buildAdvancedLeadsFilters(isAr),
      ],
    );
  }

  Widget _buildAdvancedLeadsFilters(bool isAr) {
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, size: 16, color: AppColors.roadikYellow),
              const SizedBox(width: 8),
              Text(
                isAr ? 'تصفية متقدمة للرسائل' : 'Advanced Filters',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (_leadsSourceFilter != 'all' || _leadsChannelFilter != 'all')
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _leadsSourceFilter = 'all';
                      _leadsChannelFilter = 'all';
                      _page = 0;
                    });
                    _load();
                  },
                  child: Text(
                    isAr ? 'مسح' : 'Reset',
                    style: const TextStyle(
                      color: AppColors.roadikRed,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isAr ? 'المصدر (من):' : 'Source:',
            style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final (val, lbl) in [
                ('all', isAr ? 'أي مكان' : 'Anywhere'),
                ('reel', isAr ? 'Reel' : 'Reel'),
                ('profile', isAr ? 'Profile' : 'Profile'),
              ])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ChoiceChip(
                    label: Text(lbl, style: const TextStyle(fontSize: 11)),
                    selected: _leadsSourceFilter == val,
                    selectedColor: AppColors.roadikYellow,
                    backgroundColor: const Color(0xFF1B202B),
                    labelStyle: TextStyle(
                      color: _leadsSourceFilter == val ? Colors.black : Colors.white70,
                      fontWeight: _leadsSourceFilter == val ? FontWeight.bold : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    showCheckmark: false,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _leadsSourceFilter = val;
                          _page = 0;
                        });
                        _load();
                      }
                    },
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isAr ? 'طريقة التواصل:' : 'Contact Channel:',
            style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (val, lbl) in [
                  ('all', isAr ? 'أي وسيلة' : 'Any'),
                  ('chat', isAr ? 'المحادثة' : 'Chat'),
                  ('whatsapp', isAr ? 'واتساب' : 'WhatsApp'),
                  ('phone', isAr ? 'اتصال' : 'Phone'),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      label: Text(lbl, style: const TextStyle(fontSize: 11)),
                      selected: _leadsChannelFilter == val,
                      selectedColor: AppColors.roadikYellow,
                      backgroundColor: const Color(0xFF1B202B),
                      labelStyle: TextStyle(
                        color: _leadsChannelFilter == val ? Colors.black : Colors.white70,
                        fontWeight: _leadsChannelFilter == val ? FontWeight.bold : FontWeight.normal,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      showCheckmark: false,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _leadsChannelFilter = val;
                            _page = 0;
                          });
                          _load();
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyLeadsView() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_rounded, size: 48, color: Colors.white24),
          const SizedBox(height: 12),
          Text(
            'لا توجد طلبات في هذه الحالة',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ستظهر طلبات واستفسارات العملاء الجديدة فور وصولها',
            style: TextStyle(color: Colors.white38, fontSize: 11.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLeadCard(PortalLead lead) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final statusColor = _leadStatusColor(lead.status);
    final statusText = _leadStatusText(lead.status);
    final name = lead.customerName?.isNotEmpty == true
        ? lead.customerName!
        : (isAr ? 'عميل روديك' : 'Roadik Customer');
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'ع';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showLead(lead),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Avatar + Customer Name + Time Ago
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.roadikYellow.withValues(alpha: 0.15),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: AppColors.roadikYellow,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (lead.contextLabel != null && lead.contextLabel!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            lead.contextLabel!,
                            style: const TextStyle(
                              color: AppColors.roadikYellow,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (lead.createdAt != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      _timeAgo(lead.createdAt, context),
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),

              // Message preview (نص الرسالة)
              if (lead.message != null && lead.message!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B202B),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    lead.message!,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],

              // Bottom Badges Row:
              // تمت المصادقة (إن وجدت) + تمت الصفقة (بادج الحالة) + المحادثة + السهم المضبوط
              const SizedBox(height: 12),
              Row(
                children: [
                  // بادج الحالة: تمت الصفقة / قيد الانتظار / تم الرد / إلخ
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // بادج تمت المصادقة (إن كان العميل موثقاً / مصادقاً عليه)
                  if (lead.isVerified) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 12),
                          const SizedBox(width: 4),
                          Text(
                            isAr ? 'تمت المصادقة' : 'Verified',
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(width: 8),
                  // المحادثة (أو اتصال / واتساب)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF262C3A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          lead.channel == 'phone'
                              ? Icons.phone_in_talk_rounded
                              : lead.channel == 'whatsapp'
                                  ? Icons.phone_android_rounded
                                  : Icons.forum_outlined,
                          size: 13,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          lead.channel == 'phone'
                              ? (isAr ? 'اتصال' : 'Phone')
                              : lead.channel == 'whatsapp'
                                  ? (isAr ? 'واتساب' : 'WhatsApp')
                                  : (isAr ? 'المحادثة' : 'Chat'),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),
                  // اتجاه السهم مضبوط في العربي (يشير إلى جهة الدخول)
                  Icon(
                    isAr ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    size: 18,
                    color: Colors.white38,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime? date, BuildContext context) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (diff.inDays >= 30) {
      final months = (diff.inDays / 30).floor();
      return isAr ? 'منذ $months شهر' : '$months mo ago';
    } else if (diff.inDays >= 14) {
      return isAr ? 'منذ أسبوعين' : '2w ago';
    } else if (diff.inDays >= 7) {
      return isAr ? 'منذ أسبوع' : '1w ago';
    } else if (diff.inDays >= 2) {
      return isAr ? 'منذ ${diff.inDays} أيام' : '${diff.inDays}d ago';
    } else if (diff.inDays == 1) {
      return isAr ? 'أمس' : 'Yesterday';
    } else if (diff.inHours >= 1) {
      return isAr ? 'منذ ${diff.inHours} ساعة' : '${diff.inHours}h ago';
    } else if (diff.inMinutes >= 1) {
      return isAr ? 'منذ ${diff.inMinutes} دقيقة' : '${diff.inMinutes}m ago';
    } else {
      return isAr ? 'الآن' : 'Just now';
    }
  }

  Color _leadStatusColor(String status) => switch (status) {
    'won' => const Color(0xFF10B981),
    'new' => AppColors.roadikYellow,
    'contacted' => Colors.lightBlueAccent,
    'negotiating' => Colors.orangeAccent,
    'lost' => AppColors.roadikRed,
    _ => Colors.grey,
  };

  String _leadStatusText(String status) => switch (status) {
    'won' => 'تمت الصفقة',
    'new' => 'قيد الانتظار',
    'contacted' => 'تم الرد',
    'negotiating' => 'قيد النقاش',
    'lost' => 'لم تتم الصفقة',
    _ => status,
  };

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
        backgroundColor: const Color(0xFF14171E),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        showDragHandle: true,
        builder: (sheet) => SafeArea(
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
                      backgroundColor: AppColors.roadikYellow.withValues(alpha: 0.15),
                      child: Text(
                        (lead.customerName?.isNotEmpty == true
                                ? lead.customerName![0]
                                : 'ع')
                            .toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.roadikYellow,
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
                                : (Localizations.localeOf(context).languageCode == 'ar' ? 'عميل روديك' : 'Roadik Customer'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (lead.contextLabel != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              lead.contextLabel!,
                              style: const TextStyle(
                                color: AppColors.roadikYellow,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _leadStatusColor(lead.status).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _leadStatusColor(lead.status).withValues(alpha: 0.4),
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
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 12),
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
                      color: const Color(0xFF1B202B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'رسالة العميل:',
                          style: TextStyle(color: Colors.white38, fontSize: 10.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lead.message!,
                          style: const TextStyle(
                            color: Colors.white,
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
                          backgroundColor: AppColors.roadikYellow,
                          foregroundColor: Colors.black,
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
                                  ? AppStrings.replyToCustomer
                                  : AppStrings.chatTitle)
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
                          foregroundColor: AppColors.roadikYellow,
                          side: const BorderSide(color: AppColors.roadikYellow),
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
                  const Divider(color: Colors.white12, height: 20),
                  const Text(
                    'إدارة حالة الصفقة:',
                    style: TextStyle(
                      color: Colors.white70,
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
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: status == 'won'
                                  ? const Color(0xFF10B981)
                                  : (status == 'lost'
                                      ? AppColors.roadikRed
                                      : const Color(0xFF262C3A)),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(sheet);
                              _perform(
                                () => _api.updateLeadStatus(lead, status),
                              );
                            },
                            child: Text(
                              status == 'won'
                                  ? 'تمت الصفقة بنجاح 🎉'
                                  : (status == 'lost'
                                      ? 'إغلاق الصفقة (لم تتم)'
                                      : _terminalLabel(status)),
                            ),
                          ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'عند تحديد الصفقة كمكتملة، سيتم توجيه دعوة للعميل لتقييمك عبر البريد أو واتساب.',
                    style: TextStyle(color: Colors.white38, fontSize: 10),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        AppToast.showError(context, _errorText(error));
      }
    }
  }

  Future<void> _replyToLead(PortalLead lead) async {
    final controller = TextEditingController();
    final message = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(AppStrings.replyToCustomer.tr(context)),
        content: TextField(
          controller: controller,
          maxLength: 2000,
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(AppStrings.cancel.tr(context)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, controller.text.trim()),
            child: Text(AppStrings.sendLeadReply.tr(context)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (message?.isNotEmpty == true) {
      await _perform(() => _api.replyToLead(lead, message!));
    }
  }

  String _terminalLabel(String status) => switch (status) {
    'won' => AppStrings.leadActionWon.tr(context),
    'lost' => AppStrings.leadActionLost.tr(context),
    'spam' => AppStrings.leadActionSpam.tr(context),
    _ => status,
  };

  Widget _report() {
    final source = _dashboard['summary'] is Map
        ? Map<String, dynamic>.from(_dashboard['summary'] as Map)
        : _dashboard['metrics'] is Map
        ? Map<String, dynamic>.from(_dashboard['metrics'] as Map)
        : _dashboard;
    final summary = _analytics?.summary ?? const <String, dynamic>{};
    final advanced = _analytics?.advanced;
    final hasAdvanced =
        advanced != null && _analytics?.gates['has_live_presence'] != false;
    final usage = _analytics?.usage ?? const <String, dynamic>{};
    final activeListings = usage['active_listings'];
    final maxListings = usage['max_listings'];
    final hasUsage = activeListings is num && maxListings is num;

    // Extract core KPIs
    num getNum(List<String> keys, {num fallback = 0}) {
      for (final k in keys) {
        final val = summary[k] ?? source[k] ?? advanced?[k];
        if (val is num) return val;
        if (val is String) {
          final parsed = num.tryParse(val);
          if (parsed != null) return parsed;
        }
      }
      return fallback;
    }

    final viewsCount = getNum(['views_last_30_days', 'total_listing_views', 'total_views', 'views']);
    final leadsCount = getNum(['total_leads', 'leads', 'total_messages', 'messages']);
    final responseRate = getNum(['lead_response_rate'], fallback: 100);
    final wonDealsCount = getNum(['won_leads_count', 'won']);
    final winRate = getNum(['lead_win_rate'], fallback: leadsCount > 0 ? ((wonDealsCount * 100) / leadsCount).round() : 0);

    final metrics = <MapEntry<String, dynamic>>[];
    void addMetric(List<String> keys, String label) {
      dynamic value;
      for (final key in keys) {
        value = summary[key] ?? source[key];
        if (value != null) break;
      }
      if (value is num || value is String && num.tryParse(value) != null) {
        metrics.add(MapEntry(label, value));
      }
    }

    addMetric(['total_views', 'views'], AppStrings.totalViews.tr(context));
    addMetric(['total_leads', 'leads'], AppStrings.leads.tr(context));
    addMetric(['total_messages', 'messages'], AppStrings.totalMessages.tr(context));
    addMetric(['won_leads_count', 'won'], AppStrings.completedDeals.tr(context));
    addMetric(['published_reels', 'reels_count'], AppStrings.publishedReels.tr(context));

    final advancedMetrics = <MapEntry<String, dynamic>>[];
    if (hasAdvanced) {
      for (final (key, label) in [
        ('views_last_30_days', AppStrings.totalViews.tr(context)),
        ('total_listing_views', AppStrings.totalViews.tr(context)),
        ('published_listings', AppStrings.publishedReels.tr(context)),
        ('lead_response_rate', AppStrings.responseRate.tr(context)),
        ('lead_win_rate', AppStrings.analyticsWinRate.tr(context)),
        ('reviews_count', AppStrings.analyticsReviewCount.tr(context)),
      ]) {
        final value = advanced[key];
        if (value is num || value is String && num.tryParse(value) != null) {
          advancedMetrics.add(MapEntry(label, value));
        }
      }
    }

    final advancedWidgets = <Widget>[];
    if (hasAdvanced) {
      final charts = advanced['charts'];
      for (final (key, label) in [
        ('trend', AppStrings.analyticsTrend.tr(context)),
        ('funnel', AppStrings.analyticsFunnel.tr(context)),
        ('channels', AppStrings.analyticsChannels.tr(context)),
        ('pipeline', AppStrings.analyticsPipeline.tr(context)),
      ]) {
        final card = _chartCard(key, label, charts is Map ? charts[key] : null);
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
        advancedWidgets.add(_buildTopListingsCard(topListings));
      }
    }

    if (metrics.isEmpty &&
        advancedMetrics.isEmpty &&
        advancedWidgets.isEmpty &&
        !hasUsage &&
        _analytics?.canSuggestUpgrade != true) {
      return _empty();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top 2x2 KPI Automotive Grid
        _buildKpisGrid(
          views: viewsCount,
          leads: leadsCount,
          responseRate: responseRate,
          winRate: winRate,
          wonCount: wonDealsCount,
        ),
        const SizedBox(height: 12),

        // Active Listings Quota Card
        if (hasUsage) ...[
          _buildUsageQuotaCard(activeListings: activeListings, maxListings: maxListings),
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
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1F2430), Color(0xFF14171E)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.roadikYellow.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.roadikYellow.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_graph_rounded, color: AppColors.roadikYellow, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'اكتشف تفاصيل الأداء الكاملة',
                            style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'قم بالترقية للحصول على رسوم الاتجاه البيانية وتحليل مسار العملاء',
                            style: TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton(
                    key: const ValueKey('portal-upgrade'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.roadikYellow,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.plansAndPricing),
                    child: Text(
                      AppStrings.viewPlans.tr(context),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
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

  Widget _buildKpisGrid({
    required num views,
    required num leads,
    required num responseRate,
    required num winRate,
    required num wonCount,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: AppStrings.totalViews.tr(context),
                value: '$views',
                subtitle: 'مشاهدة إعلانات وريلز',
                icon: Icons.visibility_rounded,
                accentColor: AppColors.roadikYellow,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: AppStrings.leads.tr(context),
                value: '$leads',
                subtitle: 'استفسارات وطلبات تواصل',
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
                title: AppStrings.responseRate.tr(context),
                value: '$responseRate%',
                subtitle: 'سرعة الرد على العملاء',
                icon: Icons.speed_rounded,
                accentColor: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: AppStrings.completedDeals.tr(context),
                value: wonCount > 0 ? '$wonCount' : '$winRate%',
                subtitle: wonCount > 0 ? 'صفقات تمت بنجاح' : 'نسبة إتمام الصفقات',
                icon: Icons.verified_rounded,
                accentColor: const Color(0xFFF59E0B),
              ),
            ),
          ],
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: accentColor),
              ),
              const Spacer(),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white38, fontSize: 10),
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
  }) {
    final active = (activeListings as num).toDouble();
    final max = (maxListings as num).toDouble();
    final percent = max > 0 ? (active / max).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: AppColors.roadikYellow, size: 18),
              const SizedBox(width: 8),
              Text(
                AppStrings.analyticsActiveListings.tr(context),
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '${active.toInt()} / ${max > 1000 ? 'غير محدود' : max.toInt()}',
                style: const TextStyle(color: AppColors.roadikYellow, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 7,
              backgroundColor: const Color(0xFF262C3A),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.roadikYellow),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            max > 1000
                ? 'لديك باقة غير محدودة لنشر إعلانات السيارات والريلز'
                : 'استهلكت ${(percent * 100).toInt()}% من سعة إعلاناتك النشطة',
            style: const TextStyle(color: Colors.white38, fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedHeader(dynamic periodDays) {
    final days = periodDays is num ? periodDays.toInt() : 30;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2B3346)),
      ),
      child: Row(
        children: [
          const Icon(Icons.insights_rounded, color: AppColors.roadikYellow, size: 18),
          const SizedBox(width: 8),
          const Text(
            'تحليلات ومخططات الأداء',
            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 11, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  'آخر $days يوم',
                  style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget? _chartCard(String key, String title, dynamic value) {
    final rows = _parseChartRows(value);
    if (rows.isEmpty) return null;

    if (key == 'trend') {
      return _buildTrendChartCard(title, rows);
    } else if (key == 'funnel') {
      return _buildFunnelChartCard(title, rows);
    } else if (key == 'channels') {
      return _buildChannelsChartCard(title, rows);
    } else if (key == 'pipeline') {
      return _buildPipelineChartCard(title, rows);
    }

    return _buildGenericBarChartCard(title, rows);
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
          final label = (row['label'] ??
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

  Widget _buildTrendChartCard(String title, List<(String, double)> rows) {
    final maxValue = rows.map((r) => r.$2).fold<double>(0, (a, b) => a > b ? a : b);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.show_chart_rounded, color: AppColors.roadikYellow, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.roadikYellow,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text('المشاهدات', style: TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final row in rows) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (row.$2 > 0)
                            Text(
                              row.$2.toInt().toString(),
                              style: const TextStyle(color: Colors.white70, fontSize: 9.5),
                            )
                          else
                            const SizedBox(height: 12),
                          const SizedBox(height: 4),
                          Container(
                            width: 14,
                            height: maxValue == 0 ? 4 : (row.$2 / maxValue * 70).clamp(4.0, 70.0),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: row.$2 > 0
                                    ? [AppColors.roadikYellow, AppColors.roadikYellow.withValues(alpha: 0.4)]
                                    : [const Color(0xFF262C3A), const Color(0xFF262C3A)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 24,
                            child: Text(
                              row.$1.length > 5 ? row.$1.substring(row.$1.length - 2) : row.$1,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white38, fontSize: 9.5),
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFunnelChartCard(String title, List<(String, double)> rows) {
    final max = rows.isNotEmpty ? rows.first.$2 : 1.0;
    const stageColors = [
      AppColors.roadikYellow,
      Color(0xFFF59E0B),
      Color(0xFF38BDF8),
      Color(0xFF10B981),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_alt_outlined, color: AppColors.roadikYellow, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final (i, row) in rows.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        row.$1,
                        style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        '${row.$2.toInt()}',
                        style: TextStyle(
                          color: stageColors[i % stageColors.length],
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: max > 0 ? (row.$2 / max).clamp(0.05, 1.0) : 0.05,
                      minHeight: 8,
                      backgroundColor: const Color(0xFF262C3A),
                      valueColor: AlwaysStoppedAnimation<Color>(stageColors[i % stageColors.length]),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChannelsChartCard(String title, List<(String, double)> rows) {
    final total = rows.fold<double>(0, (a, b) => a + b.$2);
    final channelColors = {
      'chat': const Color(0xFF38BDF8),
      'phone': AppColors.roadikYellow,
      'whatsapp': const Color(0xFF10B981),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.pie_chart_outline_rounded, color: AppColors.roadikYellow, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Segmented Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  for (final row in rows)
                    if (row.$2 > 0)
                      Expanded(
                        flex: ((row.$2 / (total == 0 ? 1 : total)) * 100).toInt().clamp(1, 100),
                        child: Container(
                          color: channelColors[row.$1.toLowerCase()] ?? AppColors.roadikYellow,
                        ),
                      ),
                  if (total == 0)
                    Expanded(child: Container(color: const Color(0xFF262C3A))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Channel Legend & Breakdown
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final row in rows)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: channelColors[row.$1.toLowerCase()] ?? Colors.white70,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_channelLabel(row.$1)}: ${row.$2.toInt()} (${total > 0 ? ((row.$2 / total) * 100).toInt() : 0}%)',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _channelLabel(String channel) => switch (channel.toLowerCase()) {
    'chat' => 'المحادثات',
    'phone' => 'اتصال الهاتف',
    'whatsapp' => 'واتساب',
    _ => channel,
  };

  Widget _buildPipelineChartCard(String title, List<(String, double)> rows) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.alt_route_rounded, color: AppColors.roadikYellow, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _leadStatusColor(row.$1),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 90,
                    child: Text(
                      _leadStatusText(row.$1),
                      style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: row.$2 > 0 ? (row.$2 / 10).clamp(0.1, 1.0) : 0,
                        minHeight: 6,
                        backgroundColor: const Color(0xFF262C3A),
                        valueColor: AlwaysStoppedAnimation<Color>(_leadStatusColor(row.$1)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${row.$2.toInt()}',
                    style: TextStyle(
                      color: _leadStatusColor(row.$1),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGenericBarChartCard(String title, List<(String, double)> rows) {
    final maxValue = rows.map((row) => row.$2.abs()).fold<double>(0, (a, b) => a > b ? a : b);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 76,
                    child: Text(
                      row.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: maxValue == 0 ? 0 : row.$2.abs() / maxValue,
                        color: AppColors.roadikYellow,
                        backgroundColor: const Color(0xFF262C3A),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 40,
                    child: Text(
                      row.$2.toStringAsFixed(0),
                      textAlign: TextAlign.end,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopListingsCard(List<Map<String, dynamic>> topListings) {
    const rankColors = [Color(0xFFFFD700), Color(0xFFC0C0C0), Color(0xFFCD7F32)];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.roadikYellow, size: 18),
              const SizedBox(width: 8),
              Text(
                AppStrings.analyticsTopListings.tr(context),
                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final (i, item) in topListings.indexed)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1B202B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF262C3A)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: (i < 3 ? rankColors[i] : Colors.white24).withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '#${i + 1}',
                      style: TextStyle(
                        color: i < 3 ? rankColors[i] : Colors.white70,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      (item['title'] ?? item['name'] ?? item['caption'] ?? 'إعلان').toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      const Icon(Icons.visibility_rounded, size: 12, color: Colors.white38),
                      const SizedBox(width: 3),
                      Text(
                        '${item['views_count'] ?? item['views'] ?? 0}',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.forum_rounded, size: 12, color: Colors.white38),
                      const SizedBox(width: 3),
                      Text(
                        '${item['leads_count'] ?? item['leads'] ?? 0}',
                        style: const TextStyle(color: AppColors.roadikYellow, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _empty() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Center(
      child: Text(
        AppStrings.noDataAvailable.tr(context),
        style: TextStyle(color: AppColors.of(context).textSecondary),
      ),
    ),
  );
}
