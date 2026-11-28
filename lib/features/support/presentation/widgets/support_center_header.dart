import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class SupportCenterHeader extends StatelessWidget {
  const SupportCenterHeader({
    super.key,
    required this.isDark,
    required this.showNewRequest,
    required this.onNewRequest,
  });

  final bool isDark;
  final bool showNewRequest;
  final VoidCallback onNewRequest;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStringsCatalog10.supportCenterTitle.tr(context),
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                AppStringsCatalog10.supportSubtitle.tr(context),
                style: TextStyle(
                  fontSize: 11.5.sp,
                  color: isDark ? Colors.white60 : Colors.black54,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        if (showNewRequest) ...[
          SizedBox(width: 10.w),
          ElevatedButton.icon(
            key: const ValueKey('open-new-request-btn'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.roadikYellow,
              foregroundColor: const Color(0xFF18181B),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              elevation: 0,
            ),
            onPressed: onNewRequest,
            icon: Icon(
              Icons.add_rounded,
              size: 18.sp,
              color: const Color(0xFF18181B),
            ),
            label: Text(
              AppStringsCatalog10.newRequest.tr(context),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF18181B),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
