import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/more/partners/data/partner.dart';
import 'package:roadik/features/more/partners/presentation/widgets/our_partner_widgets.dart';
import 'package:roadik/features/more/partners/presentation/widgets/our_partners_hero.dart';

// ─── Data ────────────────────────────────────────────────────────────────────

const _partners = [
  Partner(
    name: '3M',
    nameEn: '3M',
    category: 'حماية وعناية',
    categoryEn: 'Protection & Care',
    asset: 'assets/images/partners/3m.webp',
  ),
  Partner(
    name: 'بوش',
    nameEn: 'Bosch',
    category: 'أنظمة وكهرباء',
    categoryEn: 'Systems & Electrical',
    asset: 'assets/images/partners/bosch.webp',
  ),
  Partner(
    name: 'ميشلان',
    nameEn: 'Michelin',
    category: 'إطارات وأمان',
    categoryEn: 'Tires & Safety',
    asset: 'assets/images/partners/michelin.webp',
  ),
  Partner(
    name: 'كاسترول',
    nameEn: 'Castrol',
    category: 'زيوت ومحركات',
    categoryEn: 'Oils & Engines',
    asset: 'assets/images/partners/castrol.webp',
  ),
  Partner(
    name: 'موبيل 1',
    nameEn: 'Mobil 1',
    category: 'زيوت تخليقية',
    categoryEn: 'Synthetic Oils',
    asset: 'assets/images/partners/mobil1.webp',
  ),
  Partner(
    name: 'فارتا',
    nameEn: 'Varta',
    category: 'بطاريات وطاقة',
    categoryEn: 'Batteries & Power',
    asset: 'assets/images/partners/partner6.webp',
  ),
];

// ─── Benefits data ────────────────────────────────────────────────────────────

const _benefits = [
  (icon: Icons.verified_rounded, label: 'جودة معتمدة عالمياً'),
  (icon: Icons.shield_rounded, label: 'ضمان شامل'),
  (icon: Icons.public_rounded, label: 'علامات عريقة'),
  (icon: Icons.support_agent_rounded, label: 'دعم متخصص'),
];

// ─── Screen ───────────────────────────────────────────────────────────────────

class OurPartnersScreen extends StatelessWidget {
  const OurPartnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bg = c.bg;
    final surface = c.surface;
    final border = c.border;
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;

    return Scaffold(
      backgroundColor: bg,
      appBar: MainAppbar(
        title: AppStringsCatalog09.ourPartnersTitle.tr(context),
        backBtn: true,
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: 40.h),
        children: [
          // ── Hero ──────────────────────────────────────────────────────────
          OurPartnersHero(partnerCount: _partners.length),

          SizedBox(height: 28.h),

          // ── Section label ─────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Row(
              children: [
                Container(
                  width: 3.w,
                  height: 18.h,
                  decoration: BoxDecoration(
                    color: activeCol,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    AppStringsCatalog02.authorizedBrandsAgencies.tr(context),
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // ── 3-column logo grid ─────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
                childAspectRatio: 0.9,
              ),
              itemCount: _partners.length,
              itemBuilder: (ctx, i) => PartnerCard(
                partner: _partners[i],
                surface: surface,
                border: border,
              ),
            ),
          ),

          SizedBox(height: 32.h),

          // ── Why us ────────────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStringsCatalog09.ourPartnersSubtitle.tr(context),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10.h,
                    crossAxisSpacing: 10.w,
                    childAspectRatio: 3.4,
                    children: _benefits
                        .map(
                          (b) => PartnerBenefitTile(
                            icon: b.icon,
                            label: b.label,
                            border: border,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Hero ───────────────────────────────────────────────────────────────────
}
