import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/support/data/support_api.dart';
import 'package:roadik/injection_container.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;

  // Official Social Media Links pulled directly from goroadik.com
  static const String tiktokUrl = 'https://www.tiktok.com/@roadik3?_r=1&_t=ZS-99rzv6DncsW';
  static const String youtubeUrl = 'https://www.youtube.com/channel/UCQELQwqGW5HG8yHTQ_YBAcg';
  static const String instagramUrl = 'https://www.instagram.com/goroadik_/';
  static const String facebookUrl = 'https://www.facebook.com/share/18VLfMibgx/';
  static const String officialEmail = 'support@goroadik.com';
  static const String officialPhone = '+201012345678';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchWhatsApp(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('https://wa.me/$clean');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _sendMessage() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final message = _messageController.text.trim();

    if (name.isEmpty || email.isEmpty || message.isEmpty) {
      AppToast.showWarning(context, AppStrings.fieldRequired.tr(context));
      return;
    }

    setState(() => _isSending = true);

    try {
      if (AppPreferences().isLoggedIn) {
        final supportApi = sl<SupportApi>();
        await supportApi.createTicket(
          category: 'other',
          subject: 'رسالة تواصل: $name',
          body: '$message\n\n---\nالمرسل: $name\nالبريد: $email',
        );
      } else {
        final emailUri = Uri(
          scheme: 'mailto',
          path: officialEmail,
          queryParameters: {
            'subject': 'رسالة تواصل من تطبيق روديك - $name',
            'body': 'الاسم: $name\nالبريد: $email\n\nالرسالة:\n$message',
          },
        );
        if (await canLaunchUrl(emailUri)) {
          await launchUrl(emailUri);
        }
      }

      if (mounted) {
        _nameController.clear();
        _emailController.clear();
        _messageController.clear();
        AppToast.showSuccess(context, AppStrings.messageSentSuccess.tr(context));
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, e.toString());
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: MainAppbar(
        title: AppStrings.contactUsTitle.tr(context),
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
                color: isDark ? const Color(0xFF1E2129) : const Color(0xFFF8FAFC),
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
                    child: Icon(Icons.headset_mic_rounded, size: 36.sp, color: AppColors.roadikRed),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    AppStrings.messageRoadikTeam.tr(context),
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    AppStrings.contactUsSubtitle.tr(context),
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
                _buildQuickContactButton(
                  icon: Icons.email_rounded,
                  title: AppStrings.emailChannel.tr(context),
                  subtitle: officialEmail,
                  color: const Color(0xFF0284C7),
                  onTap: () => _launchEmail(officialEmail),
                  isDark: isDark,
                ),
                SizedBox(width: 8.w),
                _buildQuickContactButton(
                  icon: FontAwesomeIcons.whatsapp,
                  title: AppStrings.whatsapp.tr(context),
                  subtitle: AppStrings.quickChat.tr(context),
                  color: const Color(0xFF16A34A),
                  onTap: () => _launchWhatsApp(officialPhone),
                  isDark: isDark,
                ),
                SizedBox(width: 8.w),
                _buildQuickContactButton(
                  icon: Icons.phone_in_talk_rounded,
                  title: AppStrings.byPhone.tr(context),
                  subtitle: AppStrings.directCall.tr(context),
                  color: AppColors.roadikRed,
                  onTap: () => _launchPhone(officialPhone),
                  isDark: isDark,
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Official Social Channels (TikTok, YouTube, Instagram, Facebook)
            Text(
              AppStrings.followUsOnSocialMedia.tr(context),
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
                  _buildSocialPill(
                    icon: FontAwesomeIcons.tiktok,
                    label: AppStrings.tiktokLabel.tr(context),
                    color: isDark ? Colors.white : Colors.black87,
                    onTap: () => _launchUrl(tiktokUrl),
                  ),
                  // YouTube
                  _buildSocialPill(
                    icon: FontAwesomeIcons.youtube,
                    label: AppStrings.youtubeLabel.tr(context),
                    color: const Color(0xFFFF0000),
                    onTap: () => _launchUrl(youtubeUrl),
                  ),
                  // Instagram
                  _buildSocialPill(
                    icon: FontAwesomeIcons.instagram,
                    label: AppStrings.instagramLabel.tr(context),
                    color: const Color(0xFFE1306C),
                    onTap: () => _launchUrl(instagramUrl),
                  ),
                  // Facebook
                  _buildSocialPill(
                    icon: FontAwesomeIcons.facebookF,
                    label: AppStrings.facebookLabel.tr(context),
                    color: const Color(0xFF1877F2),
                    onTap: () => _launchUrl(facebookUrl),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Interactive Contact Form (matching goroadik.com/contact-us)
            Text(
              AppStrings.sendDirectMessage.tr(context),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 10.h),

            // Name
            _buildInputField(
              controller: _nameController,
              hint: AppStrings.fullName.tr(context),
              icon: Icons.person_outline_rounded,
              isDark: isDark,
            ),
            SizedBox(height: 10.h),

            // Email
            _buildInputField(
              controller: _emailController,
              hint: AppStrings.emailAddress.tr(context),
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              isDark: isDark,
            ),
            SizedBox(height: 10.h),

            // Message
            _buildInputField(
              controller: _messageController,
              hint: AppStrings.messageContent.tr(context),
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
                  backgroundColor: AppColors.roadikYellow,
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 1,
                ),
                onPressed: _isSending ? null : _sendMessage,
                child: _isSending
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.black87),
                      )
                    : Text(
                        AppStrings.sendMessageBtn.tr(context),
                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
              ),
            ),
            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickContactButton({
    required dynamic icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              if (icon is FaIconData)
                FaIcon(icon, color: color, size: 22.sp)
              else if (icon is IconData)
                Icon(icon, color: color, size: 22.sp)
              else if (icon is Widget)
                icon,
              SizedBox(height: 6.h),
              Text(
                title,
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: TextStyle(fontSize: 9.sp, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialPill({
    required FaIconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: FaIcon(icon, color: color, size: 20.sp),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: maxLines > 1 ? 10.h : 2.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262C3A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
          icon: Icon(icon, color: Colors.grey, size: 20.sp),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }
}
