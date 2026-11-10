import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import '../presentation/cubit/privacy_cubit.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  // Official Roadik Privacy Policy sections pulled from goroadik.com/privacy-policy
  final List<Map<String, dynamic>> _officialPolicies = [
    {
      'title': '1. من هي منصة Roadik؟',
      'icon': Icons.business_rounded,
      'content':
          'Roadik هي منصة رقمية متخصصة في قطاع السيارات داخل جمهورية مصر العربية، تهدف إلى تمكين المستخدمين من استكشاف الأنشطة والخدمات والمنتجات المتعلقة بالسيارات والتواصل معها، بما يشمل الورش، المعارض، الصيانة، المنتجات، خدمات المساعدة على الطريق، والمحتوى المرئي (Reels). المسؤول عن معالجة البيانات: Roadik (info@goroadik.com).',
    },
    {
      'title': '2. نطاق سياسة الخصوصية',
      'icon': Icons.layers_rounded,
      'content':
          'تنطبق هذه السياسة على كافة البيانات التي يتم جمعها أو معالجتها من خلال موقع وتطبيقات Roadik، حسابات المستخدمين والتجار، خدمات الموقع الجغرافي (GPS)، المحتوى المرئي والمنشورات والـReels، التقييمات، وطلبات خدمات المساعدة على الطريق.',
    },
    {
      'title': '3. ما البيانات التي نقوم بجمعها؟',
      'icon': Icons.storage_rounded,
      'content':
          '• بيانات الحساب: الاسم، رقم الهاتف، البريد الإلكتروني، والصورة الشخصية.\n• بيانات الأنشطة التجارية: اسم النشاط، الفروع، ساعات العمل، والخدمات والمنتجات المقدمة.\n• بيانات الموقع الجغرافي (GPS): عند تفعيلك لصلاحية الوصول للموقع لتمكين خريطة روديك وعرض أقرب ورشة أو محطة وقود أو ونش إنقاذ إليك بدقة.\n• بيانات الاستخدام والتفاعل: المقاطع المشاهدة والريلز وعمليات البحث المفضلة.',
    },
    {
      'title': '4. كيف نستخدم بياناتك الشخصية؟',
      'icon': Icons.task_alt_rounded,
      'content':
          '• لتقديم الخدمات وإتمام طلباتك والتواصل مع مقدمي الخدمة المعتمدين.\n• لتخصيص تجربتك وعرض أقرب الأنشطة والورش والخدمات لموقعك الجغرافي.\n• لتحسين أداء واستقرار التطبيق وحمايته من أي استخدام غير قانوني.\n• للتواصل معك بشأن التحديثات أو الرد على استفسارات الدعم الفني.',
    },
    {
      'title': '5. مشاركة البيانات والجهات الخارجية',
      'icon': Icons.share_location_rounded,
      'content':
          'لا تقوم Roadik إطلاقاً ببيع أو تأجير بياناتك الشخصية لأي جهات تسويقية. يتم فقط مشاركة البيانات الضرورية (مثل رقم الهاتف والموقع الجغرافي) مع مزود الخدمة الذي تختاره بنفسك (كطلب الونش أو الصيانة أو الشراء) لتمكينه من تنفيذ الخدمة بنجاح.',
    },
    {
      'title': '6. أمن وسرية البيانات (قانون 151 لسنة 2020)',
      'icon': Icons.security_rounded,
      'content':
          'تلتزم منصة Roadik بتطبيق أحدث المعايير التقنية والتشفير المتقدم لحماية بياناتك من الوصول غير المصرح به، وذلك وفقاً لقوانين حماية البيانات الشخصية المعمول بها في جمهورية مصر العربية (بما في ذلك القانون رقم 151 لسنة 2020 ولائحته التنفيذية).',
    },
    {
      'title': '7. حقوق المستخدم والتواصل',
      'icon': Icons.contact_mail_rounded,
      'content':
          'يحق لك في أي وقت مراجعة بياناتك الشخصية، تعديلها، طلب تصحيحها، أو حذف حسابك وبياناتك عبر التطبيق أو بالتواصل المباشر مع فريق حماية البيانات عبر البريد الإلكتروني: info@goroadik.com.',
    },
  ];

  @override
  void initState() {
    super.initState();
    try {
      context.read<PrivacyCubit>().getPrivacies();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: const MainAppbar(
        title: 'سياسة الخصوصية',
        backBtn: true,
      ),
      body: BlocBuilder<PrivacyCubit, PrivacyState>(
        builder: (context, state) {
          if (state is PrivacyLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // If backend returns dynamic list, show it; otherwise show authentic Roadik policies
          final hasDynamic = state is PrivacyLoaded && state.policies.isNotEmpty;
          final displayPolicies = hasDynamic
              ? state.policies
                  .map((p) => {
                        'title': p.title,
                        'icon': Icons.privacy_tip_outlined,
                        'content': p.description,
                      })
                  .toList()
              : _officialPolicies;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header Emblem
                Center(
                  child: Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: AppColors.roadikRed.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.shield_outlined, size: 48.sp, color: AppColors.roadikRed),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'سياسة الخصوصية وحماية البيانات',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4.h),
                Text(
                  'تلتزم Roadik بحماية خصوصيتك ومعالجة بياناتك بشفافية وأمان وفقاً لأعلى المعايير القانونية.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                ),
                SizedBox(height: 20.h),

                // Policy Cards
                ...displayPolicies.map((policy) {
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
                            Icon(
                              policy['icon'] as IconData? ?? Icons.security_rounded,
                              color: AppColors.roadikRed,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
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
                        SizedBox(height: 8.h),
                        Text(
                          policy['content'] as String,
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

                // Official Legal Footer
                Center(
                  child: Text(
                    '© 2026 Roadik - روديك. جميع الحقوق محفوظة.',
                    style: TextStyle(fontSize: 10.5.sp, color: Colors.grey),
                  ),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          );
        },
      ),
    );
  }
}
