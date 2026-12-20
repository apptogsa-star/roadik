import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../utils/chat_thread_labels.dart';

Future<bool?> confirmChatStatus(BuildContext context, String status) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ChatThreadLabels.action(context, status)),
        content: Text(AppStringsCatalog07.closeLeadConfirmNotice.tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStringsCatalog07.back.tr(context)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStringsCatalog02.confirm.tr(context)),
          ),
        ],
      ),
    );
