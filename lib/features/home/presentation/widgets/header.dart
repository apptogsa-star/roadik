import 'package:roadik/config/routes/app_routes.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/constants/constant_strings.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../profile/presentation/cubit/profile_cubit.dart';
import '../../../profile/presentation/cubit/profile_state.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../explore/presentation/pages/explore_screen.dart';

class Header extends StatelessWidget {
  final VoidCallback? onOpenDrawer;

  const Header({super.key, this.onOpenDrawer});

  String _getTimeBasedGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'صباح الخير ☀️';
    } else if (hour >= 12 && hour < 17) {
      return 'مساء الخير 🌤️';
    } else {
      return 'مساء الخير 🌙';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
      ),
      child: Column(
        children: [
          AppSizes.h(6),

          // 1. Top App Bar Row: Drawer Icon, Avatar, Dynamic Greeting + Name, Notifications
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.horizontalPadding,
            ),
            child: BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                final prefs = AppPreferences();
                String name = prefs.name ?? AppConstants.userName;
                String? imageUrl = prefs.image;

                if (state is ProfileLoaded) {
                  final user = state.user;
                  name = user.name;
                  imageUrl = user.image;
                }

                if (name.contains('@')) {
                  name = name.split('@').first;
                } else {
                  final parts = name
                      .split(' ')
                      .where((e) => e.isNotEmpty)
                      .toList();
                  if (parts.length > 2) {
                    name = '${parts[0]} ${parts[1]}';
                  }
                }

                final greeting = _getTimeBasedGreeting();

                return Row(
                  children: [
                    // Side Menu (Drawer) Icon
                    IconButton(
                      icon: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : Colors.grey.withValues(alpha: 0.15),
                          ),
                        ),
                        child: FaIcon(
                          FontAwesomeIcons.bars,
                          color: isDark ? Colors.white : Colors.black87,
                          size: 17.sp,
                        ),
                      ),
                      onPressed:
                          onOpenDrawer ??
                          () => Scaffold.maybeOf(context)?.openDrawer(),
                    ),
                    SizedBox(width: 4.w),

                    // User Avatar with delicate border
                    UserAvatar(imageUrl: imageUrl, radius: 20.r),
                    SizedBox(width: 10.w),

                    // Greeting and User Name (صباح الخير / مساء الخير + الاسم)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            greeting,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.roadikYellow,
                              height: 1.05,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            name.isNotEmpty ? name : 'مرحباً بك في روديك',
                            style: context.text.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5.sp,
                              height: 1.1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Chat Icon with Badge
                    IconButton(
                      icon: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : Colors.grey.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Stack(
                          children: [
                            FaIcon(
                              FontAwesomeIcons.commentDots,
                              color: isDark ? Colors.white : Colors.black87,
                              size: 17.sp,
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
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
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.chatsList);
                      },
                    ),
                    SizedBox(width: 2.w),

                    // Notification Icon with Badge
                    IconButton(
                      icon: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : Colors.grey.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Stack(
                          children: [
                            FaIcon(
                              FontAwesomeIcons.bell,
                              color: isDark ? Colors.white : Colors.black87,
                              size: 17.sp,
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                width: 7.r,
                                height: 7.r,
                                decoration: const BoxDecoration(
                                  color: AppColors.roadikRed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.notifications);
                      },
                    ),
                  ],
                );
              },
            ),
          ),

          AppSizes.h(12),

          // 2. Roadik Search Bar ("ما الذي تبحث عنه اليوم؟") -> Navigates to Explore Screen!
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.horizontalPadding,
            ),
            child: GestureDetector(
              onTap: () {
                // Navigate directly to Explore Screen as requested!
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const ExploreScreen(initialFocus: 'businesses'),
                  ),
                );
              },
              child: Container(
                height: 48.h,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : Colors.grey.withValues(alpha: 0.2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.25 : 0.04,
                      ),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    FaIcon(
                      FontAwesomeIcons.magnifyingGlass,
                      color: AppColors.roadikYellow,
                      size: 18.sp,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'ما الذي تبحث عنه اليوم؟ (ورش، معارض، خدمات...)',
                        style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          AppSizes.h(8),
        ],
      ),
    );
  }
}
