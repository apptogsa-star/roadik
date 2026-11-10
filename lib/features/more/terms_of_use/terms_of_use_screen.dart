import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  final List<Map<String, dynamic>> _termsSections = const [
    {
      'title': 'أولاً: تعريف أطراف الاتفاقية',
      'icon': Icons.groups_rounded,
      'content':
          '• المنصة (أو نحن): تطبيق وموقع Roadik، وهي منصة رقمية تعمل كوسيط تقني يربط بين طالبي الخدمات والمنتجات وبين مقدمي الخدمات والورش والشركات وملاك السيارات.\n• العميل (المستخدم): أي فرد أو جهة تستخدم المنصة لتصفح المحتوى، مشاهدة الريلز، أو طلب خدمات (صيانة، ونش إنقاذ، وقود، شراء سيارات أو قطع غيار).\n• مزود الخدمة: أي ورشة، مركز صيانة، فني، ونش، أو تاجر يعرض خدماته ومنتجاته عبر منصة Roadik.',
    },
    {
      'title': 'ثانياً: شروط الاستخدام وإخلاء المسؤولية',
      'icon': Icons.verified_user_rounded,
      'content':
          '• طبيعة الخدمة (إخلاء المسؤولية): منصة Roadik هي مساحة رقمية ووسيط تقني. المنصة لا تملك الخدمات أو المنتجات المعروضة، والمسؤولية التجارية والفنية تقع على عاتق طرفي المعاملة (العميل ومزود الخدمة).\n• الحساب والأمان: يلتزم المستخدم بتقديم بيانات صحيحة ومحدثة عند التسجيل (الاسم، الهاتف، البريد)، ويتحمل المسؤولية الكاملة عن حسابه.\n• الملكية الفكرية: جميع المحتويات المرئية، الفيديوهات (Reels)، النصوص، والشعارات هي ملك حصري لـ Roadik، ولا يحق إعادة استخدامها خارج المنصة دون إذن كتابي.\n• حق الحظر والتعديل: تحتفظ المنصة بالحق في حظر أي حساب يخالف السياسات أو يسيء استخدام خدمات المساعدة على الطريق.',
    },
    {
      'title': 'ثالثاً: سياسة الخصوصية وحماية البيانات',
      'icon': Icons.security_rounded,
      'content':
          '• البيانات المجمعة: نقوم بجمع البيانات الضرورية لتقديم الخدمة (بيانات التسجيل الأساسية، وبيانات الموقع الجغرافي GPS لخدمات الخريطة والمساعدة الفورية على الطريق).\n• سرية البيانات: تتعهد المنصة بحماية بياناتك الشخصية وعدم بيعها أو مشاركتها مع أي جهات تسويقية خارجية، باستثناء مزود الخدمة الذي تطلبه بنفسك لتنفيذ الخدمة (كالونش أو الصيانة).\n• أمن المعلومات: نطبق معايير تقنية متقدمة لحماية بياناتك من أي وصول غير مصرح به.',
    },
    {
      'title': 'رابعاً: سياسة المعاملات والمساعدة على الطريق',
      'icon': Icons.car_crash_rounded,
      'content':
          '• طلب العروض والخدمات: العروض المقدمة من الشركات والورش عبر المنصة هي عروض تقديرية تخضع للاتفاق والفحص الفعلي للمركبة.\n• خدمات الطوارئ على الطريق: يلتزم العميل بالتواجد بجانب المركبة عند طلب خدمة طوارئ (سحب ونش، شحن بطارية، توصيل وقود) وتقديم تفاصيل دقيقة عن حالة العطل والموقع الجغرافي.',
    },
    {
      'title': 'خامساً: القانون الواجب التطبيق وفض النزاعات',
      'icon': Icons.gavel_rounded,
      'content':
          'تخضع هذه الشروط والسياسات وتُفسر وفقاً للقوانين واللوائح المعمول بها في جمهورية مصر العربية. وفي حال حدوث أي نزاع (لا قدر الله)، يسعى الأطراف لحله ودياً، وفي حال تعذر ذلك، يتم اللجوء إلى الجهات القضائية المختصة.\n\nلأي استفسار أو شكوى، يمكنك دائماً التواصل معنا عبر البريد الإلكتروني: info@goroadik.com أو عبر صفحة تواصل معنا.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: const MainAppbar(
        title: 'الشروط والأحكام',
        backBtn: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Badge
            Center(
              child: Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.roadikYellow.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.gavel_rounded, size: 48.sp, color: const Color(0xFFD97706)),
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'شروط وأحكام استخدام منصة Roadik',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4.h),
            Text(
              'يرجى قراءة هذه الشروط بعناية قبل استخدام المنصة أو طلب الخدمات.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.sp, color: Colors.grey),
            ),
            SizedBox(height: 20.h),

            // Terms Sections Cards
            ..._termsSections.map((sec) {
              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.15),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(sec['icon'] as IconData, color: AppColors.roadikRed, size: 20.sp),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            sec['title'] as String,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      sec['content'] as String,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: isDark ? Colors.white70 : Colors.black87,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              );
            }),
            SizedBox(height: 16.h),

            // Footer
            Center(
              child: Text(
                '© 2026 Roadik - روديك. جميع الحقوق محفوظة.',
                style: TextStyle(fontSize: 10.5.sp, color: Colors.grey),
              ),
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }
}
