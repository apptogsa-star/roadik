import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/reels/authoring/live_reel_authoring_screen.dart';

class AddRequestScreen extends StatefulWidget {
  const AddRequestScreen({super.key});

  @override
  State<AddRequestScreen> createState() => _AddRequestScreenState();
}

class _AddRequestScreenState extends State<AddRequestScreen> {
  @override
  Widget build(BuildContext context) {
    final isLoggedIn = AppPreferences().isLoggedIn;

    if (isLoggedIn) {
      return const LiveReelAuthoringScreen(embedded: true);
    }

    final colors = AppColors.of(context);
    final activeCol = colors.isDark ? AppColors.roadikYellow : colors.primary;
    final activeFg = colors.isDark ? Colors.black : Colors.white;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: MainAppbar(
        title: AppStringsCatalog08.reelMedia.tr(context),
        backBtn: false,
        showBottomBorder: true,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72.r,
                height: 72.r,
                decoration: BoxDecoration(
                  color: activeCol.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.video_call_rounded,
                  color: activeCol,
                  size: 38.r,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                AppStringsCatalog10.loginRequiredToPublishReel.tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                AppStringsCatalog10.loginToPublishSubtitle.tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 12.5.sp,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 28.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.pushNamed(context, AppRoutes.login);
                    if (mounted) setState(() {});
                  },
                  icon: Icon(Icons.login_rounded, color: activeFg),
                  label: Text(
                    AppStringsCatalog01.login.tr(context),
                    style: TextStyle(
                      color: activeFg,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: activeCol,
                    foregroundColor: activeFg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
