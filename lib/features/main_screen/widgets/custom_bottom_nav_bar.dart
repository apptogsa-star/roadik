import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F1117),
        border: const Border(
          top: BorderSide(color: Color(0xFF222632), width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, -3),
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
                index: 0,
                icon: FontAwesomeIcons.house,
                activeIcon: FontAwesomeIcons.house,
                label: 'الرئيسية',
              ),

              // 1. استكشاف (Explore with Reels Icon)
              _buildNavItem(
                index: 1,
                icon: FontAwesomeIcons.circlePlay,
                activeIcon: FontAwesomeIcons.solidCirclePlay,
                label: 'استكشاف',
              ),

              // 2. إضافة (+) (Center Add Button)
              _buildCenterAddItem(index: 2),

              // 3. الخريطة (Map)
              _buildNavItem(
                index: 3,
                icon: FontAwesomeIcons.locationDot,
                activeIcon: FontAwesomeIcons.locationDot,
                label: 'الخريطة',
              ),

              // 4. الشات (Chat)
              _buildNavItem(
                index: 4,
                icon: FontAwesomeIcons.commentDots,
                activeIcon: FontAwesomeIcons.solidCommentDots,
                label: 'الشات',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required FaIconData icon,
    required FaIconData activeIcon,
    required String label,
  }) {
    final isSelected = selectedIndex == index;
    final activeColor = Colors.white;
    const inactiveColor = Color(0xFF8E95A5);

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onItemTapped(index);
          },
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

  Widget _buildCenterAddItem({required int index}) {
    return Semantics(
      button: true,
      selected: selectedIndex == index,
      label: 'إضافة',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          onItemTapped(index);
        },
        behavior: HitTestBehavior.opaque,
        child: ExcludeSemantics(
          child: Container(
            width: 48,
            height: 48,
            margin: EdgeInsets.symmetric(horizontal: 4.w),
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
      ),
    );
  }
}
