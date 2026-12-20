import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../cubit/profile_cubit.dart';

class ProfileGuestHeader extends StatelessWidget {
  const ProfileGuestHeader({
    super.key,
    required this.isDark,
    required this.onStateRefresh,
  });

  final bool isDark;
  final VoidCallback onStateRefresh;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    final activeFg = c.isDark ? Colors.black : Colors.white;
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: c.border, width: 1.0),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56.r,
                height: 56.r,
                decoration: BoxDecoration(
                  color: activeCol.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: activeCol.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: activeCol,
                    size: 28.r,
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStringsCatalog06.roadikGuest.tr(context),
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceSecondary,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        AppStringsCatalog06.guestMode.tr(context),
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Text(
            AppStringsCatalog10.guestProfilePrompt.tr(context),
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 12.sp,
              height: 1.4,
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: activeCol,
                foregroundColor: activeFg,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              onPressed: () async {
                await Navigator.pushNamed(context, AppRoutes.login);
                if (context.mounted && AppPreferences().isLoggedIn) {
                  onStateRefresh();
                  try {
                    context.read<ProfileCubit>().loadProfile();
                  } catch (_) {}
                }
              },
              child: Text(
                AppStringsCatalog10.loginOrRegister.tr(context),
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
