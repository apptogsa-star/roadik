import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:roadik/features/support/domain/repositories/support_repository.dart';
import 'package:roadik/features/more/presentation/pages/contact_us_content.dart';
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
      AppToast.showWarning(
        context,
        AppStringsCatalog09.fieldRequired.tr(context),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      if (AppPreferences().isLoggedIn) {
        final supportRepository = sl<SupportRepository>();
        await supportRepository.createTicket(
          category: 'other',
          subject: 'رسالة تواصل: $name',
          body: '$message\n\n---\nالمرسل: $name\nالبريد: $email',
        );
      } else {
        final emailUri = Uri(
          scheme: 'mailto',
          path: ContactUsContent.officialEmail,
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
        AppToast.showSuccess(
          context,
          AppStringsCatalog09.messageSentSuccess.tr(context),
        );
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
  Widget build(BuildContext context) => ContactUsContent(
    nameController: _nameController,
    emailController: _emailController,
    messageController: _messageController,
    isSending: _isSending,
    onSend: _sendMessage,
    onEmail: _launchEmail,
    onWhatsApp: _launchWhatsApp,
    onPhone: _launchPhone,
    onUrl: _launchUrl,
  );
}
