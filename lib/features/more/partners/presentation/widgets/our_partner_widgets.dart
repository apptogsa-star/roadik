import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/more/partners/data/partner.dart';

class PartnerCard extends StatelessWidget {
  final Partner partner;
  final Color surface;
  final Color border;

  const PartnerCard({
    super.key,
    required this.partner,
    required this.surface,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(12.w, 14.h, 12.w, 8.h),
              child: Image.asset(
                partner.asset,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.business_rounded,
                  size: 30.sp,
                  color: AppColors.of(context).isDark
                      ? AppColors.roadikYellow
                      : AppColors.of(context).primary,
                ),
              ),
            ),
          ),

          // Divider line
          Container(height: 1, color: border),

          // Name + category
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
            child: Column(
              children: [
                Text(
                  partner.localizedName(
                    Localizations.localeOf(context).languageCode,
                  ),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.of(context).textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 2.h),
                Text(
                  partner.localizedCategory(
                    Localizations.localeOf(context).languageCode,
                  ),
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: AppColors.of(context).isDark
                        ? AppColors.roadikYellow
                        : AppColors.of(context).primary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stat chip ────────────────────────────────────────────────────────────────

class PartnerStatChip extends StatelessWidget {
  final String value;
  final String label;

  const PartnerStatChip({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: c.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w900,
                color: activeCol,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(fontSize: 9.sp, color: c.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Benefit tile ─────────────────────────────────────────────────────────────

class PartnerBenefitTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color border;

  const PartnerBenefitTile({
    super.key,
    required this.icon,
    required this.label,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: c.isDark ? const Color(0xFF0E1118) : c.inputBg,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(icon, color: activeCol, size: 15.sp),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
