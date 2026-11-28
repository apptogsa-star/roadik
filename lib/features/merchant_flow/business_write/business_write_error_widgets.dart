import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_strings.dart';


class BusinessError extends StatelessWidget {
  const BusinessError({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(
            onPressed: onRetry,
            child: Builder(
              builder: (context) => Text(AppStringsCatalog04.retry.tr(context)),
            ),
          ),
        ],
      ),
    ),
  );
}

class InlineError extends StatelessWidget {
  const InlineError(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}

String businessErrorText(Object error, {BuildContext? context}) {
  String translate(String key) => context == null
      ? key
      : AppLocalizations.of(context)?.translate(key) ?? key;
  final apiError = error is DioException
      ? ApiResponseParser.exceptionFromDio(error)
      : error is ApiException
      ? error
      : null;
  if (apiError == null) {
    return error is FormatException
        ? translate(AppStringsCatalog08.businessServerUnexpected)
        : translate(AppStringsCatalog08.businessRetryError);
  }
  final fields = <String>[];
  if (apiError.errors is Map) {
    (apiError.errors as Map).forEach((key, value) {
      if (value is List) {
        fields.addAll(value.map((item) => item.toString()));
      } else if (value != null) {
        fields.add(value.toString());
      }
    });
  }
  return [
    apiError.message,
    ...fields,
  ].where((part) => part.isNotEmpty).toSet().join('\n');
}
