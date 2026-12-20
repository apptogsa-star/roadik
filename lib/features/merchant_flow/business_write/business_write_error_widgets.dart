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
  Widget build(BuildContext context) {
    final errColor = Theme.of(context).colorScheme.error;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: errColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: errColor.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, color: errColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: errColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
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
