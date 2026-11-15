import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../home/presentation/pages/home_screen.dart';
import '../../explore/presentation/pages/explore_screen.dart';
import '../../add_request/presentation/pages/add_request_screen.dart';
import '../../map/presentation/pages/roadik_map_screen.dart';
import '../../reels/presentation/pages/reels_screen.dart';
import '../../../config/routes/app_routes.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../../profile/presentation/cubit/profile_cubit.dart';
import '../../../config/shared_preference/shared_preference.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;
  final String initialExploreFocus;
  final String? initialExploreCategory;

  const MainScreen({
    super.key,
    this.initialIndex = 1,
    this.initialExploreFocus = 'reels',
    this.initialExploreCategory,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 4);
    _pageController = PageController(initialPage: _selectedIndex);

    // Trigger profile load if logged in
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppPreferences().isLoggedIn) {
        context.read<ProfileCubit>().loadProfile();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.jumpToPage(index);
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('اضغط رجوع مرة أخرى للخروج من التطبيق'),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }

        SystemNavigator.pop();
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(), // Tab driven
          children: [
            // 0: الرئيسية (Home)
            const HomeScreen(),
            // 1: استكشاف (Explore - includes businesses and reels toggle)
            ExploreScreen(
              initialFocus: widget.initialExploreFocus,
              initialCategorySlug: widget.initialExploreCategory,
            ),
            // 2: إضافة (Add / Request)
            const AddRequestScreen(),
            // 3: الريلز (Reels)
            const ReelsScreen(),
            // 4: الخريطة (Map)
            RoadikMapScreen(
              onSwitchToChat: () =>
                  Navigator.pushNamed(context, AppRoutes.chatsList),
            ),
          ],
        ),
        bottomNavigationBar: CustomBottomNavBar(
          selectedIndex: _selectedIndex,
          onItemTapped: _onItemTapped,
        ),
      ),
    );
  }
}
