import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/home_shimmer_widget.dart';
import 'package:roadik/core/widgets/section_header.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';
import 'package:roadik/features/home/presentation/widgets/banners.dart';
import 'package:roadik/features/home/presentation/widgets/emergency_quick_dial_sheet.dart';
import 'package:roadik/features/home/presentation/widgets/explore_car_brands_section.dart';
import 'package:roadik/features/home/presentation/widgets/header.dart';
import 'package:roadik/features/chat/presentation/chat_badge_coordinator.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/home/presentation/widgets/home_dynamic_section.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_categories_grid.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_reels_horizontal_feed.dart';
import 'package:roadik/features/products/presentation/widgets/products_horizontal_list.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatefulWidget {
  final bool isActive;

  const HomeScreen({super.key, this.isActive = true});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin, RouteAware {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  String? _lastLocaleCode;
  bool _pendingLocaleRefresh = false;
  bool _checkedHomeLocation = false;
  ModalRoute<dynamic>? _observedRoute;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<HomeCubit>();
      if (cubit.state.categories.isEmpty || _isVisibleHome) {
        _initializeHome();
      }
      context.read<ProfileCubit>().loadProfile();
      NotificationBadgeCoordinator.instance.refresh();
      ChatBadgeCoordinator.instance.refresh();
    });

    _scrollController.addListener(_onLoading);
  }

  bool get _isVisibleHome {
    final route = ModalRoute.of(context);
    return (route == null || route.isCurrent) && widget.isActive;
  }

  Future<void> _initializeHome() {
    final visible = _isVisibleHome;
    if (visible) _checkedHomeLocation = true;
    return context.read<HomeCubit>().initializeHome(
      requestLocationPermission: visible,
    );
  }

  void _reloadHomeData() {
    _pendingLocaleRefresh = false;
    _initializeHome();
    try {
      context.read<ProfileCubit>().loadProfile();
    } catch (_) {}
    NotificationBadgeCoordinator.instance.refresh();
    ChatBadgeCoordinator.instance.refresh();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _observedRoute) {
      if (_observedRoute != null) {
        AppNavigator.routeObserver.unsubscribe(this);
      }
      _observedRoute = route;
      if (route != null) {
        AppNavigator.routeObserver.subscribe(this, route);
      }
    }

    final localeCode = Localizations.localeOf(context).languageCode;
    final cubit = context.read<HomeCubit>();
    final localeChanged =
        (_lastLocaleCode != null && _lastLocaleCode != localeCode) ||
        (cubit.loadedLocaleCode != null && cubit.loadedLocaleCode != localeCode);
    _lastLocaleCode = localeCode;

    if (localeChanged) {
      _pendingLocaleRefresh = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<HomeCubit>().invalidateForLocaleChange();
        if (_isVisibleHome) {
          _reloadHomeData();
        }
      });
    } else if (_pendingLocaleRefresh && _isVisibleHome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pendingLocaleRefresh && _isVisibleHome) {
          _reloadHomeData();
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive &&
        !oldWidget.isActive &&
        (_pendingLocaleRefresh || !_checkedHomeLocation)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _isVisibleHome &&
            (_pendingLocaleRefresh || !_checkedHomeLocation)) {
          _reloadHomeData();
        }
      });
    }
  }

  @override
  void didPopNext() {
    if (!mounted) return;
    final localeCode = Localizations.localeOf(context).languageCode;
    final cubit = context.read<HomeCubit>();
    if (!_checkedHomeLocation ||
        _pendingLocaleRefresh ||
        (cubit.loadedLocaleCode != null &&
            cubit.loadedLocaleCode != localeCode)) {
      _reloadHomeData();
    }
  }

  void _onLoading() {
    if (context.read<HomeCubit>().state.homePayload != null) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 200) {
      context.read<HomeCubit>().getProducts();
    }
  }

  Future<void> _onRefresh() async {
    NotificationBadgeCoordinator.instance.refresh();
    ChatBadgeCoordinator.instance.refresh();
    await _initializeHome();
  }

  @override
  void dispose() {
    AppNavigator.routeObserver.unsubscribe(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return Scaffold(
      key: _scaffoldKey,
      drawer: const RoadikDrawer(),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                controller: _scrollController,
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: HomeHeroHeaderDelegate(
                      onOpenDrawer: () =>
                          _scaffoldKey.currentState?.openDrawer(),
                    ),
                  ),
                  BlocBuilder<HomeCubit, HomeState>(
                    builder: (context, state) =>
                        state.homePayload != null && state.homeError != null
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.all(12.r),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      state.homeError!,
                                      style: TextStyle(
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _onRefresh,
                                    child: Text(
                                      AppStringsCatalog04.retry.tr(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SliverToBoxAdapter(child: SizedBox.shrink()),
                  ),
                  BlocBuilder<HomeCubit, HomeState>(
                    builder: (context, state) {
                      if (_shouldShowInitialShimmer(state)) {
                        return const SliverToBoxAdapter(
                          child: HomeShimmerWidget(),
                        );
                      }

                      final sections = state.homePayload?.sections ?? const [];
                      if (state.homePayload != null && sections.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(28.r),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.explore_outlined,
                                    size: 42.r,
                                    color: Colors.grey,
                                  ),
                                  AppSizes.h(12),
                                  Text(
                                    AppStringsCatalog07.noSectionsToDisplay.tr(
                                      context,
                                    ),
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      if (state.homePayload != null) {
                        return SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            return HomeDynamicSection(
                              section: sections[index],
                              contract: state.homePayload?.contract,
                            );
                          }, childCount: sections.length),
                        );
                      }

                      return SliverList(
                        delegate: SliverChildListDelegate([
                          if (state.homeError != null)
                            Padding(
                              padding: EdgeInsets.all(16.r),
                              child: Column(
                                children: [
                                  Text(
                                    state.homeError!,
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _onRefresh,
                                    child: Text(
                                      AppStringsCatalog04.retry.tr(context),
                                    ),
                                  ),
                                  Text(
                                    AppStringsCatalog02.demoDataNotice.tr(
                                      context,
                                    ),
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          // 1. Official Roadik 6 Categories Grid
                          const RoadikCategoriesGrid(),
                          AppSizes.h(16),

                          // 2. Official "استكشف عربيتك" Brand Logos (Horizontal Scroll)
                          const ExploreCarBrandsSection(),
                          AppSizes.h(6),

                          // 3. Official "أحدث الريلز"
                          const RoadikReelsHorizontalFeed(),
                          AppSizes.h(16),

                          // 4. Promo Banner Slider (Underneath, single slider with images)
                          HomePageBanners(banners: state.banners.data),
                          AppSizes.h(16),

                          // 5. Fallback Featured Products / Marketplace Items
                          if (state.featuredProducts.isNotEmpty) ...[
                            SectionHeader(
                              title: AppStringsCatalog05.latestProducts.tr(
                                context,
                              ),
                              actionLabel: AppStringsCatalog01.all.tr(context),
                              onActionPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.categoryScreen,
                                  arguments: {
                                    'initialExploreFocus': 'businesses',
                                  },
                                );
                              },
                            ),
                            ProductsHorizontalList(
                              products: state.featuredProducts,
                            ),
                          ],
                          AppSizes.h(8),
                          if (state.isLoading && state.page > 1)
                            Padding(
                              padding: EdgeInsets.all(16.r),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else
                            AppSizes.h(8),
                        ]),
                      );
                    },
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                ],
              ),
            ),
          ),
          // Floating Quick Gas Station Launcher (Clean clearance right above bottom nav)
          PositionedDirectional(
            bottom: MediaQuery.of(context).padding.bottom + 16.h,
            start: 16.w,
            child: const EmergencyQuickDialFab(),
          ),
        ],
      ),
    );
  }

  bool _shouldShowInitialShimmer(HomeState state) {
    if (state.homePayload != null) return false;
    return state.categories.isEmpty &&
        state.banners.data.isEmpty &&
        state.featuredProducts.isEmpty &&
        state.isLoadingCategories;
  }
}
