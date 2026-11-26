import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';

// ─── Data ────────────────────────────────────────────────────────────────────

class _Partner {
  final String name;
  final String nameEn;
  final String category;
  final String categoryEn;
  final String asset;

  const _Partner({
    required this.name,
    required this.nameEn,
    required this.category,
    required this.categoryEn,
    required this.asset,
  });

  String localName(BuildContext ctx) =>
      Localizations.localeOf(ctx).languageCode == 'en' ? nameEn : name;

  String localCategory(BuildContext ctx) =>
      Localizations.localeOf(ctx).languageCode == 'en' ? categoryEn : category;
}

const _partners = [
  _Partner(
    name: '3M',
    nameEn: '3M',
    category: 'حماية وعناية',
    categoryEn: 'Protection & Care',
    asset: 'assets/images/partners/3m.webp',
  ),
  _Partner(
    name: 'بوش',
    nameEn: 'Bosch',
    category: 'أنظمة وكهرباء',
    categoryEn: 'Systems & Electrical',
    asset: 'assets/images/partners/bosch.webp',
  ),
  _Partner(
    name: 'ميشلان',
    nameEn: 'Michelin',
    category: 'إطارات وأمان',
    categoryEn: 'Tires & Safety',
    asset: 'assets/images/partners/michelin.webp',
  ),
  _Partner(
    name: 'كاسترول',
    nameEn: 'Castrol',
    category: 'زيوت ومحركات',
    categoryEn: 'Oils & Engines',
    asset: 'assets/images/partners/castrol.webp',
  ),
  _Partner(
    name: 'موبيل 1',
    nameEn: 'Mobil 1',
    category: 'زيوت تخليقية',
    categoryEn: 'Synthetic Oils',
    asset: 'assets/images/partners/mobil1.webp',
  ),
  _Partner(
    name: 'فارتا',
    nameEn: 'Varta',
    category: 'بطاريات وطاقة',
    categoryEn: 'Batteries & Power',
    asset: 'assets/images/partners/partner6.webp',
  ),
];

// ─── Benefits data ────────────────────────────────────────────────────────────

const _benefits = [
  (icon: Icons.verified_rounded,       label: 'جودة معتمدة عالمياً'),
  (icon: Icons.shield_rounded,          label: 'ضمان شامل'),
  (icon: Icons.public_rounded,          label: 'علامات عريقة'),
  (icon: Icons.support_agent_rounded,   label: 'دعم متخصص'),
];

// ─── Screen ───────────────────────────────────────────────────────────────────

class OurPartnersScreen extends StatelessWidget {
  const OurPartnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const bg        = Color(0xFF090A0E);
    const surface   = Color(0xFF13161F);
    const border    = Color(0xFF1E2230);

    return Scaffold(
      backgroundColor: bg,
      appBar: MainAppbar(
        title: AppStrings.ourPartnersTitle.tr(context),
        backBtn: true,
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: 40.h),
        children: [
          // ── Hero ──────────────────────────────────────────────────────────
          _buildHero(context),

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
                    color: AppColors.roadikYellow,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    AppStrings.authorizedBrandsAgencies.tr(context),
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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
              itemBuilder: (ctx, i) => _PartnerCard(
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
                    AppStrings.ourPartnersSubtitle.tr(context),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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
                    children: _benefits.map((b) => _BenefitTile(
                      icon: b.icon,
                      label: b.label,
                      border: border,
                    )).toList(),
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
  Widget _buildHero(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 28.h, 20.w, 28.h),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF16191F), Color(0xFF0C0E14)],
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
              color: AppColors.roadikYellow.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: AppColors.roadikYellow.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.workspace_premium_rounded,
                    color: AppColors.roadikYellow, size: 14.sp),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    AppStrings.ourPartnersInQuality.tr(context),
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.roadikYellow,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          // Headline
          Text(
            AppStrings.authorizedBrandsAgencies.tr(context),
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.25,
            ),
          ),
          SizedBox(height: 8.h),

          // Sub
          Text(
            AppStrings.partnersMissionStatement.tr(context),
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.white54,
              height: 1.6,
            ),
          ),

          SizedBox(height: 20.h),

          // Stats row
          Row(
            children: [
              _StatChip(value: '${_partners.length}', label: 'شريك معتمد'),
              SizedBox(width: 10.w),
              _StatChip(value: '100%', label: 'أصلي ومعتمد'),
              SizedBox(width: 10.w),
              _StatChip(value: '24/7', label: 'متاح دائماً'),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Partner logo card ────────────────────────────────────────────────────────

class _PartnerCard extends StatelessWidget {
  final _Partner partner;
  final Color surface;
  final Color border;

  const _PartnerCard({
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
                  color: AppColors.roadikYellow,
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
                  partner.localName(context),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 2.h),
                Text(
                  partner.localCategory(context),
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: AppColors.roadikYellow,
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

class _StatChip extends StatelessWidget {
  final String value;
  final String label;

  const _StatChip({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1D26),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: const Color(0xFF262C3A)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.roadikYellow,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.sp,
                color: Colors.white54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Benefit tile ─────────────────────────────────────────────────────────────

class _BenefitTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color border;

  const _BenefitTile({
    required this.icon,
    required this.label,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1118),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.roadikYellow, size: 15.sp),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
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
