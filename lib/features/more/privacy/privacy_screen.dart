import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/injection_container.dart';
import '../presentation/cubit/privacy_cubit.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final PrivacyCubit? cubit;

  const PrivacyPolicyScreen({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    PrivacyCubit? activeCubit = cubit;
    if (activeCubit == null) {
      try {
        activeCubit = context.read<PrivacyCubit>();
      } catch (_) {
        if (sl.isRegistered<PrivacyCubit>()) {
          activeCubit = sl<PrivacyCubit>()..getPrivacies();
        }
      }
    }

    if (activeCubit != null) {
      return BlocProvider.value(
        value: activeCubit,
        child: const _PrivacyPolicyBlocView(),
      );
    }
    return const _PrivacyPolicyStaticView();
  }
}

final List<Map<String, dynamic>> _kOfficialPolicies = [
  {
    'title': '1. من هي منصة Roadik؟',
    'icon': Icons.business_rounded,
    'content':
        'Roadik هي منصة رقمية متخصصة في قطاع السيارات داخل جمهورية مصر العربية، تهدف إلى تمكين المستخدمين من استكشاف الأنشطة والخدمات والمنتجات المتعلقة بالسيارات والتواصل معها، بما يشمل الورش، المعارض، مراكز الصيانة، المنتجات، خدمات المساعدة على الطريق، والمحتوى المرئي (Reels). المسؤول عن معالجة البيانات: Roadik (info@goroadik.com).',
  },
  {
    'title': '2. نطاق سياسة الخصوصية',
    'icon': Icons.layers_rounded,
    'content':
        'تنطبق هذه السياسة على كافة البيانات التي يتم جمعها أو معالجتها من خلال موقع وتطبيقات Roadik، حسابات المستخدمين والعملاء، وحسابات مزودي الخدمة والتجار (Service Providers & Merchants)، خدمات الموقع الجغرافي (GPS)، المحتوى المرئي والـReels، التقييمات، وطلبات خدمات المساعدة على الطريق.',
  },
  {
    'title': '3. ما البيانات التي نقوم بجمعها؟',
    'icon': Icons.storage_rounded,
    'content':
        '• بيانات الحساب للمستخدمين: الاسم، رقم الهاتف، البريد الإلكتروني، والصورة الشخصية.\n• بيانات مزودي الخدمة والأنشطة التجارية (Providers): الاسم التجاري، السجل أو بطاقة العمل، الفروع والمواقع الجغرافية، ساعات العمل، وقائمة الخدمات والمنتجات والأسعار المعروضة.\n• بيانات الموقع الجغرافي (GPS): عند تفعيلك لصلاحية الوصول للموقع لتمكين خريطة روديك وعرض أقرب ورشة أو محطة وقود أو ونش إنقاذ إليك بدقة.\n• بيانات الاستخدام والتفاعل: المقاطع المشاهدة والريلز وعمليات البحث المفضلة.',
  },
  {
    'title': '4. خصوصية والتزامات مزودي الخدمة والتجار (Providers Policy)',
    'icon': Icons.storefront_rounded,
    'content':
        '• معالجة بيانات العملاء: يلتزم مزود الخدمة (الورشة، مركز الصيانة، سائق الونش، أو المعرض) بالحفاظ التام على سرية بيانات العميل التي يحصل عليها لتنفيذ الخدمة، ويحظر عليه استغلالها تسويقياً خارج إطار المعاملة المحددة.\n• شفافية البيانات: يلتزم مزود الخدمة بتقديم بيانات ومعلومات صحيحة ومحدثة عن خدماته وأسعاره وتراخيصه الرسمية.\n• حماية بيانات المبيعات: تحرص المنصة على تأمين سجلات فواتير ومعاملات التجار والمزودين وحمايتها عبر خوادم مشفرة.',
  },
  {
    'title': '5. كيف نستخدم بياناتك الشخصية؟',
    'icon': Icons.task_alt_rounded,
    'content':
        '• لتقديم الخدمات وإتمام طلباتك والتواصل مع مقدمي الخدمة المعتمدين وتتبع مسارات الخدمة.\n• لتخصيص تجربتك وعرض أقرب الأنشطة والورش والخدمات لموقعك الجغرافي.\n• لتحسين أداء واستقرار التطبيق وحمايته من أي استخدام غير قانوني أو احتيالي.\n• للتواصل معك بشأن التحديثات أو الرد على استفسارات وتذاكر الدعم الفني.',
  },
  {
    'title': '6. مشاركة البيانات والجهات الخارجية',
    'icon': Icons.share_location_rounded,
    'content':
        'لا تقوم Roadik إطلاقاً ببيع أو تأجير بياناتك الشخصية لأي جهات تسويقية خارجية. يتم فقط مشاركة البيانات الضرورية (مثل رقم الهاتف والموقع الجغرافي) مع مزود الخدمة الذي تختاره بنفسك (كطلب الونش أو الصيانة أو الشراء) لتمكينه من تنفيذ الخدمة بنجاح.',
  },
  {
    'title': '7. أمن وسرية البيانات (قانون 151 لسنة 2020)',
    'icon': Icons.security_rounded,
    'content':
        'تلتزم منصة Roadik بتطبيق أحدث المعايير التقنية والتشفير المتقدم لحماية بياناتك من الوصول غير المصرح به، وذلك وفقاً لقوانين حماية البيانات الشخصية المعمول بها في جمهورية مصر العربية (بما في ذلك القانون رقم 151 لسنة 2020 ولائحته التنفيذية).',
  },
  {
    'title': '8. حقوق المستخدم والتاجر والتواصل',
    'icon': Icons.contact_mail_rounded,
    'content':
        'يحق لأي مستخدم أو مزود خدمة في أي وقت مراجعة بياناته، تعديلها، طلب تصحيحها، أو حذف حسابه وبياناته عبر التطبيق أو بالتواصل المباشر مع فريق حماية البيانات عبر البريد الإلكتروني: info@goroadik.com.',
  },
];

