import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/utils/app_colors.dart';

class StartBusinessBanner extends StatelessWidget {
  const StartBusinessBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final activeCol = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final activeFg = isDark ? Colors.black : Colors.white;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E222D), const Color(0xFF161922)]
              : [const Color(0xFFFFF5F5), const Color(0xFFFEE2E2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: activeCol.withValues(alpha: isDark ? 0.35 : 0.5),
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 36.r,
                      height: 36.r,
                      decoration: BoxDecoration(
                        color: activeCol.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: activeCol,
                          width: 1.2,
                        ),
                      ),
                      child: Center(
                        child: FaIcon(
                          FontAwesomeIcons.store,
                          color: activeCol,
                          size: 15.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  isAr
                                      ? 'ابدأ نشاطك التجاري على روديك'
                                      : 'Start Your Business on Roadik',
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 5.w,
                                  vertical: 1.5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: activeCol,
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                child: Text(
                                  isAr ? 'شريك' : 'Partner',
                                  style: TextStyle(
                                    color: activeFg,
                                    fontSize: 8.5.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            isAr
                                ? 'سجّل معرضك أو ورشتك للوصول لآلاف العملاء'
                                : 'Register your showroom or workshop to reach thousands of customers',
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 11.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: activeCol,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      isAr ? 'إنشاء الملف التجاري' : 'Create Business Profile',
                      style: TextStyle(
                        color: activeFg,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
