import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'chat_contact_guard.dart';

class ChatThreadLabels {
  static String error(BuildContext context, Object error) {
    final status = error is DioException
        ? error.response?.statusCode
        : error is ApiException
        ? error.statusCode
        : null;
    if (status != null && status >= 500) {
      return ChatContactGuard.errorMessage(context, error);
    }
    if (error is DioException) {
      final response = error.response?.data;
      if (response is Map && response['message'] != null) {
        return response['message'].toString();
      }
      final code = error.response?.statusCode;
      if (code == 403) {
        return AppStringsCatalog07.noChatPermission.tr(context);
      }
      if (code == 404) {
        return AppStringsCatalog07.chatUnavailableCurrently.tr(context);
      }
      if (code == 429) {
        return AppStringsCatalog07.tooManyMessagesSent.tr(context);
      }
      return AppStringsCatalog07.connectionErrorCheckInternet.tr(context);
    }
    return error.toString().replaceFirst('Bad state: ', '');
  }

  static String status(BuildContext context, String status) => switch (status) {
    'new' => AppStringsCatalog07.leadStatusSent.tr(context),
    'contacted' => AppStringsCatalog07.leadStatusContacted.tr(context),
    'negotiating' => AppStringsCatalog02.leadStatusNegotiating.tr(context),
    'won' => AppStringsCatalog06.completed.tr(context),
    'lost' => AppStringsCatalog07.leadStatusLost.tr(context),
    'spam' => AppStringsCatalog07.leadActionSpam.tr(context),
    _ => status,
  };

  static String action(BuildContext context, String status) => switch (status) {
    'won' => AppStringsCatalog07.leadActionWon.tr(context),
    'lost' => AppStringsCatalog07.leadActionLost.tr(context),
    'spam' => AppStringsCatalog07.leadActionSpam.tr(context),
    _ => AppStringsCatalog07.closeChatAction.tr(context),
  };

  static String time(DateTime? dateTime) {
    if (dateTime == null) return '';
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${dateTime.hour >= 12 ? 'م' : 'ص'}';
  }
}
