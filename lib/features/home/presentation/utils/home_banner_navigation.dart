import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/home/data/models/curated_banner_item.dart';

class HomeBannerNavigation {
  const HomeBannerNavigation._();

  /// Optional external URL launcher override for unit/widget tests.
  @visibleForTesting
  static Future<bool> Function(Uri uri)? externalUrlLauncher;

  /// Follows Home & Discovery §5b strictly:
  /// 1. `deep_link` with `type == "screen"` → `AppNavigator.openDeepLink`
  /// 2. Else when `deep_link == null` and `link.type == "url"` with absolute
  ///    `http://` or `https://` → external browser
  /// 3. Else (relative paths, `button_url`, `type == "none"`, or invalid
  ///    `deep_link`) → safe no-op.
  static Future<void> handleTap(
    BuildContext context,
    BannerModel banner,
  ) async {
    final deepLink = banner.deepLink;
    if (deepLink != null) {
      if (deepLink['type']?.toString() == 'screen') {
        AppNavigator.openDeepLink(
          deepLink,
          context: context,
          replaceRoot: false,
        );
      }
      return;
    }

    final link = banner.link;
    if (link != null && link['type']?.toString() == 'url') {
      final rawUrl = link['url']?.toString().trim() ?? '';
      final uri = Uri.tryParse(rawUrl);
      if (uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty) {
        final launcher = externalUrlLauncher;
        if (launcher != null) {
          await launcher(uri);
        } else {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      }
    }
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
