import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/chat_location_strings.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_state.dart';

class ChatContactGuard {
  static bool isSelf(
    BuildContext context, {
    String? sellerPublicId,
    bool isOwnTarget = false,
  }) {
    if (isOwnTarget) return true;
    final state = context.read<AuthCubit?>()?.state;
    if (state is! Authenticated) return false;
    final ownId = state.user.publicId?.trim();
    return ownId != null && ownId.isNotEmpty && ownId == sellerPublicId?.trim();
  }

  static String selfMessage(BuildContext context) =>
      ChatLocationStrings.selfChat.tr(context);

  static String errorMessage(BuildContext context, Object error) {
    final status = error is DioException
        ? error.response?.statusCode
        : error is ApiException
        ? error.statusCode
        : null;
    if (status != null && status >= 500) {
      return ChatLocationStrings.serverFailed.tr(context);
    }
    if (status == 429) {
      return AppStringsCatalog07.exceededContactAttempts.tr(context);
    }
    if (error is ApiException && error.message.trim().isNotEmpty) {
      return error.message;
    }
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map &&
          body['message'] is String &&
          (body['message'] as String).trim().isNotEmpty) {
        return body['message'] as String;
      }
      return AppStringsCatalog07.failedToRecordContact.tr(context);
    }
    return AppStringsCatalog07.failedToCompleteContact.tr(context);
  }
}
