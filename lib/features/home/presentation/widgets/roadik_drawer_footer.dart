import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class RoadikDrawerFooter extends StatelessWidget {
  final RoadikThemeColors colors;

  const RoadikDrawerFooter({super.key, required this.colors});

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return // 3. Compact Footer with Login / Profile Action
    Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.border, width: 1.0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () async {
                Navigator.pop(context);
                if (AppPreferences().isLoggedIn) {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: c.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      title: Text(
                        AppStringsCatalog01.logout.tr(context),
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      content: Text(
                        AppStringsCatalog01.confirmLogout.tr(context),
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 13.sp,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(
                            AppStringsCatalog02.cancel.tr(context),
                            style: TextStyle(color: c.textSecondary),
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.roadikRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(AppStringsCatalog01.logout.tr(context)),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && context.mounted) {
                    await AppPreferences().clearAuthSession();
                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.main,
                        (route) => false,
                      );
                    }
                  }
                } else {
                  Navigator.pushNamed(context, AppRoutes.login);
                }
              },
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: c.surfaceSecondary,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: AppColors.roadikRed.withValues(alpha: 0.3),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(
                      AppPreferences().isLoggedIn
                          ? FontAwesomeIcons.arrowRightFromBracket
                          : FontAwesomeIcons.arrowRightToBracket,
                      color: AppColors.roadikRed,
                      size: 15.r,
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        AppPreferences().isLoggedIn
                            ? AppStringsCatalog01.logout.tr(context)
                            : AppStringsCatalog01.login.tr(context),
                        style: TextStyle(
                          color: AppColors.roadikRed,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
