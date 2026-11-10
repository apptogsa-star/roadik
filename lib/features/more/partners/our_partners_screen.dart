import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';

class PartnerItem {
  final String name;
  final String category;
  final String description;
  final String asset;
  final String tag;

  const PartnerItem({
    required this.name,
    required this.category,
    required this.description,
    required this.asset,
    required this.tag,
  });
}

class OurPartnersScreen extends StatelessWidget {
  const OurPartnersScreen({super.key});

  static const List<PartnerItem> partners = [
    PartnerItem(
      name: '3M',
      category: 'حماية وأفلام عزل PPF',
      description: 'العلامة الرائدة عالمياً في أفلام حماية الطلاء، العزل الحراري، ومواد التلميع والعناية المتطورة.',
      asset: 'assets/images/partners/3m.webp',
      tag: 'عناية وحماية',
    ),
    PartnerItem(
      name: 'Bosch - بوش',
      category: 'أنظمة إلكترونية وحساسات وقطع غيار',
      description: 'تكنولوجيا ألمانية متطورة للأنظمة الكهربائية، أجهزة الفحص، والقطع الأصلية المعتمدة عالمياً.',
      asset: 'assets/images/partners/bosch.webp',
      tag: 'أنظمة وكهرباء',
    ),
    PartnerItem(
      name: 'Michelin - ميشلان',
      category: 'إطارات فائقة الأداء والأمان',
      description: 'الريادة العالمية في صناعة الإطارات عالية التحمل والسلامة لجميع فئات المركبات في مختلف الظروف.',
      asset: 'assets/images/partners/michelin.webp',
      tag: 'إطارات وتماسك',
    ),
    PartnerItem(
      name: 'Castrol - كاسترول',
      category: 'زيوت وسوائل المحركات التخليقية',
      description: 'حماية متطورة لمحركات السيارات الحديثة معززة بأحدث تقنيات مقاومة الاحتكاك تحت أقصى درجات الحرارة.',
      asset: 'assets/images/partners/castrol.webp',
      tag: 'زيوت ومحركات',
    ),
    PartnerItem(
      name: 'Mobil 1 - موبيل 1',
      category: 'زيوت تخليقية بالكامل 100%',
      description: 'الزيت المعتمد رسمياً لكبرى الشركات العالمية وسيارات السباق لأقصى درجات حماية ونظافة المحرك.',
      asset: 'assets/images/partners/mobil1.webp',
      tag: 'زيوت ومحركات',
    ),
    PartnerItem(
      name: 'Varta - فارتا',
      category: 'بطاريات السيارات الألمانية وتقنيات AGM',
      description: 'الطاقة المعتمدة لأنظمة Start-Stop وأحدث السيارات الهجينة مع أطول عمر تشغيلي وأعلى اعتمادية.',
      asset: 'assets/images/partners/partner6.webp',
      tag: 'بطاريات وطاقة',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      appBar: const MainAppbar(
        title: 'شركاؤنا في الجودة',
        backBtn: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Hero Banner (Authentic Web Style)
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1E2430),
                    Color(0xFF12151D),
                  ],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: const Color(0xFF2A3242), width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: AppColors.roadikYellow.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: FaIcon(
                          FontAwesomeIcons.award,
                          color: AppColors.roadikYellow,
                          size: 20.sp,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        'شركاؤنا في الجودة والاعتمادية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    'نحرص في روديك على التعاون مع كبرى الشركات والتوكيلات العالمية المعتمدة لضمان تقديم أعلى معايير الجودة والأمان لمركبتك.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.sp,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Section Subheader
            Row(
              children: [
                Container(
                  width: 4.w,
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: AppColors.roadikYellow,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  'التوكيلات والعلامات المعتمدة',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),

            // Partners List (Matches Web Card Design)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: partners.length,
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final p = partners[index];

                return Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14171E),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: const Color(0xFF262C3A),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Partner Logo Container
                      Container(
                        width: 90.w,
                        height: 64.h,
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C222D),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Center(
                          child: Image.asset(
                            p.asset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.business_rounded,
                              size: 30.sp,
                              color: AppColors.roadikYellow,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 14.w),

                      // Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p.name,
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                    color: AppColors.roadikYellow.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    p.tag,
                                    style: TextStyle(
                                      fontSize: 9.5.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.roadikYellow,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              p.category,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.roadikRed,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              p.description,
                              style: TextStyle(
                                fontSize: 10.5.sp,
                                color: Colors.grey.shade400,
                                height: 1.35,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }
}
