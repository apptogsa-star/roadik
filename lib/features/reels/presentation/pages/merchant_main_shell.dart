import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'plan_and_limits_screen.dart';
import 'leads_screen.dart';
import 'reel_publish_screen.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';
import 'package:roadik/features/profile/presentation/pages/profile_screen.dart';

class MerchantMainShell extends StatefulWidget {
  final int initialIndex;

  const MerchantMainShell({
    super.key,
    this.initialIndex = 0, // Default to profile (index 0)
  });

  @override
  State<MerchantMainShell> createState() => _MerchantMainShellState();
}

class _MerchantMainShellState extends State<MerchantMainShell> {
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 4);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          // 0: الملف الشخصي للتاجر
          ProfileScreen(),
          // 1: الريلات
          ExploreScreen(initialFocus: 'reels'),
          // 2: ناشر الريل (+)
          ReelPublishScreen(),
          // 3: العملاء المحتملون
          LeadsScreen(),
          // 4: الخطط
          PlanAndLimitsScreen(isBusiness: true),
        ],
      ),
      bottomNavigationBar: _buildMerchantBottomNav(),
    );
  }

  // Merchant Bottom Nav Bar (Matches goroadik.com screenshots)
  // In RTL:
  // Child 0 is on the far right: الملف الشخصي
  // Child 1 is next: الريلات
  // Child 2 is center: +
  // Child 3 is next: العملاء المحتم...
  // Child 4 is on the far left: الخطط
  Widget _buildMerchantBottomNav() {
    return Container(
      height: 64.h,
      decoration: const BoxDecoration(
        color: Color(0xFF0C0E12),
        border: Border(
          top: BorderSide(color: Color(0xFF262C3A), width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // 0: الملف الشخصي (Grid Cards icon)
            _buildNavTab(
              index: 0,
              icon: FontAwesomeIcons.tableCellsLarge,
              label: 'الملف الشخصي',
            ),

            // 1: الريلات (Play Circle icon)
            _buildNavTab(
              index: 1,
              icon: _currentIndex == 1
                  ? FontAwesomeIcons.solidCirclePlay
                  : FontAwesomeIcons.circlePlay,
              label: 'الريلات',
            ),

            // 2: + (Center Round Add Button)
            GestureDetector(
              onTap: () => _onTabSelected(2),
              child: Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: FaIcon(
                    FontAwesomeIcons.plus,
                    color: Colors.black,
                    size: 20.sp,
                  ),
                ),
              ),
            ),

            // 3: العملاء المحتملون (Clipboard icon)
            _buildNavTab(
              index: 3,
              icon: FontAwesomeIcons.clipboardList,
              label: 'العملاء المحتم...',
            ),

            // 4: الخطط (Cards icon)
            _buildNavTab(
              index: 4,
              icon: _currentIndex == 4
                  ? FontAwesomeIcons.solidCreditCard
                  : FontAwesomeIcons.creditCard,
              label: 'الخطط',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTab({
    required int index,
    required FaIconData icon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () => _onTabSelected(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64.w,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              icon,
              size: 20.sp,
              color: isSelected ? Colors.white : Colors.grey,
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey,
                fontSize: 10.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
