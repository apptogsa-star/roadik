import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/utils/app_colors.dart';

/// Clean, zero-duplication dashboard view for individual sellers:
/// - 2x2 real counter summary from `/seller-portal/dashboard`
/// - A single focused feedback card explaining that charts & analytics are for business profiles
class IndividualDashboardOverview extends StatelessWidget {
  const IndividualDashboardOverview({
    super.key,
    required this.publishedReels,
    this.totalReels,
    required this.draftReels,
    required this.openLeads,
    required this.unreadLeads,
    this.hasUnpublishedBusiness = false,
    this.onOpenReels,
    this.onOpenLeads,
  });

  final num publishedReels;
  final num? totalReels;
  final num draftReels;
  final num openLeads;
  final num unreadLeads;
  final bool hasUnpublishedBusiness;
  final VoidCallback? onOpenReels;
  final VoidCallback? onOpenLeads;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final activeCol = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final activeFg = isDark ? Colors.black : Colors.white;
    final effectiveTotalReels = totalReels ?? publishedReels;
    final showTotalReels = publishedReels == 0 && effectiveTotalReels > 0;
    final hasNoReels = effectiveTotalReels == 0 && draftReels == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Compact 2x2 Real Activity Summary (Reels & Messages)
        Row(
          children: [
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.play_circle_outline_rounded,
                label: showTotalReels
                    ? (isAr ? 'إجمالي الريلز' : 'Total Reels')
                    : (isAr ? 'ريلز منشورة' : 'Published Reels'),
                value:
                    '${(showTotalReels ? effectiveTotalReels : publishedReels).toInt()}',
                accent: activeCol,
                onTap:
                    onOpenReels ??
                    () => Navigator.pushNamed(context, AppRoutes.myReels),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.edit_note_rounded,
                label: isAr ? 'المسودات' : 'Drafts',
                value: '${draftReels.toInt()}',
                accent: const Color(0xFF94A3B8),
                onTap:
                    onOpenReels ??
                    () => Navigator.pushNamed(context, AppRoutes.myReels),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.forum_outlined,
                label: isAr ? 'استفسارات مفتوحة' : 'Open Leads',
                value: '${openLeads.toInt()}',
                accent: const Color(0xFF38BDF8),
                onTap:
                    onOpenLeads ??
                    () => Navigator.pushNamed(context, AppRoutes.leads),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.mark_chat_unread_outlined,
                label: isAr ? 'غير مقروءة' : 'Unread',
                value: '${unreadLeads.toInt()}',
                accent: const Color(0xFF10B981),
                onTap:
                    onOpenLeads ??
                    () => Navigator.pushNamed(context, AppRoutes.leads),
              ),
            ),
          ],
        ),

        SizedBox(height: 16.h),

        // 2. Single Clear Feedback Card explaining Analytics & Charts
        Container(
          padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 18.w),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: c.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58.r,
                height: 58.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: activeCol.withValues(alpha: isDark ? 0.12 : 0.10),
                  border: Border.all(
                    color: activeCol.withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                ),
                child: Icon(
                  Icons.insights_rounded,
                  color: activeCol,
                  size: 28.r,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                isAr
                    ? 'التحليلات والرسوم البيانية للأنشطة التجارية'
                    : 'Analytics & charts are for businesses',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                hasUnpublishedBusiness
                    ? (isAr
                          ? 'انشر ملف نشاطك التجاري لتفعيل التحليلات التفصيلية والرسوم البيانية ومصادر العملاء.'
                          : 'Publish your business profile to unlock detailed analytics, lead sources, and performance charts.')
                    : (isAr
                          ? 'حوّل حسابك إلى نشاط تجاري لمتابعة مشاهدات إعلاناتك، مصادر العملاء، ومعدل الاستجابة عبر رسوم بيانية تفصيلية.'
                          : 'Create a business profile to unlock listing views, lead sources, response rates, and visual performance charts.'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 12.sp,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 18.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: activeCol,
                    foregroundColor: activeFg,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  icon: const Icon(Icons.storefront_outlined, size: 18),
                  label: Text(
                    hasUnpublishedBusiness
                        ? (isAr
                              ? 'إدارة ونشر النشاط التجاري'
                              : 'Manage & Publish Business')
                        : (isAr
                              ? 'إنشاء الملف التجاري'
                              : 'Create Business Profile'),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    hasUnpublishedBusiness
                        ? AppRoutes.businessManagement
                        : AppRoutes.createBusinessProfile,
                  ),
                ),
              ),
              if (hasNoReels) ...[
                SizedBox(height: 8.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textPrimary,
                      side: BorderSide(color: c.border),
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      isAr ? 'نشر أول ريل' : 'Publish your first reel',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.reelPublish),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Clean empty state for a Business Profile that has no analytics data yet.
class BusinessReportsEmptyState extends StatelessWidget {
  const BusinessReportsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final activeCol = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final activeFg = isDark ? Colors.black : Colors.white;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 4.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: c.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: activeCol.withValues(alpha: isDark ? 0.12 : 0.10),
                border: Border.all(
                  color: activeCol.withValues(alpha: 0.35),
                  width: 1.2,
                ),
              ),
              child: Icon(
                Icons.bar_chart_rounded,
                color: activeCol,
                size: 30.r,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              isAr ? 'لا توجد إحصائيات بعد' : 'No analytics yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              isAr
                  ? 'ستظهر هنا المشاهدات، تفاعل العملاء، والرسوم البيانية تلقائياً بمجرد نشر أول ريل وبدء التفاعل.'
                  : 'Views, customer engagement, and performance charts will appear here once you publish your first reel.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 12.sp,
                height: 1.5,
              ),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: activeCol,
                foregroundColor: activeFg,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 11.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                isAr ? 'نشر أول ريل' : 'Publish your first reel',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.reelPublish),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardStatTile extends StatelessWidget {
  const _DashboardStatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(7.r),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9.r),
                    ),
                    child: Icon(icon, size: 16.r, color: accent),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16.r,
                    color: c.textMuted,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                value,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
