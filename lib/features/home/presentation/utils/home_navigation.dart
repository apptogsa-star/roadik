import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';

Future<void> handleHomeDeepLink(
  BuildContext context,
  Map<String, dynamic>? deepLink,
) async {
  if (deepLink == null || deepLink['type'] != 'screen') return;
  final screen = deepLink['screen']?.toString();
  final rawParams = deepLink['params'];
  final params = rawParams is Map
      ? Map<String, dynamic>.from(rawParams)
      : <String, dynamic>{};

  switch (screen) {
    case 'explore':
      Navigator.pushNamed(
        context,
        AppRoutes.main,
        arguments: {
          'initialIndex': 1,
          'initialExploreFocus': params['focus']?.toString() ?? 'reels',
          'initialExploreCategory': params['category']?.toString(),
        },
      );
      return;
    case 'feed':
      Navigator.pushNamed(
        context,
        AppRoutes.main,
        arguments: {
          'initialIndex': 1,
          'initialExploreFocus': 'reels',
          'initialExploreCategory': params['category']?.toString(),
        },
      );
      return;
    case 'map':
      Navigator.pushNamed(
        context,
        AppRoutes.main,
        arguments: {'initialIndex': 3},
      );
      return;
    case 'business':
      final slug = params['slug']?.toString();
      if (slug != null && slug.isNotEmpty) {
        Navigator.pushNamed(context, AppRoutes.storeDetails, arguments: slug);
      }
      return;
    case 'seller':
      Navigator.pushNamed(
        context,
        AppRoutes.sellerProfile,
        arguments: {
          'public_id': params['public_id'] ?? params['seller'] ?? params['id'],
          'name': params['name'],
        },
      );
      return;
    case 'chat':
      final reference = params['reference']?.toString();
      if (reference != null && reference.isNotEmpty) {
        Navigator.pushNamed(
          context,
          AppRoutes.chatDetail,
          arguments: {'reference': reference},
        );
      }
      return;
    case 'portal_lead':
      Navigator.pushNamed(context, AppRoutes.leads, arguments: params);
      return;
    case 'portal_reel':
      Navigator.pushNamed(context, AppRoutes.profile);
      return;
  }
}

Future<void> handleHomeSectionLink(
  BuildContext context,
  HomeSectionItem item,
) async {
  if (item.deepLink != null) {
    await handleHomeDeepLink(context, item.deepLink);
    return;
  }
  final link = item.link;
  if (link == null || link['type'] != 'url') return;
  final value = link['url']?.toString();
  final uri = value == null ? null : Uri.tryParse(value);
  if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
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
      Navigator.pushNamed(context, AppRoutes.categoryScreen);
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
