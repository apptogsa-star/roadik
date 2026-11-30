import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/main_screen/presentation/pages/main_screen.dart';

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

  final switcher = MainTabSwitcher.of(context);

  switch (screen) {
    case 'explore':
      if (switcher != null) {
        switcher.switchToTab(
          1,
          focus: params['focus']?.toString() ??
              (params['tab']?.toString() == 'businesses'
                  ? 'businesses'
                  : 'all'),
          categorySlug: params['category']?.toString(),
        );
      } else {
        Navigator.pushNamed(
          context,
          AppRoutes.categoryScreen,
          arguments: {
            'initialExploreFocus': params['focus']?.toString() ??
                (params['tab']?.toString() == 'businesses'
                    ? 'businesses'
                    : 'all'),
            'category_slug': params['category']?.toString(),
          },
        );
      }
      return;
    case 'feed':
      if (switcher != null) {
        switcher.switchToTab(3);
      } else {
        Navigator.pushNamed(
          context,
          AppRoutes.main,
          arguments: {
            'initialIndex': 3,
            'initialReelSlug':
                (params['reel'] ?? params['slug'])?.toString(),
          },
        );
      }
      return;
    case 'map':
      if (switcher != null) {
        switcher.switchToTab(4);
      } else {
        Navigator.pushNamed(
          context,
          AppRoutes.main,
          arguments: {'initialIndex': 4},
        );
      }
      return;
    case 'business':
      final slug = params['slug']?.toString();
      final publicId = (params['public_id'] ?? params['id'] ?? slug ?? '')
          .toString();
      Navigator.pushNamed(
        context,
        AppRoutes.sellerProfile,
        arguments: {
          'public_id': publicId,
          'name':
              params['name'] ??
              params['seller_name'] ??
              slug ??
              AppStringsCatalog10.businessActivity.tr(context),
          'category':
              params['category'] ??
              params['category_name'] ??
              params['business_type'],
          'city': params['city'],
          'rating': params['rating']?.toString(),
          'reviews': params['reviews']?.toString(),
          'is_verified':
              params['is_verified'] == true || params['verified'] == true,
          'phone_url': params['phone_url']?.toString(),
          'is_demo': params['is_demo'] == true,
          if (slug != null && slug.isNotEmpty) 'business_slug': slug,
        },
      );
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
      Navigator.pushNamed(context, AppRoutes.myReels, arguments: params);
      return;
  }
}

Future<void> handleHomeSectionLink(
  BuildContext context,
  HomeSectionItem item,
) async {
  if (item.deepLink != null) {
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
