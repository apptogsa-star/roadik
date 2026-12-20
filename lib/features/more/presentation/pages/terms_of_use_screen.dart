import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  final List<Map<String, dynamic>> _termsSections = const [
    {
      'title': 'أولاً: تعريف أطراف الاتفاقية والمنصة',
      'icon': Icons.groups_rounded,
      'content':
          '• منصة Roadik (أو نحن): تطبيق وموقع رقمي متخصص في قطاع السيارات بجمهورية مصر العربية، يعمل كوسيط تقني يربط بين طالبي الخدمات ومشتري المنتجات وبين مزودي الخدمات والورش والتجار وملاك السيارات.\n• العميل (المستخدم): أي فرد أو جهة تسجل وتستخدم المنصة لتصفح المحتوى، استعراض الريلز، البحث على الخريطة، أو طلب خدمات (صيانة، ونش إنقاذ، وقود، قطع غيار، شراء سيارات).\n• مزود الخدمة والتاجر (Provider / Merchant): أي ورشة، مركز صيانة، فني، سائق ونش إنقاذ، معرض سيارات، أو تاجر قطع غيار يعرض خدماته ومنتجاته عبر منصة Roadik.',
    },
    {
      'title': 'ثانياً: التزامات المستخدم والعميل',
      'icon': Icons.person_outline_rounded,
      'content':
          '• الأهلية القانونية: يقر المستخدم ببلوغه السن القانوني وأهليته الكاملة للتعاقد واستخدام خدمات المنصة.\n• صحة البيانات: يلتزم المستخدم بإدخال بيانات حقيقية ومحدثة عند التسجيل (الاسم، رقم الهاتف، والبريد الإلكتروني)، ويتحمل المسؤولية القانونية الكاملة عن أي استخدام لحسابه.\n• الاستخدام المشروع: يحظر استخدام التطبيق في أي أعمال احتيالية أو تخريبية أو انتهاك لحقوق الملكية الفكرية أو مخالفة القوانين المصرية السارية.',
    },
    {
      'title':
          'ثالثاً: التزامات وضوابط مزودي الخدمات والتجار (Providers & Merchants)',
      'icon': Icons.storefront_rounded,
      'content':
          '• التراخيص وجودة الخدمة: يلتزم مزود الخدمة والتاجر بحيازة كافة التراخيص والموافقات القانونية لمزاولة نشاطه وتقديم خدمات وفحص سيارات على أعلى معايير الجودة والأمانة المهنية.\n• دقة الأسعار والعروض: يلتزم المزود بعرض أسعار حقيقية وواضحة لخدماته وقطعه، والوفاء بالمواعيد المتفق عليها مع العميل.\n• سرية بيانات العملاء: يحظر على مزود الخدمة استخدام أو تسريب أرقام أو بيانات العملاء التي تصل إليه خارج إطار تنفيذ الخدمة المتفق عليها.\n• الامتثال للمعايير: يحق للمنصة إيقاف أو حظر أي حساب مزود خدمة يثبت عدم جودة خدماته، أو التلاعب في الأسعار، أو تلقي شكاوى متكررة من العملاء.',
    },
    {
      'title':
          'رابعاً: خدمات المساعدة الطارئة على الطريق (Roadside Assistance)',
      'icon': Icons.car_crash_rounded,
      'content':
          '• تحديد الموقع الدقيق: عند طلب خدمات الطوارئ (ونش إنقاذ، شحن بطارية، تغيير إطار، توصيل وقود)، يلتزم العميل بتفعيل الـ GPS والتأكد من صحة موقعه على خريطة روديك.\n• التواجد بجانب المركبة: يلتزم طالب الخدمة بالتواجد الفعلي بجانب المركبة وتقديم إثبات ملكية أو تفويض سارٍ عند حضور ونش الإنقاذ أو الفني لتفادي أي شبهات قانونية.\n• تقدير المسافات والأسعار: رسوم خدمات الإنقاذ وسحب السيارات تحتسب بناءً على المسافة ونوع المركبة وطبيعة العطل، ويتم إيضاحها قبل أو أثناء تأكيد الطلب.',
    },
    {
      'title': 'خامساً: المحتوى المرئي والريلز والملكية الفكرية',
      'icon': Icons.video_collection_rounded,
      'content':
          '• محتوى الريلز: يسمح بمشاركة المحتوى المرئي الهادف والمختص بالسيارات وصيانتها ومراجعاتها. يحظر نشر أي محتوى مخالف للآداب العامة، أو محتوى مضلل، أو ينتهك حقوق الغير.\n• حقوق ملكية Roadik: كافة الشعارات، التصاميم، النصوص، البرمجيات، والعلامات التجارية لـ Roadik هي ملك حصري لها ومحمية بموجب قوانين حماية الملكية الفكرية.',
    },
    {
      'title': 'سادساً: طبيعة الوساطة التقنية وإخلاء المسؤولية',
      'icon': Icons.gavel_rounded,
      'content':
          '• منصة Roadik هي وسيط تقني يسهل الربط والاتصال وعرض المنتجات والخدمات. لا تعتبر المنصة طرفاً في عقد البيع أو تنفيذ الصيانة، وتقع المسؤولية الفنية المباشرة على مزود الخدمة والعميل.\n• تسعى Roadik دائماً لمراقبة جودة المزودين والتدخل لفض أي نزاع ودياً عبر مركز الدعم الفني وخدمة العملاء لضمان أفضل تجربة لجميع الأطراف.',
    },
    {
      'title': 'سابعاً: القانون الواجب التطبيق وفض النزاعات والتواصل',
      'icon': Icons.security_rounded,
      'content':
          'تخضع هذه الشروط وتُفسر وفقاً للقوانين واللوائح المعمول بها في جمهورية مصر العربية.\nفي حال وجود أي استفسار أو شكوى بخصوص الشروط أو التعامل مع أي مزود خدمة، يمكنك فتح تذكرة عبر قسم الدعم الفني بالتطبيق، أو مراسلتنا مباشرة عبر البريد الإلكتروني: info@goroadik.com.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStringsCatalog02.termsOfUse.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Official Roadik Brand Header
              Center(
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/branding/roadik_logo_yellow.png',
                      height: 52.h,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'طريقك لعالم السيارات ... يبدأ من هنا',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed,
                        letterSpacing: 0.2,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: (isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: (isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed)
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Icon(
                                Icons.verified_user_rounded,
                                size: 15.sp,
                                color: isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                              ),
                            ),
                            const WidgetSpan(child: SizedBox(width: 6)),
                            TextSpan(
                              text: 'وثيقة الشروط والأحكام المعتمدة 2026',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF18181B),
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              Text(
                AppStringsCatalog09.termsAndConditions.tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'القواعد والضوابط المنظمة للمستخدمين ومزودي الخدمات في منصة روديك',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  color: isDark ? Colors.white60 : Colors.black54,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 20.h),

              // Terms Sections Cards
              ..._termsSections.map((sec) {
                return Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF18181B) : Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF27272A)
                          : const Color(0xFFE2E8F0),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.2 : 0.04,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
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
                              color: (isDark
                                      ? AppColors.roadikYellow
                                      : AppColors.roadikRed)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Icon(
                              sec['icon'] as IconData,
                              color: isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed,
                              size: 19.sp,
                            ),
                          ),
                          SizedBox(width: 10.w),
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
                          fontSize: 12.sp,
                          color: isDark ? Colors.white70 : Colors.black87,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              SizedBox(height: 14.h),

              // Bottom Confirmation Button
              SizedBox(
                height: 46.h,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 20,
                  ),
                  label: Text(
                    'قرأت وفهمت الشروط والأحكام',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Official Footer
              Center(
                child: Text(
                  'جميع الحقوق محفوظة © ${DateTime.now().year} Roadik Inc.',
                  style: TextStyle(fontSize: 10.5.sp, color: Colors.grey),
                ),
              ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}
