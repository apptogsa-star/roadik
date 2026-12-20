import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/more/presentation/widgets/contact_us_widgets.dart';

class ContactUsContent extends StatelessWidget {
  static const officialEmail = 'support@goroadik.com';
  static const officialPhone = '+201012345678';
  static const tiktokUrl =
      'https://www.tiktok.com/@roadik3?_r=1&_t=ZS-99rzv6DncsW';
  static const youtubeUrl =
      'https://www.youtube.com/channel/UCQELQwqGW5HG8yHTQ_YBAcg';
  static const instagramUrl = 'https://www.instagram.com/goroadik_/';
  static const facebookUrl = 'https://www.facebook.com/share/18VLfMibgx/';
  const ContactUsContent({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.messageController,
    required this.isSending,
    required this.onSend,
    required this.onEmail,
    required this.onWhatsApp,
    required this.onPhone,
    required this.onUrl,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController messageController;
  final bool isSending;
  final VoidCallback onSend;
  final ValueChanged<String> onEmail;
  final ValueChanged<String> onWhatsApp;
  final ValueChanged<String> onPhone;
  final ValueChanged<String> onUrl;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: MainAppbar(
        title: AppStringsCatalog09.contactUsTitle.tr(context),
        backBtn: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Box
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E2129)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: AppColors.roadikRed.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.headset_mic_rounded,
                      size: 36.sp,
                      color: AppColors.roadikRed,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    AppStringsCatalog10.messageRoadikTeam.tr(context),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    AppStringsCatalog09.contactUsSubtitle.tr(context),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5.sp, color: Colors.grey),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Quick Contact Row (Email, Phone, WhatsApp)
            Row(
              children: [
                ContactQuickButton(
                  icon: Icon(
                    Icons.email_rounded,
                    color: const Color(0xFF0284C7),
                    size: 22.sp,
                  ),
                  title: AppStringsCatalog10.emailChannel.tr(context),
                  subtitle: officialEmail,
                  color: const Color(0xFF0284C7),
                  onTap: () => onEmail('support@goroadik.com'),
                ),
                SizedBox(width: 8.w),
                ContactQuickButton(
                  icon: FaIcon(
                    FontAwesomeIcons.whatsapp,
                    color: const Color(0xFF16A34A),
                    size: 22.sp,
                  ),
                  title: AppStringsCatalog09.whatsapp.tr(context),
                  subtitle: AppStringsCatalog10.quickChat.tr(context),
                  color: const Color(0xFF16A34A),
                  onTap: () => onWhatsApp(officialPhone),
                ),
                SizedBox(width: 8.w),
                ContactQuickButton(
                  icon: Icon(
                    Icons.phone_in_talk_rounded,
                    color: AppColors.roadikRed,
                    size: 22.sp,
                  ),
                  title: AppStringsCatalog10.byPhone.tr(context),
                  subtitle: AppStringsCatalog10.directCall.tr(context),
                  color: AppColors.roadikRed,
                  onTap: () => onPhone(officialPhone),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Official Social Channels (TikTok, YouTube, Instagram, Facebook)
            Text(
              AppStringsCatalog04.followUsOnSocialMedia.tr(context),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 12.h),

            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // TikTok
                  ContactSocialPill(
                    icon: FontAwesomeIcons.tiktok,
                    label: AppStringsCatalog10.tiktokLabel.tr(context),
                    color: isDark ? Colors.white : Colors.black87,
                    onTap: () => onUrl(tiktokUrl),
                  ),
                  // YouTube
                  ContactSocialPill(
                    icon: FontAwesomeIcons.youtube,
                    label: AppStringsCatalog10.youtubeLabel.tr(context),
                    color: const Color(0xFFFF0000),
                    onTap: () => onUrl(youtubeUrl),
                  ),
                  // Instagram
                  ContactSocialPill(
                    icon: FontAwesomeIcons.instagram,
                    label: AppStringsCatalog10.instagramLabel.tr(context),
                    color: const Color(0xFFE1306C),
                    onTap: () => onUrl(instagramUrl),
                  ),
                  // Facebook
                  ContactSocialPill(
                    icon: FontAwesomeIcons.facebookF,
                    label: AppStringsCatalog10.facebookLabel.tr(context),
                    color: const Color(0xFF1877F2),
                    onTap: () => onUrl(facebookUrl),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Interactive Contact Form (matching goroadik.com/contact-us)
            Text(
              AppStringsCatalog10.sendDirectMessage.tr(context),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 10.h),

            // Name
            ContactInputField(
              controller: nameController,
              hint: AppStringsCatalog09.fullName.tr(context),
              icon: Icons.person_outline_rounded,
              isDark: isDark,
            ),
            SizedBox(height: 10.h),

            // Email
            ContactInputField(
              controller: emailController,
              hint: AppStringsCatalog01.emailAddress.tr(context),
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              isDark: isDark,
            ),
            SizedBox(height: 10.h),

            // Message
            ContactInputField(
              controller: messageController,
              hint: AppStringsCatalog09.messageContent.tr(context),
              icon: Icons.chat_bubble_outline_rounded,
              maxLines: 4,
              isDark: isDark,
            ),
            SizedBox(height: 16.h),

            // Send Button
            SizedBox(
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 1,
                ),
                onPressed: isSending ? null : onSend,
                child: isSending
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black87,
                        ),
                      )
                    : Text(
                        AppStringsCatalog05.sendMessageBtn.tr(context),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
              ),
            ),
            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }
}
