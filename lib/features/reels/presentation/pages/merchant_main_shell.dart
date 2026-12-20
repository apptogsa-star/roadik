import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/merchant_flow/presentation/pages/live_owner_portal_screen.dart';
import 'package:roadik/features/reels/authoring/live_reel_authoring_screen.dart';
import 'package:roadik/features/merchant_flow/billing/live_billing_screen.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';

class MerchantMainShell extends StatefulWidget {
  final int initialIndex;

  const MerchantMainShell({
    super.key,
    this.initialIndex = 0, // Default to dashboard (index 0)
  });

  @override
  State<MerchantMainShell> createState() => _MerchantMainShellState();
}

class _MerchantMainShellState extends State<MerchantMainShell> {
  late int _currentIndex;
  late PageController _pageController;
  int _dashboardTapTick = 0;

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
    final reTappedDashboard = index == 0 && _currentIndex == 0;
    setState(() {
      _currentIndex = index;
      if (reTappedDashboard) {
        _dashboardTapTick++;
      }
    });
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0C0E12) : c.bg,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // 0: لوحة تحكم وتقارير المعرض
          LiveOwnerPortalScreen(
            section: OwnerPortalSection.reports,
            embedded: false,
            onSelectTab: _onTabSelected,
            refreshTrigger: _dashboardTapTick,
          ),
          // 1: ريلاتي (ريلات المعرض الخاصة بالتاجر)
          const LiveOwnerPortalScreen(
            section: OwnerPortalSection.reels,
            embedded: true,
          ),
          // 2: ناشر الريل (+)
          const LiveReelAuthoringScreen(embedded: true),
          // 3: العملاء
          const LiveOwnerPortalScreen(
            section: OwnerPortalSection.leads,
            embedded: true,
          ),
          // 4: الخطط والحدود (تفتح على صفحة الاشتراك افتراضياً)
          const LiveBillingScreen(
            embedded: true,
            initialTab: LiveBillingTab.subscription,
          ),
        ],
      ),
      bottomNavigationBar: _buildMerchantBottomNav(c, isDark),
    );
  }

  // Merchant Bottom Nav Bar (Matches goroadik.com screenshots)
  // In RTL:
  // Child 0 is on the far right: لوحة التحكم
  // Child 1 is next: ريلاتي
  // Child 2 is center: +
  // Child 3 is next: العملاء
  // Child 4 is on the far left: الخطط
  Widget _buildMerchantBottomNav(RoadikThemeColors c, bool isDark) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      height: 66.h,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0C0E12) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF262C3A) : const Color(0xFFE2E4E8),
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // 0: لوحة التحكم (Grid View icon - Web Parity)
            _buildNavTab(
              index: 0,
              icon: Icons.grid_view_rounded,
              activeIcon: Icons.grid_view_rounded,
              label: AppStringsCatalog01.dashboard.tr(context),
              c: c,
              isDark: isDark,
            ),

            // 1: ريلاتي (Play Circle icon - Web Parity)
            _buildNavTab(
              index: 1,
              icon: Icons.play_circle_outline_rounded,
              activeIcon: Icons.play_circle_rounded,
              label: isAr ? 'ريلاتي' : AppStringsCatalog02.myReels.tr(context),
              c: c,
              isDark: isDark,
            ),

            // 2: + (Center Round Add Button - Web Parity)
            SizedBox(
              width: 56.w,
              child: Center(
                child: GestureDetector(
                  onTap: () => _onTabSelected(2),
                  child: Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.add_rounded,
                        color: isDark ? Colors.black : Colors.white,
                        size: 24.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 3: الرسائل (Double Chat Bubbles - Web Parity)
            _buildNavTab(
              index: 3,
              icon: Icons.forum_outlined,
              activeIcon: Icons.forum_rounded,
              label: isAr ? 'الرسائل' : 'Messages',
              c: c,
              isDark: isDark,
            ),

            // 4: الخطط (Credit Card icon - Web Parity)
            _buildNavTab(
              index: 4,
              icon: Icons.credit_card_outlined,
              activeIcon: Icons.credit_card_rounded,
              label: AppStringsCatalog07.plansTitle.tr(context),
              c: c,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTab({
    required int index,
    required IconData icon,
    IconData? activeIcon,
    required String label,
    required RoadikThemeColors c,
    required bool isDark,
  }) {
    final isSelected = _currentIndex == index;
    final selectedColor = isDark ? Colors.white : c.primary;
    final unselectedColor = isDark ? Colors.white38 : c.textMuted;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onTabSelected(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected && activeIcon != null ? activeIcon : icon,
              size: 22.sp,
              color: isSelected ? selectedColor : unselectedColor,
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? selectedColor : unselectedColor,
                fontSize: 10.5.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
