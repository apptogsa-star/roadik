import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final navBg = c.isDark ? c.surface : const Color(0xFFF8F9FB);
    final navBorder = c.isDark ? c.border : const Color(0xFFE2E4E8);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: navBg,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            c.isDark ? Brightness.light : Brightness.dark,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: navBg,
          border: Border(
            top: BorderSide(
              color: navBorder,
              width: 1.0,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: c.isDark
                  ? c.shadow
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: c.isDark ? 16 : 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // 0. الرئيسية (Home)
              _buildNavItem(
                context,
                index: 0,
                icon: FontAwesomeIcons.house,
                activeIcon: FontAwesomeIcons.house,
                label: AppStringsCatalog01.home.tr(context),
                colors: c,
              ),

              // 1. استكشاف (Explore)
              _buildNavItem(
                context,
                index: 1,
                icon: FontAwesomeIcons.compass,
                activeIcon: FontAwesomeIcons.solidCompass,
                label: AppStringsCatalog01.explore.tr(context),
                colors: c,
              ),

              // 2. إضافة (+) (Center Add Button)
              _buildCenterAddItem(context, index: 2, colors: c),

              // 3. الريلز (Reels)
              _buildNavItem(
                context,
                index: 3,
                icon: FontAwesomeIcons.circlePlay,
                activeIcon: FontAwesomeIcons.solidCirclePlay,
                label: AppStringsCatalog01.reels.tr(context),
                colors: c,
              ),

              // 4. الخريطة (Map)
              _buildNavItem(
                context,
                index: 4,
                icon: FontAwesomeIcons.locationDot,
                activeIcon: FontAwesomeIcons.locationDot,
                label: AppStringsCatalog01.map.tr(context),
                colors: c,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required FaIconData icon,
    required FaIconData activeIcon,
    required String label,
    required RoadikThemeColors colors,
  }) {
    final isSelected = selectedIndex == index;
    final activeColor = colors.isDark ? Colors.white : colors.primary;
    final inactiveColor = colors.isDark ? colors.textMuted : const Color(0xFF6B7280);

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: InkWell(
          enableFeedback: false,
          onTap: () => onItemTapped(index),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FaIcon(
                    isSelected ? activeIcon : icon,
                    size: 20.r,
                    color: isSelected ? activeColor : inactiveColor,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: isSelected
                          ? FontWeight.w900
                          : FontWeight.w600,
                      color: isSelected ? activeColor : inactiveColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterAddItem(
    BuildContext context, {
    required int index,
    required RoadikThemeColors colors,
  }) {
    final isDark = colors.isDark;
    final btnBg = isDark ? colors.secondary : colors.primary;
    final iconColor = isDark ? Colors.black : Colors.white;

    return Semantics(
      button: true,
      selected: selectedIndex == index,
      label: AppStringsCatalog01.add.tr(context),
      child: GestureDetector(
        onTap: () => onItemTapped(index),
        behavior: HitTestBehavior.opaque,
        child: ExcludeSemantics(
          child: Container(
            width: 44.r,
            height: 44.r,
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              color: btnBg,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isDark ? colors.secondary : colors.primary)
                      .withValues(alpha: isDark ? 0.35 : 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: FaIcon(
                FontAwesomeIcons.plus,
                color: iconColor,
                size: 18.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
