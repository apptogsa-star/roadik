import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/navigation/app_navigator.dart';

Future<void> handleContractLinkTap(
  BuildContext context, {
  Map<String, dynamic>? deepLink,
  Map<String, dynamic>? link,
}) async {
  if (deepLink != null && deepLink['type']?.toString() == 'screen') {
    await handleHomeDeepLink(context, deepLink);
    return;
  }
  if (link != null && link['type']?.toString() == 'url') {
    final value = link['url']?.toString().trim() ?? '';
    final uri = Uri.tryParse(value);
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

Future<void> handleHomeDeepLink(
  BuildContext context,
  Map<String, dynamic>? deepLink,
) async {
  AppNavigator.openDeepLink(
    deepLink,
    context: context,
    replaceRoot: false,
  );
}

Future<void> handleHomeSectionLink(
  BuildContext context,
  HomeSectionItem item,
) async {
  if (item.deepLink != null && item.deepLink!['type']?.toString() == 'screen') {
    final deepLink = {...item.deepLink!};
    final existing = deepLink['params'];
    final params = existing is Map
        ? Map<String, dynamic>.from(existing)
        : <String, dynamic>{};
    if (deepLink['screen'] == 'feed' && params['reel'] == null) {
      params['reel'] = item.raw['slug'];
    }
    if (deepLink['screen'] == 'business' && params['slug'] == null) {
      params['slug'] = item.raw['slug'];
    }
    deepLink['params'] = params;
    await handleHomeDeepLink(context, deepLink);
    return;
  }
  await handleContractLinkTap(context, link: item.link);
}

Future<void> handleHomeAction(
  BuildContext context, {
  required String actionType,
  required String actionValue,
}) async {
  if (actionType.isEmpty || actionValue.isEmpty) {
    return;
  }

  switch (actionType) {
    case 'product':
      Navigator.pushNamed(
        context,
        AppRoutes.productDetails,
        arguments: actionValue,
      );
      return;
    case 'category':
      Navigator.pushNamed(
        context,
        AppRoutes.categoryScreen,
        arguments: {
          'category_slug': actionValue,
          'initialExploreFocus': 'businesses',
        },
      );
      return;
    case 'brand':
    case 'store':
      Navigator.pushNamed(
        context,
        AppRoutes.storeDetails,
        arguments: actionValue,
      );
      return;
    case 'external_link':
      final uri = Uri.tryParse(actionValue);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
  }
}
