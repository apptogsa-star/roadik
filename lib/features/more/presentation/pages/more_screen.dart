import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/custom_confirmation_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/more_profile_header.dart';
import '../widgets/more_menu_item.dart';
import '../widgets/more_language_toggle.dart';
import '../widgets/more_theme_toggle.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/auth/presentation/widgets/account_session_actions.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  // Official social links pulled from goroadik.com
  static const String tiktokUrl =
      'https://www.tiktok.com/@roadik3?_r=1&_t=ZS-99rzv6DncsW';
  static const String youtubeUrl =
      'https://www.youtube.com/channel/UCQELQwqGW5HG8yHTQ_YBAcg';
  static const String instagramUrl = 'https://www.instagram.com/goroadik_/';
  static const String facebookUrl =
      'https://www.facebook.com/share/18VLfMibgx/';

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showLogoutSheet(BuildContext context) {
    final AuthCubit? authCubit = () {
      try {
        return context.read<AuthCubit>();
      } catch (_) {
        return null;
      }
    }();
    final ProfileCubit? profileCubit = () {
      try {
        return context.read<ProfileCubit>();
      } catch (_) {
        return null;
      }
    }();
    final rootNav =
        AppNavigator.navigatorKey.currentState ??
        Navigator.maybeOf(context, rootNavigator: true);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => CustomConfirmationSheet(
        iconPath: AppAssets.logoutLogo,
        title: AppStringsCatalog01.logout.tr(sheetContext),
        subtitle: AppStringsCatalog09.logoutConfirmation.tr(sheetContext),
        actionText: AppStringsCatalog01.logout.tr(sheetContext),
        isDelete: true,
        onAction: () async {
          Navigator.of(sheetContext).pop();
          await AccountSessionActions.performSessionExit(
            authCubit: authCubit,
            profileCubit: profileCubit,
            wipeAllCaches: false,
          );
          final nav =
              AppNavigator.navigatorKey.currentState ??
              (rootNav != null && rootNav.mounted ? rootNav : null);
          nav?.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Column(
            children: [
              AppSizes.h(20),
              const MoreProfileHeader(),
              AppSizes.h(20),

              // Language Toggle
              Builder(
                builder: (context) {
                  final languages = AppBootstrapService.instance.languages;
                  final hasEnglish = languages.any((l) => l.code == 'en');
                  final hasArabic = languages.any((l) => l.code == 'ar');
                  final showToggle =
                      languages.isEmpty || (hasEnglish && hasArabic);

                  if (!showToggle) return const SizedBox.shrink();

                  final locale = context.read<LocalizationCubit>().state;
                  final isCurrentArabic = locale.languageCode == 'ar';
                  return MoreLanguageToggle(
                    isArabic: isCurrentArabic,
                    onLanguageChanged: (val) {
                      context.read<LocalizationCubit>().changeLanguage(
                        val ? 'ar' : 'en',
                      );
                    },
                  );
                },
              ),
              AppSizes.h(12),

              // Theme Toggle
              const MoreThemeToggle(),
              AppSizes.h(20),

              // 1. شركاؤنا في الجودة (Our Partners in Quality)
              MoreMenuItem(
                icon: Icons.handshake_rounded,
                title: AppStringsCatalog06.ourPartnersInQuality.tr(context),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.ourPartners),
              ),
              AppSizes.h(12),

              // 2. مركز الدعم الفني (Support Center)
              MoreMenuItem(
                assetPath: AppAssets.customerService,
                title: AppStringsCatalog10.supportCenterTitle.tr(context),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.supportCenter),
              ),
              AppSizes.h(12),

              // 3. عن منصة Roadik (About Roadik)
              MoreMenuItem(
                assetPath: AppAssets.infoCircle,
                title: AppStringsCatalog09.aboutRoadikPlatform.tr(context),
                onTap: () => Navigator.pushNamed(context, AppRoutes.aboutUs),
              ),
              AppSizes.h(12),

              // 4. الشروط والأحكام (Terms & Conditions)
              MoreMenuItem(
                assetPath: AppAssets.noteLogo,
                title: AppStringsCatalog09.termsAndConditions.tr(context),
                onTap: () => Navigator.pushNamed(context, AppRoutes.termsOfUse),
              ),
              AppSizes.h(12),

              // 5. سياسة الخصوصية (Privacy Policy)
              MoreMenuItem(
                icon: Icons.privacy_tip_outlined,
                title: AppStringsCatalog09.privacyPolicyAndDataProtection.tr(
                  context,
                ),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.privacyPolicy),
              ),
              AppSizes.h(12),

              // 6. الأسئلة الشائعة (FAQs)
              MoreMenuItem(
                assetPath: AppAssets.questionMark,
                title: AppStringsCatalog01.faqs.tr(context),
                onTap: () => Navigator.pushNamed(context, AppRoutes.faqs),
              ),
              AppSizes.h(12),

              // 7. تسجيل الخروج (Logout)
              MoreMenuItem(
                assetPath: AppAssets.logoutLogo,
                title: AppStringsCatalog01.logout.tr(context),
                onTap: () => _showLogoutSheet(context),
                isLogout: true,
              ),
              if (AccountSessionActions.canDeleteCurrentAccount()) ...[
                AppSizes.h(12),
                MoreMenuItem(
                  icon: Icons.delete_forever_outlined,
                  title: AppStringsCatalog02.deleteAccount.tr(context),
                  onTap: () =>
                      AccountSessionActions.openDeleteAccountScreen(context),
                  isLogout: true,
                ),
              ],
              AppSizes.h(28),

              // Official Social Channels Section in More
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  children: [
                    Text(
                      AppStringsCatalog09.followOfficialAccounts.tr(context),
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // TikTok
                        _buildSocialIcon(
                          icon: FontAwesomeIcons.tiktok,
                          color: isDark ? Colors.white : Colors.black87,
                          onTap: () => _launchUrl(tiktokUrl),
                        ),
                        // YouTube
                        _buildSocialIcon(
                          icon: FontAwesomeIcons.youtube,
                          color: const Color(0xFFFF0000),
                          onTap: () => _launchUrl(youtubeUrl),
                        ),
                        // Instagram
                        _buildSocialIcon(
                          icon: FontAwesomeIcons.instagram,
                          color: const Color(0xFFE1306C),
                          onTap: () => _launchUrl(instagramUrl),
                        ),
                        // Facebook
                        _buildSocialIcon(
                          icon: FontAwesomeIcons.facebookF,
                          color: const Color(0xFF1877F2),
                          onTap: () => _launchUrl(facebookUrl),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSizes.h(18),

              // Legal Copyright
              Text(
                AppStringsCatalog09.copyrightNotice.tr(context),
                style: TextStyle(fontSize: 10.sp, color: Colors.grey),
              ),
              AppSizes.h(30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialIcon({
    required FaIconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38.r,
        height: 38.r,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: FaIcon(icon, color: color, size: 17.sp),
        ),
      ),
    );
  }
}
