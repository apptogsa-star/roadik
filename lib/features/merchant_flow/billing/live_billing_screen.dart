import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/injection_container.dart';

import 'billing_api.dart';
import 'billing_checkout_flow.dart';
import 'billing_hosted_checkout_screen.dart';
import 'billing_manual_pay_screen.dart';


enum LiveBillingTab { subscription, plans, payments, reelBoost }

class LiveBillingScreen extends StatefulWidget {
  const LiveBillingScreen({
    super.key,
    this.api,
    this.initialTab = LiveBillingTab.subscription,
    this.reelId,
    this.initialPlanSlug,
    this.embedded = false,
    this.onLaunchWebUrl,
  });
  final BillingApi? api;
  final LiveBillingTab initialTab;
  final String? reelId;
  final String? initialPlanSlug;
  final bool embedded;
  final Future<bool> Function(Uri uri)? onLaunchWebUrl;

  @override
  State<LiveBillingScreen> createState() => _LiveBillingScreenState();
}

class _LiveBillingScreenState extends State<LiveBillingScreen> {
  late final BillingApi _api =
      widget.api ?? BillingApi(apiClient: sl<ApiClient>());
  late final BillingCheckoutFlow _flow = BillingCheckoutFlow(_api);
  bool get _checkoutEnabled =>
      AppBootstrapService.instance.isInAppBillingCheckoutEnabled;

  late LiveBillingTab _tab = _resolveInitialTab();

  LiveBillingTab _resolveInitialTab() {
    if (!_checkoutEnabled &&
        (widget.initialTab == LiveBillingTab.plans ||
            widget.initialTab == LiveBillingTab.reelBoost)) {
      return LiveBillingTab.subscription;
    }
    if (widget.initialTab == LiveBillingTab.reelBoost &&
        widget.reelId == null) {
      return _checkoutEnabled
          ? LiveBillingTab.plans
          : LiveBillingTab.subscription;
    }
    return widget.initialTab;
  }
  BillingCatalog? _catalog;
  BillingSubscription? _subscription;
  BillingPaymentPage? _payments;
  BillingBoostOffers? _boostOffers;
  bool _loading = true;
  bool _working = false;
  bool _handledInitialPlan = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  Widget build(BuildContext context) => _buildBillingPage();

