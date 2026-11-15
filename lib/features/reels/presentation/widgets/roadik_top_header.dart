import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/config/routes/app_routes.dart';

class RoadikTopHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final bool showBack;

  const RoadikTopHeader({super.key, this.onBack, this.showBack = false});

  static void showAccountMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF14171E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 10.h),
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 14.h),

                // Account Header Card (Screenshot 4)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B202B),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40.r,
                          height: 40.r,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              'A',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 18.sp,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'aboyasser0102381',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'aboyasser0102381@gmail.com',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                const Divider(color: Color(0xFF262C3A), height: 1),

                // Menu Items (Screenshot 4)
                _buildMenuItem(
                  ctx,
                  title: 'الملف الشخصي',
                  faIcon: FontAwesomeIcons.tableCellsLarge,
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, AppRoutes.profile);
                  },
                ),
                _buildMenuItem(
                  ctx,
                  title: 'إعدادات الحساب',
                  faIcon: FontAwesomeIcons.gear,
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, AppRoutes.settings);
                  },
                ),
                _buildMenuItem(
                  ctx,
                  title: 'الريلات المحفوظة',
                  faIcon: FontAwesomeIcons.bookmark,
                  onTap: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('الريلات المحفوظة')),
                    );
                  },
                ),
                _buildMenuItem(
                  ctx,
                  title: 'المتابعون',
                  faIcon: FontAwesomeIcons.users,
                  onTap: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('قائمة المتابعين (0 متابع)'),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  ctx,
                  title: 'الدعم',
                  faIcon: FontAwesomeIcons.headset,
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, AppRoutes.contactUs);
                  },
                ),
                const Divider(color: Color(0xFF262C3A), height: 1),

                _buildMenuItem(
                  ctx,
                  title: 'استكشاف الريلز',
                  faIcon: FontAwesomeIcons.circlePlay,
                  onTap: () {
                    Navigator.pop(ctx);
                  },
                ),
                _buildMenuItem(
                  ctx,
                  title: 'تثبيت التطبيق',
                  faIcon: FontAwesomeIcons.mobileScreen,
                  onTap: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('التطبيق مثبت بالفعل على جهازك بنجاح'),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  ctx,
                  title: 'اللغة',
                  faIcon: FontAwesomeIcons.globe,
                  onTap: () {
                    Navigator.pop(ctx);
                  },
                ),
                const Divider(color: Color(0xFF262C3A), height: 1),

                // Switch to Normal Client Mode
                _buildMenuItem(
                  ctx,
                  title: 'الرجوع لوضع التصفح العادي (الرئيسية)',
                  faIcon: FontAwesomeIcons.house,
                  color: AppColors.roadikYellow,
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
                SizedBox(height: 10.h),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildMenuItem(
    BuildContext context, {
    required String title,
    IconData? icon,
    FaIconData? faIcon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        child: Row(
          children: [
            if (faIcon != null)
              FaIcon(faIcon, color: color ?? Colors.white70, size: 17.r)
            else if (icon != null)
              Icon(icon, color: color ?? Colors.white70, size: 20.sp),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: color ?? Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_left_rounded, color: Colors.grey, size: 18.sp),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left Tool Actions: [A], [Bell], [Headset], [Sun]
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showBack)
                IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white70,
                    size: 18.r,
                  ),
                  onPressed: onBack ?? () => Navigator.maybePop(context),
                  tooltip: 'رجوع',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(minWidth: 36.r, minHeight: 36.r),
                ),
              // Font mode / Account Menu 'A' (Screenshot 4)
              _buildHeaderIcon(
                child: Text(
                  'A',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
                onTap: () => showAccountMenu(context),
              ),
              SizedBox(width: 2.w),
              // Notifications Bell
              _buildHeaderIcon(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    FaIcon(
                      FontAwesomeIcons.bell,
                      color: Colors.white70,
                      size: 16.r,
                    ),
                    Positioned(
                      top: -1,
                      right: -1,
                      child: Container(
                        width: 7.r,
                        height: 7.r,
                        decoration: const BoxDecoration(
                          color: AppColors.roadikYellow,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                onTap: () => Navigator.pushNamed(context, '/notifications'),
              ),
              SizedBox(width: 2.w),
              // Customer Support Headset
              _buildHeaderIcon(
                child: FaIcon(
                  FontAwesomeIcons.headset,
                  color: Colors.white70,
                  size: 15.r,
                ),
                onTap: () => Navigator.pushNamed(context, AppRoutes.contactUs),
              ),
              SizedBox(width: 2.w),
              // Theme Toggle (Sun)
              _buildHeaderIcon(
                child: FaIcon(
                  FontAwesomeIcons.sun,
                  color: Colors.white70,
                  size: 16.r,
                ),
                onTap: () {},
              ),
            ],
          ),

          // Right Brand Logo (Roadik Yellow Logo with R Emblem)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'روديك',
                    style: TextStyle(
                      color: AppColors.roadikYellow,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'Roadik',
                    style: TextStyle(
                      color: AppColors.roadikYellow,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
              SizedBox(width: 8.w),
              // Yellow R Emblem
              Container(
                width: 28.r,
                height: 28.r,
                decoration: BoxDecoration(
                  color: AppColors.roadikYellow,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Center(
                  child: Text(
                    'R',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 18.sp,
                      fontFamily: 'sans-serif',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderIcon({
    required Widget child,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.r,
        height: 34.r,
        decoration: BoxDecoration(
          color: const Color(0xFF1E212A),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white12, width: 1),
        ),
        child: Center(child: child),
      ),
    );
  }
}
