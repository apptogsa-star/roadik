import 'package:flutter_svg/flutter_svg.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

class CustomConfirmationSheet extends StatelessWidget {
  final String iconPath;
  final String title;
  final String subtitle;
  final String actionText;
  final VoidCallback onAction;
  final bool isDelete;

  const CustomConfirmationSheet({
    super.key,
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.actionText,
    required this.onAction,
    this.isDelete = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 32.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32.r),
          topRight: Radius.circular(32.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[700] : Colors.grey[300],
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          AppSizes.h(32),
          
          // Icon with stylized background
          Container(
            padding: EdgeInsets.all(24.r),
            decoration: BoxDecoration(
              color: isDelete 
                  ? Colors.red.withValues(alpha: 0.1) 
                  : AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              iconPath,
              width: 64.r,
              height: 64.r,
              colorFilter: ColorFilter.mode(
                isDelete ? Colors.red : AppColors.primary, 
                BlendMode.srcIn
              ),
            ),
          ),
          
          AppSizes.h(24),
          
          Text(
            title,
            style: context.text.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 22.sp,
            ),
            textAlign: TextAlign.center,
          ),
          
          AppSizes.h(12),
          
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text(
              subtitle,
              style: context.text.bodyMedium?.copyWith(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          AppSizes.h(40),
          
          Row(
            children: [
              // Cancel (Stay) Button - Primary Action
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    AppStringsCatalog02.cancel.tr(context),
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
                  ),
                ),
              ),
              
              AppSizes.w(16),
              
              // Logout/Delete Button - Secondary Action
              Expanded(
                child: OutlinedButton(
                  onPressed: onAction,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDelete ? Colors.red : AppColors.primary,
                    side: BorderSide(
                      color: isDelete ? Colors.red.withValues(alpha: 0.5) : AppColors.primary.withValues(alpha: 0.5)
                    ),
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    actionText,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