Widget _buildPrivacyContent(BuildContext context, List<Map<String, dynamic>> displayPolicies) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return SingleChildScrollView(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Official Roadik Brand Lockup Header
        Center(
          child: Column(
            children: [
              Image.asset(
                'assets/images/branding/roadik_logo_yellow.png',
                height: 48.h,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: AppColors.roadikYellow.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.roadikYellow.withValues(alpha: 0.3)),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(Icons.verified_user_rounded, size: 14.sp, color: AppColors.roadikYellow),
                      ),
                      const WidgetSpan(child: SizedBox(width: 5)),
                      TextSpan(
                        text: 'وثيقة الخصوصية وحماية البيانات المعتمدة',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF18181B),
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
        SizedBox(height: 12.h),
        Text(
          AppStrings.privacyPolicyAndDataProtection.tr(context),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16.5.sp,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'ملتزمون بحماية خصوصيتك وبيانات مركبتك وفقاً للقوانين المصرية',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5.sp,
            color: isDark ? Colors.white60 : Colors.black54,
          ),
        ),
        SizedBox(height: 20.h),

        // Policy Cards
        ...displayPolicies.map((policy) {
          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF18181B) : Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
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
                        color: AppColors.roadikYellow.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        policy['icon'] as IconData? ?? Icons.privacy_tip_outlined,
                        color: AppColors.roadikYellow,
                        size: 18.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        policy['title'] as String,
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
                  policy['content'] as String,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: isDark ? Colors.white70 : Colors.black87,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          );
        }),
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
  );
}

class _PrivacyPolicyBlocView extends StatelessWidget {
  const _PrivacyPolicyBlocView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStrings.privacyPolicy.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: BlocBuilder<PrivacyCubit, PrivacyState>(
        builder: (context, state) {
          if (state is PrivacyLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final hasDynamic = state is PrivacyLoaded && state.policies.isNotEmpty;
          final displayPolicies = hasDynamic
              ? state.policies
                  .map((p) => {
                        'title': p.title,
                        'icon': Icons.privacy_tip_outlined,
                        'content': p.description,
                      })
                  .toList()
              : _kOfficialPolicies;

          return _buildPrivacyContent(context, displayPolicies);
        },
      ),
    );
  }
}

class _PrivacyPolicyStaticView extends StatelessWidget {
  const _PrivacyPolicyStaticView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStrings.privacyPolicy.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: _buildPrivacyContent(context, _kOfficialPolicies),
    );
  }
}
