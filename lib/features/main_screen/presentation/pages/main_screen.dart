import 'dart:async';
import 'package:roadik/core/sharing/presentation/map_share_readiness.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/app_config/app_update_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/notifications/presentation/notification_permission_prompt.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/app_update_widgets.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/features/add_request/presentation/pages/add_request_screen.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';
import 'package:roadik/features/home/presentation/pages/home_screen.dart';
import 'package:roadik/features/map/presentation/pages/roadik_map_screen.dart';
import 'package:roadik/features/map/data/map_view_session.dart';
import 'package:roadik/features/main_screen/presentation/widgets/custom_bottom_nav_bar.dart';
import 'package:roadik/features/chat/presentation/chat_badge_coordinator.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';

class MainTabSwitcher extends InheritedWidget {
  final void Function(
    int index, {
    String? categorySlug,
    String? focus,
    String? vehicleMake,
    String? intent,
    String? search,
    bool? openFilters,
    String? reelSlug,
    bool? mapNear,
  }) switchToTab;

  const MainTabSwitcher({
    super.key,
    required this.switchToTab,
    required super.child,
  });

  static MainTabSwitcher? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainTabSwitcher>();
  }

  @override
  bool updateShouldNotify(MainTabSwitcher oldWidget) => false;
}

class MainScreen extends StatefulWidget {
  final int initialIndex;
  final String initialExploreFocus;
  final String? initialExploreCategory;
  final String? initialExploreVehicleMake;
  final String? initialExploreIntent;
  final String? initialExploreSearch;
  final String? initialReelSlug;
  final bool initialMapNear;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
    this.initialExploreFocus = 'all',
    this.initialExploreCategory,
    this.initialExploreVehicleMake,
    this.initialExploreIntent,
    this.initialExploreSearch,
    this.initialReelSlug,
    this.initialMapNear = false,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  static const Duration _badgePollInterval = Duration(seconds: 15);

  int _selectedIndex = 0;
  late PageController _pageController;
  Timer? _badgePollTimer;
  String? _exploreCategorySlug;
  String? _exploreVehicleMake;
  String? _exploreIntent;
  String? _exploreSearch;
  String _exploreFocus = 'all';
  bool _exploreOpenFilters = false;
  String? _activeReelSlug;
  int _reelLinkNonce = 0;
  bool _mapInitialNear = false;
  int _mapNearNonce = 0;
  final _mapViewSession = MapViewSession();
  int _exploreVehicleRequest = 0;
  AppUpdateEvaluation _updateEvaluation = AppUpdateEvaluation.upToDate;
  bool _forceUpdateDialogShown = false;
  bool _notificationPromptScheduled = false;

