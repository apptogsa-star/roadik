import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/chat_location_strings.dart';

Future<bool> confirmLocationDraftReplacement(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ChatLocationStrings.replace.tr(context)),
        content: Text(ChatLocationStrings.replaceHint.tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(ChatLocationStrings.cancel.tr(context)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(ChatLocationStrings.replace.tr(context)),
          ),
        ],
      ),
    ) ??
    false;
