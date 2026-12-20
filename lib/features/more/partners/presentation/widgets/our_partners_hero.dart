import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/more/partners/presentation/widgets/our_partner_widgets.dart';

class OurPartnersHero extends StatelessWidget {
  final int partnerCount;

  const OurPartnersHero({super.key, required this.partnerCount});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 28.h, 20.w, 28.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: c.isDark
              ? const [Color(0xFF16191F), Color(0xFF0C0E14)]
              : [Colors.white, c.bg],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Crown badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: activeCol.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: activeCol.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  color: activeCol,
                  size: 14.sp,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    AppStringsCatalog06.ourPartnersInQuality.tr(context),
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: activeCol,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          // Headline
          Text(
            AppStringsCatalog02.authorizedBrandsAgencies.tr(context),
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w900,
              color: c.textPrimary,
              height: 1.25,
            ),
          ),
          SizedBox(height: 8.h),

          // Sub
          Text(
            AppStringsCatalog02.partnersMissionStatement.tr(context),
            style: TextStyle(
              fontSize: 12.sp,
              color: c.textSecondary,
              height: 1.6,
            ),
          ),

          SizedBox(height: 20.h),

          // Stats row
          Row(
            children: [
              PartnerStatChip(value: '$partnerCount', label: 'شريك معتمد'),
              SizedBox(width: 10.w),
              PartnerStatChip(value: '100%', label: 'أصلي ومعتمد'),
              SizedBox(width: 10.w),
              PartnerStatChip(value: '24/7', label: 'متاح دائماً'),
            ],
          ),
        ],
      ),
    );
  }
}