  Future<void> _load({bool next = false}) async {
    if (!mounted || _working) return;
    if (!AppPreferences().isLoggedIn && widget.api == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      switch (_tab) {
        case LiveBillingTab.plans:
          _catalog = await _api.getPlans();
        case LiveBillingTab.subscription:
          _subscription = await _api.getSubscription();
        case LiveBillingTab.payments:
          final page = await _api.getPayments(
            page: next ? (_payments?.page ?? 0) + 1 : 1,
          );
          _payments = next && _payments != null
              ? BillingPaymentPage(
                  items: [..._payments!.items, ...page.items],
                  page: page.page,
                  hasMore: page.hasMore,
                )
              : page;
        case LiveBillingTab.reelBoost:
          _boostOffers = await _api.getReelBoostPlans(widget.reelId!);
      }
      if (mounted) {
        setState(() => _loading = false);
        _maybeStartInitialPlanCheckout();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _errorText(error);
        });
      }
    }
  }

  String _errorText(Object error) {
    if (error is DioException) {
      return ApiResponseParser.exceptionFromDio(error).message;
    }
    if (error is ApiException) {
      final hint = (mounted && error.upgradeHint && _checkoutEnabled)
          ? '\n${AppStringsCatalog07.viewPlans.tr(context)}'
          : '';
      return '${error.message}$hint';
    }
    if (error is FormatException) return error.message;
    if (error is StateError) return error.message;
    if (mounted) {
      try {
        return AppStringsCatalog08.unableLoadBilling.tr(context);
      } catch (_) {}
    }
    return 'تعذر تحميل بيانات الفوترة';
  }

  Future<void> _openWebBilling(Uri? webUri) async {
    if (webUri == null) return;
    if (widget.onLaunchWebUrl != null) {
      await widget.onLaunchWebUrl!(webUri);
      return;
    }
    try {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  void _maybeStartInitialPlanCheckout() {
    if (!_checkoutEnabled) return;
    final targetSlug = widget.initialPlanSlug?.trim().toLowerCase();
    final catalog = _catalog;
    if (_handledInitialPlan ||
        targetSlug == null ||
        targetSlug.isEmpty ||
        catalog == null ||
        _tab != LiveBillingTab.plans) {
      return;
    }
    _handledInitialPlan = true;
    if (catalog.billing.isWebMode()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _openWebBilling(catalog.billing.payWebUri);
      });
      return;
    }
    if (!catalog.billing.isAppMode()) return;
    for (final section in catalog.sections) {
      for (final plan in section.plans) {
        if (plan.slug.trim().toLowerCase() == targetSlug &&
            plan.productType != 'listing_boost') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _checkout(
              () => _api.startPlanCheckout(
                plan.slug,
                billingEnabled: catalog.enabled,
              ),
              testMode: catalog.testMode,
            );
          });
          return;
        }
      }
    }
  }

  void _select(LiveBillingTab tab) {
    if (!_checkoutEnabled &&
        (tab == LiveBillingTab.plans || tab == LiveBillingTab.reelBoost)) {
      return;
    }
    if (_tab == tab || _working) return;
    setState(() {
      _tab = tab;
      _notice = null;
    });
    _load();
  }

  Future<void> _checkout(
    Future<BillingCheckout> Function() start, {
    required bool testMode,
  }) async {
    if (!_checkoutEnabled || _working) return;
    setState(() {
      _working = true;
      _notice = null;
    });
    try {
      final checkout = await start();
      final immediate = await _flow.handleCheckout(
        checkout,
        testMode: testMode,
      );
      BillingCheckoutOutcome? outcome = immediate;
      if (!immediate.activated && mounted) {
        if (checkout.isManual && checkout.paymentId != null) {
          outcome = await Navigator.of(context).push<BillingCheckoutOutcome>(
            MaterialPageRoute(
              builder: (_) => BillingManualPayScreen(
                paymentId: checkout.paymentId!,
                api: _api,
                initialAmountFormatted: checkout.amountFormatted,
              ),
            ),
          );
        } else if (!checkout.isManual && checkout.url != null) {
          outcome = await Navigator.of(context).push<BillingCheckoutOutcome>(
            MaterialPageRoute(
              builder: (_) => BillingHostedCheckoutScreen(
                checkoutUrl: checkout.url!,
                flow: _flow,
              ),
            ),
          );
        }
      }
      if (!mounted) return;
      setState(() {
        if (outcome?.activated == true) {
          if (outcome!.subscription != null) {
            _subscription = outcome.subscription;
          }
          _notice = outcome.message.isNotEmpty
              ? outcome.message
              : AppStringsCatalog08.subscriptionUpdated.tr(context);
        } else {
          _notice = outcome?.message.isNotEmpty == true
              ? outcome!.message
              : AppStringsCatalog08.paymentPendingRefresh.tr(context);
        }
      });
    } catch (error) {
      if (mounted) setState(() => _notice = _errorText(error));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _resumeManualPayment(BillingPayment payment) async {
    if (!_checkoutEnabled) return;
    final paymentId = payment.id;
    if (paymentId == null || _working) return;
    final outcome = await Navigator.of(context).push<BillingCheckoutOutcome>(
      MaterialPageRoute(
        builder: (_) => BillingManualPayScreen(
          paymentId: paymentId,
          api: _api,
          initialAmountFormatted: payment.amountLabel,
        ),
      ),
    );
    if (!mounted) return;
    if (outcome?.activated == true) {
      setState(() {
        if (outcome!.subscription != null) {
          _subscription = outcome.subscription;
        }
        _notice = outcome.message.isNotEmpty
            ? outcome.message
            : AppStringsCatalog08.subscriptionUpdated.tr(context);
      });
    }
    await _load();
  }

  Widget _errorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.of(context).textSecondary),
          ),
          const SizedBox(height: 12),
          TextButton(
            key: const ValueKey('billing-retry'),
            onPressed: _load,
            child: Text(AppStringsCatalog04.retry.tr(context)),
          ),
        ],
      ),
    ),
  );

  Widget _detailCard(String title, List<String> lines) {
    final c = AppColors.of(context);
    return _surface(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: c.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          for (final line in lines)
            if (line.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(line, style: TextStyle(color: c.textSecondary)),
            ],
        ],
      ),
    );
  }

  Widget _surface(Widget child) {
    final c = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.isDark ? AppColors.roadikCardDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: c.isDark ? null : Border.all(color: c.border),
      ),
      child: child,
    );
  }

  List<String> _pairs(Map<String, dynamic> data) => data.entries
      .where(
        (entry) =>
            entry.value != null && entry.value is! Map && entry.value is! List,
      )
      .map((entry) => '${entry.key.replaceAll('_', ' ')}: ${entry.value}')
      .toList();

  // ─── Merged from live_billing_page.part.dart ───

  Widget _buildBillingPage() {
    final hasContent = switch (_tab) {
      LiveBillingTab.plans => _catalog != null,
      LiveBillingTab.subscription => _subscription != null,
      LiveBillingTab.payments => _payments != null,
      LiveBillingTab.reelBoost => _boostOffers != null,
    };
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: MainAppbar(
        title: _checkoutEnabled
            ? AppStringsCatalog07.plansTitle.tr(context)
            : AppStringsCatalog07.planAndLimits.tr(context),
        backBtn: !widget.embedded && Navigator.canPop(context),
        onBack: () {
          final nav = Navigator.of(context);
          if (nav.canPop()) {
            nav.pop();
          }
        },
        showBottomBorder: true,
      ),
      body: !AppPreferences().isLoggedIn && widget.api == null
          ? RoadikGuestPlaceholder(
              icon: Icons.credit_card_rounded,
              title: _checkoutEnabled
                  ? AppStringsCatalog07.plansTitle.tr(context)
                  : AppStringsCatalog07.planAndLimits.tr(context),
              message: AppStringsCatalog10.guestBillingNotice.tr(context),
              onLoggedIn: _load,
            )
          : Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _tabButton(
                        LiveBillingTab.subscription,
                        AppStringsCatalog08.subscription.tr(context),
                      ),
                      if (_checkoutEnabled)
                        _tabButton(
                          LiveBillingTab.plans,
                          AppStringsCatalog08.plans.tr(context),
                        ),
                      _tabButton(
                        LiveBillingTab.payments,
                        AppStringsCatalog08.payments.tr(context),
                      ),
                      if (_checkoutEnabled && widget.reelId != null)
                        _tabButton(
                          LiveBillingTab.reelBoost,
                          AppStringsCatalog08.reelBoost.tr(context),
                        ),
                    ],
                  ),
                ),
                if (_notice != null)
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.fromLTRB(16, 4, 16, 0),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.isDark
                          ? AppColors.roadikCardDark
                          : colors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(12),
                      border: colors.isDark
                          ? null
                          : Border.all(color: colors.border),
                    ),
                    child: Text(
                      _notice!,
                      style: TextStyle(color: colors.textPrimary),
                    ),
                  ),
                Expanded(
                  child: _loading && !hasContent
                      ? _buildShimmerLoading()
                      : _error != null && !hasContent
                      ? _errorView()
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView(
                            padding: EdgeInsets.fromLTRB(16, 12, 16, 28),
                            children: [
                              if (_error != null) _errorView(),
                              switch (_tab) {
                                LiveBillingTab.subscription =>
                                  _subscriptionView(),
                                LiveBillingTab.plans => _plans(),
                                LiveBillingTab.payments => _paymentsView(),
                                LiveBillingTab.reelBoost => _boostView(),
                              },
                              if (_loading)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  child: Shimmer.fromColors(
                                    baseColor: colors.isDark
                                        ? const Color(0xFF141720)
                                        : const Color(0xFFE5E7EB),
                                    highlightColor: colors.isDark
                                        ? const Color(0xFF262C3A)
                                        : const Color(0xFFF3F4F6),
                                    child: Container(
                                      height: 72,
                                      decoration: BoxDecoration(
                                        color: colors.isDark
                                            ? Colors.black
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _tabButton(LiveBillingTab tab, String label) {
    final isSelected = _tab == tab;
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8),
      child: GestureDetector(
        onTap: () => _select(tab),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? activeCol
                : (c.isDark ? const Color(0xFF141720) : const Color(0xFFF1F3F5)),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? activeCol
                  : (c.isDark ? const Color(0xFF262C3A) : const Color(0xFFE2E4E8)),
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? (c.isDark ? Colors.black : Colors.white)
                  : (c.isDark ? Colors.white70 : Colors.black87),
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Merged from live_billing_plans.part.dart ───

  Widget _plans() {
    final catalog = _catalog;
    if (catalog == null) return const SizedBox.shrink();
    if (!catalog.enabled) {
      return _EmptyBilling(AppStringsCatalog08.billingUnavailable.tr(context));
    }
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final headline = (catalog.accountContext['headline'] ?? '')
        .toString()
        .trim();
    final subline = (catalog.accountContext['subline'] ?? '').toString().trim();
    final accountLabel = (catalog.accountContext['account_label'] ?? '')
        .toString()
        .trim();
    final hasAnyPlans =
        catalog.sections.isNotEmpty &&
        catalog.sections.any((section) => section.plans.isNotEmpty);
    if (!hasAnyPlans) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (headline.isNotEmpty || subline.isNotEmpty)
            _plansContextCard(
              headline: headline.isNotEmpty
                  ? headline
                  : (catalog.isCommercial
                        ? AppStringsCatalog08.plansForBusiness
                        : AppStringsCatalog08.plansForAccount)
                      .tr(context),
              subline: subline,
              accountLabel: accountLabel,
            ),
          _EmptyBilling(
            isAr
                ? 'لا توجد باقات ترقية متاحة حالياً لنوع نشاطك التجاري. يمكنك متابعة تفاصيل باقتك الحالية من تبويب الاشتراك.'
                : 'No upgrade plans are currently listed for your business type. You can review your active plan from the Subscription tab.',
            title: AppStringsCatalog08.noPlansAvailable.tr(context),
            icon: Icons.workspace_premium_outlined,
            actionLabel: isAr ? 'عرض الاشتراك الحالي' : 'View Current Subscription',
            onAction: () => _select(LiveBillingTab.subscription),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          headline.isNotEmpty
              ? headline
              : (catalog.isCommercial
                    ? AppStringsCatalog08.plansForBusiness
                    : AppStringsCatalog08.plansForAccount)
                  .tr(context),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.of(context).textPrimary,
          ),
        ),
        if (subline.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subline,
            style: TextStyle(
              color: AppColors.of(context).textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
        const SizedBox(height: 16),
        for (final section in catalog.sections) ...[
          if (section.plans.isNotEmpty) ...[
            Text(
              section.title,
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.roadikYellow
                    : AppColors.roadikRed,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            for (final plan in section.plans)
              _planCard(
                plan,
                current:
                    plan.id != null &&
                    plan.id == catalog.currentSubscriptionPlanId,
                isWebMode: catalog.billing.isWebMode(),
                onBuy: plan.productType == 'listing_boost'
                    ? null
                    : catalog.billing.isWebMode()
                    ? (catalog.billing.payWebUri == null
                          ? null
                          : () => _openWebBilling(catalog.billing.payWebUri))
                    : catalog.billing.isAppMode()
                    ? () => _checkout(
                        () => _api.startPlanCheckout(
                          plan.slug,
                          billingEnabled: catalog.enabled,
                        ),
                        testMode: catalog.testMode,
                      )
                    : null,
              ),
            const SizedBox(height: 18),
          ],
        ],
        if (catalog.activeAccountBoost.isNotEmpty)
          _detailCard(
            AppStringsCatalog08.activeAccountBoost.tr(context),
            _pairs(catalog.activeAccountBoost),
          ),
      ],
    );
  }

  Widget _planCard(
    BillingPlan plan, {
    required bool current,
    bool isWebMode = false,
    VoidCallback? onBuy,
  }) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final activeCol = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14171E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: current
              ? activeCol
              : (isDark ? const Color(0xFF262C3A) : Colors.grey.shade200),
          width: current ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plan.name,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                if (current)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: activeCol.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: activeCol,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 13,
                          color: activeCol,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppStringsCatalog08.current.tr(context),
                          style: TextStyle(
                            color: activeCol,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (plan.priceLabel.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                plan.priceLabel,
                style: TextStyle(
                  color: activeCol,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  letterSpacing: 0.5,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Divider(
              color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
              height: 1,
            ),
            const SizedBox(height: 12),
            for (final feature in plan.features) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2, right: 8),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: activeCol,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        feature,
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (onBuy != null && !current) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton(
                  key: ValueKey('billing-buy-${plan.slug}'),
                  onPressed: _working ? null : onBuy,
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _working
                        ? AppStringsCatalog08.startingCheckout.tr(context)
                        : isWebMode
                        ? (isAr ? 'أكمل من الموقع' : 'Complete on website')
                        : AppStringsCatalog08.choosePlan.tr(context),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ─── Merged from live_billing_subscription.part.dart ───

  Widget _subscriptionView() {
    final subscription = _subscription;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    if (subscription == null) {
      return _EmptyBilling(
        _checkoutEnabled
            ? (isAr
                  ? 'لا توجد بيانات اشتراك نشطة لحسابك حالياً. يمكنك استعراض الخطط واختيار الباقة المناسبة.'
                  : 'No active subscription found for your account. You can view and choose from available plans.')
            : (isAr
                  ? 'لا توجد بيانات اشتراك نشطة لحسابك حالياً.'
                  : 'No active subscription found for your account.'),
        title: isAr ? 'لا يوجد اشتراك نشط' : 'No Active Subscription',
        icon: Icons.card_membership_rounded,
        actionLabel: _checkoutEnabled
            ? (isAr ? 'عرض الخطط المتاحة' : 'View Available Plans')
            : null,
        onAction: _checkoutEnabled ? () => _select(LiveBillingTab.plans) : null,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Header (الخطة والحدود)
        Text(
          isAr ? 'الخطة والحدود' : 'Plan & Limits',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Text(
          isAr
              ? 'باقات اشتراك لإعلانات المخزون وظهور المعرض.'
              : 'Subscription plans for inventory listings and showroom visibility.',
          style: TextStyle(
            color: isDark ? Colors.white54 : Colors.black54,
            fontSize: 12,
          ),
        ),
        SizedBox(height: 14),

        // 2. كارد مساحات التعزيز (Listing Boost Slots - Web Parity)
        _buildBoostSlotsCard(subscription.boostSlots, isDark, isAr),
        SizedBox(height: 14),

        // 3. كارد الخطة الحالية / الاشتراك (Current Plan - Web Parity)
        _buildCurrentPlanCard(subscription, isDark, isAr),
        SizedBox(height: 14),

        // 4. كروت الاستهلاك والحدود (Usage Metrics Grid - Web Parity)
        _buildUsageMetricsGrid(subscription, isDark, isAr),
        SizedBox(height: 20),

        // 5. Action Buttons (أزرار الإجراءات السفلية)
        _buildBottomActions(isAr),
      ],
    );
  }

  Widget _buildBoostSlotsCard(
    Map<String, dynamic> slots,
    bool isDark,
    bool isAr,
  ) {
    final used = int.tryParse(slots['used']?.toString() ?? '') ?? 0;
    final limit =
        int.tryParse(
          slots['limit']?.toString() ?? slots['total']?.toString() ?? '',
        ) ??
        3;
    final remaining =
        int.tryParse(slots['remaining']?.toString() ?? '') ??
        (limit - used).clamp(0, limit);
    final ratio = limit > 0 ? (used / limit).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.roadikYellow : AppColors.roadikRed).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.rocket_launch_rounded,
                    size: 18,
                    color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStringsCatalog08.listingBoostSlots.tr(context),
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      isAr ? 'مساحات الترويج' : 'Promotion Slots',
                      style: TextStyle(
                        color: isDark ? Colors.white38 : Colors.black45,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.myReels),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                  side: BorderSide(
                    color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                    width: 1,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  isAr ? 'إعلاناتي' : 'My Listings',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            isAr
                ? '$used من $limit إعلانات مُعزَّزة · بقيت $remaining مساحة'
                : '$used of $limit boosted listings · $remaining remaining',
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black87,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: isDark
                  ? const Color(0xFF262C3A)
                  : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(
                isDark ? AppColors.roadikYellow : AppColors.roadikRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Merged from live_billing_current_plan.part.dart ───

  Widget _buildCurrentPlanCard(
    BillingSubscription subscription,
    bool isDark,
    bool isAr,
  ) {
    final effectivePlan = subscription.effectivePlan;
    final planName = _label(
      effectivePlan,
      fallback: isAr ? 'باقة الأعمال المضمّنة' : 'Included Business Plan',
    );
    final renewsAt =
        subscription.activeSubscription['renewal_date'] ??
        subscription.activeSubscription['renews_at'] ??
        effectivePlan?['renewal_date'] ??
        effectivePlan?['renews_at'];

    final features = <String>[];
    if (subscription.planFeatures != null) {
      features.addAll(_valueLines(subscription.planFeatures));
    } else {
      features.addAll([
        isAr ? 'لوحة تحكم متقدمة للأعمال' : 'Advanced Business Dashboard',
        isAr ? 'إعلانات نشطة غير محدودة' : 'Unlimited Active Listings',
        isAr ? 'حتى 10 صورة لكل إعلان' : 'Up to 10 photos per listing',
        isAr ? 'عرض الإحصاءات على إعلاناتك' : 'View analytics on listings',
      ]);
    }

    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  planName,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Wrap(
                spacing: 6,
                children: [
                  if (subscription.onIncludedPlan)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        AppStringsCatalog07.includedPlan.tr(context),
                        style: TextStyle(
                          color: const Color(0xFF22C55E),
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (isDark ? AppColors.roadikYellow : AppColors.roadikRed).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isAr ? 'مجاني للأبد' : 'Free Forever',
                      style: TextStyle(
                        color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),

          // Explanation Notice Box (Web Parity)
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0C0E14) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? const Color(0xFF1E2330) : Colors.grey.shade200,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isAr
                        ? 'تأتي هذه الحدود مع حسابك. تاريخ التجديد يعيد فقط ضبط ساعة الدورة — ولا يمنحك فتحات إعلانات جديدة. ألغِ نشر إعلان لتحرير فتحة.'
                        : 'These limits come with your account. The renewal date resets the cycle clock and does not grant new listing slots. Unpublish a listing to free up a slot.',
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.black54,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (renewsAt != null) ...[
            SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.event_repeat_rounded,
                  size: 13,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
                SizedBox(width: 6),
                Text(
                  isAr ? 'يتجدد في $renewsAt' : 'Renews on $renewsAt',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black54,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 14),
          Divider(
            color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
            height: 1,
          ),
          SizedBox(height: 14),

          // Features with green checkmarks
          for (final feature in features) ...[
            Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: const Color(0xFF22C55E),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black87,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Merged from live_billing_usage.part.dart ───

  Widget _buildUsageMetricsGrid(
    BillingSubscription subscription,
    bool isDark,
    bool isAr,
  ) {
    final usage = subscription.usage;
    final activeListings = usage['active_listings'] ?? '1';
    final photosPerListing = usage['photos_per_listing'] ?? '10';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF141720) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF262C3A)
                        : Colors.grey.shade200,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'الإعلانات النشطة' : 'Active Listings',
                      style: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '$activeListings / ${isAr ? 'غير محدود' : 'Unlimited'}',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF141720) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF262C3A)
                        : Colors.grey.shade200,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'الصور لكل إعلان' : 'Photos per listing',
                      style: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '$photosPerListing',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),

        // Badges: شارة التوثيق و لوحة تحكم متقدمة
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_rounded,
                    size: 14,
                    color: const Color(0xFFA78BFA),
                  ),
                  SizedBox(width: 5),
                  Text(
                    isAr ? 'شارة التوثيق' : 'Verified Badge',
                    style: TextStyle(
                      color: const Color(0xFFA78BFA),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.dashboard_customize_outlined,
                    size: 14,
                    color: const Color(0xFF38BDF8),
                  ),
                  SizedBox(width: 5),
                  Text(
                    isAr ? 'لوحة تحكم متقدمة' : 'Advanced Dashboard',
                    style: TextStyle(
                      color: const Color(0xFF38BDF8),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomActions(bool isAr) {
    return Column(
      children: [
        if (_checkoutEnabled) ...[
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roadikRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.star_rounded, size: 20),
              label: Text(
                isAr ? 'عرض الخطط' : 'View Plans',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              onPressed: () => _select(LiveBillingTab.plans),
            ),
          ),
          SizedBox(height: 10),
        ],
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: const BorderSide(color: Color(0xFF262C3A)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            icon: const Icon(Icons.receipt_long_rounded, size: 16),
            label: Text(
              isAr ? 'سجل المدفوعات' : 'Payment History',
              style: const TextStyle(fontSize: 12),
            ),
            onPressed: () => _select(LiveBillingTab.payments),
          ),
        ),
      ],
    );
  }

  // ─── Merged from live_billing_payments.part.dart ───

  Widget _paymentsView() {
    final payments = _payments;
    if (payments == null) return const SizedBox.shrink();
    if (payments.items.isEmpty) {
      return _EmptyBilling(AppStringsCatalog08.noPayments.tr(context));
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final payment in payments.items)
          Container(
            margin: EdgeInsets.only(bottom: 12),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF141720) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _label(payment.plan, fallback: payment.purchaseType),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    () {
                      final statusLower = payment.status.toLowerCase();
                      final reviewLower = (payment.reviewStatus ?? '')
                          .toLowerCase();
                      final isPaid =
                          statusLower == 'paid' || statusLower == 'completed';
                      final isRejectedOrFailed =
                          statusLower == 'failed' || reviewLower == 'rejected';
                      final badgeColor = isPaid
                          ? const Color(0xFF22C55E)
                          : isRejectedOrFailed
                          ? AppColors.roadikRed
                          : AppColors.secondary;
                      final badgeText =
                          (payment.reviewStatusLabel?.isNotEmpty ?? false)
                          ? payment.reviewStatusLabel!
                          : payment.status;
                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            color: badgeColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }(),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  payment.amountLabel,
                  style: TextStyle(
                    color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                if (payment.reel != null || payment.date != null) ...[
                  SizedBox(height: 8),
                  Row(
                    children: [
                      if (payment.reel != null) ...[
                        Icon(
                          Icons.movie_outlined,
                          size: 13,
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _label(
                              payment.reel!,
                              fallback: AppStringsCatalog01.reels.tr(context),
                            ),
                            style: TextStyle(
                              color: isDark ? Colors.white54 : Colors.black54,
                              fontSize: 11.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      if (payment.date != null) ...[
                        Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: isDark ? Colors.white38 : Colors.black45,
                        ),
                        SizedBox(width: 4),
                        Text(
                          payment.date!,
                          style: TextStyle(
                            color: isDark ? Colors.white38 : Colors.black45,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                if (_checkoutEnabled &&
                    !AppBootstrapService.instance.isWebBillingMode &&
                    payment.canResumeManualPay) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: ValueKey('billing-resume-manual-${payment.id}'),
                      onPressed: () => _resumeManualPayment(payment),
                      icon: Icon(
                        payment.reviewStatus?.toLowerCase() == 'under_review'
                            ? Icons.schedule_rounded
                            : Icons.payments_outlined,
                        size: 16,
                      ),
                      label: Text(
                        payment.reviewStatus?.toLowerCase() == 'under_review'
                            ? (isAr ? 'متابعة المراجعة' : 'View review status')
                            : (isAr ? 'إكمال الدفع' : 'Continue payment'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed,
                        side: BorderSide(
                          color:
                              (isDark
                                      ? AppColors.roadikYellow
                                      : AppColors.roadikRed)
                                  .withValues(alpha: 0.45),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (payments.hasMore)
          TextButton(
            onPressed: _loading ? null : () => _load(next: true),
            child: Text(AppStringsCatalog08.morePayments.tr(context)),
          ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF141720) : const Color(0xFFE5E7EB),
      highlightColor:
          isDark ? const Color(0xFF262C3A) : const Color(0xFFF3F4F6),
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: isDark ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          SizedBox(height: 14),
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: isDark ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          SizedBox(height: 14),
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
              SizedBox(width: 12),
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
        ],
      ),
    );
  }

  // ─── Merged from live_billing_boost.part.dart ───

  Widget _plansContextCard({
    required String headline,
    required String subline,
    required String accountLabel,
  }) {
    final c = AppColors.of(context);
    final accent = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: c.isDark ? const Color(0xFF262C3A) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (accountLabel.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.storefront_outlined, size: 15, color: accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    accountLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text(
            headline,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subline.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subline,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _boostHeaderCard(BillingBoostOffers offers) {
    final c = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final reelTitle = (offers.reel['title'] ?? '').toString().trim();
    final remaining = offers.slots['remaining'];
    final maxSlots = offers.slots['max'];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: c.isDark ? const Color(0xFF262C3A) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.rocket_launch_outlined, size: 18, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  reelTitle.isNotEmpty
                      ? reelTitle
                      : (isAr ? 'تعزيز الإعلان' : 'Boost Listing'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isAr
                ? 'ظهور إعلاني إضافي لهذا الإعلان فقط في البحث والاستكشاف.'
                : 'Extra ad visibility for this listing only in search and explore.',
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 13,
              height: 1.45,
            ),
          ),
          if (remaining != null && maxSlots != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: c.isDark
                    ? const Color(0xFF1E2330)
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isAr
                    ? 'فتحات التعزيز المتاحة: $remaining من $maxSlots'
                    : 'Available boost slots: $remaining of $maxSlots',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _boostView() {
    final offers = _boostOffers;
    if (offers == null) return const SizedBox.shrink();
    if (!offers.enabled) {
      return _EmptyBilling(AppStringsCatalog08.billingUnavailable.tr(context));
    }
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final canBuy = offers.canPurchase && offers.slots['at_limit'] != true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _boostHeaderCard(offers),
        if (!canBuy)
          _detailCard(AppStringsCatalog08.boostUnavailable.tr(context), [
            if (offers.message.isNotEmpty) offers.message,
            if (offers.slots['at_limit'] == true)
              AppStringsCatalog08.boostSlotsFull.tr(context),
          ]),
        if (canBuy && offers.plans.isEmpty)
          _EmptyBilling(
            isAr
                ? 'لا توجد باقات تعزيز متاحة لكل إعلان لنوع نشاطك التجاري حالياً. لا يزال بإمكانك تشغيل حملات على مستوى الحساب من الخطط والأسعار.'
                : 'No per-listing boost packages are currently available for your business type. You can still run account-level campaigns from Plans & Pricing.',
            title: isAr
                ? 'لا توجد باقات تعزيز لهذا الإعلان'
                : 'No boost plans for this listing',
            icon: Icons.rocket_launch_outlined,
            actionLabel: isAr ? 'عرض الخطط والأسعار' : 'View Plans & Pricing',
            onAction: () => _select(LiveBillingTab.plans),
          ),
        if (canBuy && offers.plans.isNotEmpty) ...[
          for (final plan in offers.plans)
            _planCard(
              plan,
              current: false,
              isWebMode: offers.billing.isWebMode(),
              onBuy: offers.billing.isWebMode()
                  ? (offers.billing.payWebUri == null
                        ? null
                        : () => _openWebBilling(offers.billing.payWebUri))
                  : offers.billing.isAppMode()
                  ? () => _checkout(
                      () => _api.startReelBoostCheckout(
                        widget.reelId!,
                        plan.slug,
                        offers: offers,
                      ),
                      testMode: offers.testMode,
                    )
                  : null,
            ),
        ],
      ],
    );
  }

  String _label(Map<String, dynamic>? data, {required String fallback}) {
    if (data == null) return fallback;
    return (data['name'] ?? data['title'] ?? data['label'] ?? fallback)
        .toString();
  }

  List<String> _valueLines(dynamic data) {
    if (data is Map) return _pairs(Map<String, dynamic>.from(data));
    if (data is List) return data.map((item) => item.toString()).toList();
    return [data.toString()];
  }
}

class _EmptyBilling extends StatelessWidget {
  const _EmptyBilling(
    this.message, {
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E2330) : const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? const Color(0xFF2E3648) : const Color(0xFFE2E8F0),
                  width: 1.5,
                ),
              ),
              child: Icon(
                icon ?? Icons.inbox_outlined,
                size: 28,
                color: isDark ? Colors.white54 : Colors.black45,
              ),
            ),
            const SizedBox(height: 16),
            if (title != null) ...[
              Text(
                title!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white60 : Colors.black54,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.roadikRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  actionLabel!,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}