  @override
  void initState() {
    super.initState();
    MapShareReadiness.ready.value = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) MapShareReadiness.ready.value = true;
    });
    _selectedIndex = widget.initialIndex.clamp(0, 4);
    _exploreCategorySlug = widget.initialExploreCategory;
    _exploreVehicleMake = widget.initialExploreVehicleMake;
    _exploreIntent = widget.initialExploreIntent;
    _exploreSearch = widget.initialExploreSearch;
    _exploreFocus = widget.initialExploreFocus;
    _activeReelSlug = widget.initialReelSlug;
    _mapInitialNear = widget.initialMapNear;
    _pageController = PageController(initialPage: _selectedIndex);
    WidgetsBinding.instance.addObserver(this);

    // Trigger profile load and refresh badges if logged in
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppPreferences().isLoggedIn) {
        context.read<ProfileCubit>().loadProfile();
        _refreshBadges();
        _scheduleNotificationPermissionPrompt();
      }
      _startBadgePolling();
      AppBootstrapService.instance.appUpdateNotifier.addListener(
        _onAppUpdateConfigChanged,
      );
      _evaluateAppUpdate();
    });
  }

  void _scheduleNotificationPermissionPrompt() {
    if (_notificationPromptScheduled || !AppPreferences().isLoggedIn) return;
    _notificationPromptScheduled = true;
    unawaited(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      if (!mounted || !AppPreferences().isLoggedIn) return;
      if (_forceUpdateDialogShown || _updateEvaluation.isForceRequired) return;
      await NotificationPermissionPrompt.maybePromptOnMainScreen(
        context,
        shouldSkip: () =>
            _forceUpdateDialogShown || _updateEvaluation.isForceRequired,
      );
    }());
  }

  void _onAppUpdateConfigChanged() {
    if (!mounted) return;
    unawaited(_evaluateAppUpdate());
  }

  Future<void> _evaluateAppUpdate() async {
    final config = AppBootstrapService.instance.activeAppUpdateConfig;
    final evaluation = await AppUpdateService.instance.evaluate(config);
    if (!mounted) return;

    if (evaluation.isForceRequired && evaluation.platformConfig != null) {
      setState(() => _updateEvaluation = evaluation);
      if (!_forceUpdateDialogShown) {
        _forceUpdateDialogShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          unawaited(ForceUpdateDialog.show(context, evaluation.platformConfig!));
        });
      }
      return;
    }

    setState(() => _updateEvaluation = evaluation);
  }

  Future<void> _dismissOptionalUpdate() async {
    final latestBuild = _updateEvaluation.platformConfig?.latestBuild;
    setState(() => _updateEvaluation = AppUpdateEvaluation.upToDate);
    if (latestBuild != null) {
      await AppUpdateService.instance.dismissOptionalUpdate(latestBuild);
    }
  }

  void _refreshBadges() {
    if (!AppPreferences().isLoggedIn) return;
    NotificationBadgeCoordinator.instance.refresh();
    ChatBadgeCoordinator.instance.refresh();
  }

  void _startBadgePolling() {
    _badgePollTimer?.cancel();
    _badgePollTimer = Timer.periodic(_badgePollInterval, (_) {
      if (mounted) _refreshBadges();
    });
  }

  void _stopBadgePolling() {
    _badgePollTimer?.cancel();
    _badgePollTimer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshBadges();
      _startBadgePolling();
      unawaited(_evaluateAppUpdate());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _stopBadgePolling();
    }
  }

  @override
  void dispose() {
    AppBootstrapService.instance.appUpdateNotifier.removeListener(
      _onAppUpdateConfigChanged,
    );
    _stopBadgePolling();
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 1) {
        _exploreFocus = 'all';
        _exploreCategorySlug = null;
        _exploreVehicleMake = null;
        _exploreIntent = null;
        _exploreSearch = null;
      } else if (index == 3) {
        _activeReelSlug = null;
      } else if (index == 4) {
        _mapInitialNear = false;
      }
      _exploreOpenFilters = false;
    });
    _pageController.jumpToPage(index);
  }

  void _switchToTab(
    int index, {
    String? categorySlug,
    String? focus,
    String? vehicleMake,
    String? intent,
    String? search,
    bool? openFilters,
    String? reelSlug,
    bool? mapNear,
  }) {
    setState(() {
      _selectedIndex = index.clamp(0, 4);
      _exploreCategorySlug = categorySlug;
      _exploreVehicleMake = vehicleMake;
      if (index == 1 && vehicleMake != null) _exploreVehicleRequest++;
      _exploreIntent = intent;
      _exploreSearch = search;
      if (focus != null) {
        _exploreFocus = focus;
      }
      _exploreOpenFilters = openFilters ?? false;
      if (_selectedIndex == 3) {
        _activeReelSlug = reelSlug;
        if (reelSlug != null && reelSlug.isNotEmpty) {
          _reelLinkNonce++;
        }
      }
      if (_selectedIndex == 4) {
        _mapInitialNear = mapNear ?? false;
        if (_mapInitialNear) {
          _mapNearNonce++;
        }
      }
    });
    _pageController.jumpToPage(_selectedIndex);
  }

  DateTime? _lastPressedAt;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (_selectedIndex != 0) {
          _onItemTapped(0);
          return;
        }

        final now = DateTime.now();
        if (_lastPressedAt == null ||
            now.difference(_lastPressedAt!) > const Duration(seconds: 2)) {
          _lastPressedAt = now;
          AppToast.showInfo(
            context,
            AppStringsCatalog06.pressBackAgainToExit.tr(context),
            duration: const Duration(seconds: 2),
          );
          return;
        }

        SystemNavigator.pop();
      },
      child: Scaffold(
        extendBody: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: MainTabSwitcher(
          switchToTab: _switchToTab,
          child: Builder(
            builder: (context) {
              final showOptionalBanner =
                  _updateEvaluation.isOptionalAvailable &&
                  _updateEvaluation.platformConfig != null;
              return Column(
                children: [
                  if (showOptionalBanner)
                    SafeArea(
                      bottom: false,
                      child: OptionalUpdateBanner(
                        config: _updateEvaluation.platformConfig!,
                        onUpdate: () => AppUpdateService.instance.openStore(
                          _updateEvaluation.platformConfig,
                        ),
                        onDismiss: () => unawaited(_dismissOptionalUpdate()),
                      ),
                    ),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: showOptionalBanner,
                      child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(), // Tab driven
            children: [
              // 0: الرئيسية (Home)
              HomeScreen(isActive: _selectedIndex == 0),
              // 1: استكشاف (Explore - includes businesses and reels toggle)
              ExploreScreen(
                key: ValueKey(
                  'explore_${_exploreCategorySlug}_${_exploreVehicleMake}_${_exploreIntent}_${_exploreSearch}_${_exploreFocus}_${_exploreOpenFilters}_$_exploreVehicleRequest',
                ),
                initialFocus: _exploreFocus,
                initialCategorySlug: _exploreCategorySlug,
                initialVehicleBrand: _exploreVehicleMake,
                initialIntent: _exploreIntent,
                initialSearch: _exploreSearch,
                openFiltersInitially: _exploreOpenFilters,
              ),
              // 2: إضافة (Add / Request)
              const AddRequestScreen(),
              // 3: الريلز (Reels)
              ReelsScreen(
                initialReelSlug: _activeReelSlug,
                deepLinkNonce: _reelLinkNonce,
                isActive: _selectedIndex == 3,
                embedded: true,
              ),
              // 4: الخريطة (Map)
              RoadikMapScreen(
                viewSession: _mapViewSession,
                isActive: _selectedIndex == 4,
                initialNear: _mapInitialNear,
                nearRequestNonce: _mapNearNonce,
                onSwitchToChat: () =>
                    Navigator.pushNamed(context, AppRoutes.chatsList),
              ),
            ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: CustomBottomNavBar(
          selectedIndex: _selectedIndex,
          onItemTapped: _onItemTapped,
        ),
      ),
    );
  }
}
