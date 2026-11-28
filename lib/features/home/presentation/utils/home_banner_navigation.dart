import 'package:flutter/widgets.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/home/data/models/curated_banner_item.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeBannerNavigation {
  const HomeBannerNavigation._();

  static void handleTap(BuildContext context, BannerModel banner) {
    if (banner.deepLink != null) {
      handleHomeDeepLink(context, banner.deepLink);
      return;
    }
    if (banner.link != null) {
      final link = banner.link!;
      if (link['type'] != 'url') return;
      final value = link['url']?.toString();
      final uri = value == null ? null : Uri.tryParse(value);
      if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
        launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
    }

    final buttonUrl = banner.buttonUrl ?? '';
    if (buttonUrl.isEmpty) return;

    final uri = Uri.tryParse(buttonUrl);
    final segments = uri?.pathSegments ?? const <String>[];
    final actionType = segments.contains('products')
        ? 'product'
        : segments.contains('categories')
        ? 'category'
        : (segments.contains('stores') || segments.contains('brands'))
        ? 'brand'
        : 'external_link';
    final actionValue = segments.isNotEmpty ? segments.last : buttonUrl;
    handleHomeAction(context, actionType: actionType, actionValue: actionValue);
  }

  static void openCurated(BuildContext context, CuratedBannerItem item) {
    Navigator.pushNamed(
      context,
      AppRoutes.categoryScreen,
      arguments: {
        'category_slug': item.categoryId,
        'category': item.categoryName,
        'initialExploreFocus': 'businesses',
      },
    );
  }
}
