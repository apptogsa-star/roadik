import 'package:flutter/material.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/section_header.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/main_screen/presentation/pages/main_screen.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';

class HomeSectionHeading extends StatelessWidget {
  final HomeSection section;

  const HomeSectionHeading({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    if (section.title.isEmpty &&
        section.subtitle.isEmpty &&
        section.viewAllLabel.isEmpty) {
      return const SizedBox.shrink();
    }
    final viewAll = section.viewAll;
    final isCategories =
        section.type == 'category_chips' ||
        section.type == 'categories' ||
        section.type == 'category' ||
        section.type == 'product_categories' ||
        section.title.contains('فئة') ||
        section.title.contains('فئات');
    final isReels =
        section.type == 'reels_rail' ||
        section.type == 'sale_reels' ||
        section.title.contains('ريلز') ||
        section.title.contains('فيديو');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark
        ? AppColors.secondary
        : Theme.of(context).colorScheme.primary;

    return SectionHeader(
      title: section.title,
      subtitle: section.subtitle,
      accentColor: accentColor,
      actionLabel: section.type == 'vehicle_makes'
          ? AppStringsCatalog07.seeAll.tr(context)
          : (section.viewAllLabel.isNotEmpty
                ? section.viewAllLabel
                : AppStringsCatalog07.seeAll.tr(context)),
      onActionPressed: () {
        final switcher = MainTabSwitcher.of(context);
        if (viewAll != null && viewAll['type']?.toString() == 'screen') {
          handleHomeDeepLink(context, viewAll);
        } else if (isCategories) {
          if (switcher != null) {
            switcher.switchToTab(
              1,
              focus: 'all',
              openFilters: true,
            );
          } else {
            Navigator.pushNamed(
              context,
              AppRoutes.categoryScreen,
              arguments: {
                'initialExploreFocus': 'all',
                'openFilters': true,
              },
            );
          }
        } else if (section.type == 'vehicle_makes') {
          handleHomeDeepLink(context, {
            'type': 'screen',
            'screen': 'explore',
            'params': {'intent': 'vehicle', 'focus': 'reels'},
          });
        } else if (isReels) {
          if (switcher != null) {
            switcher.switchToTab(3);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReelsScreen()),
            );
          }
        } else {
          if (switcher != null) {
            switcher.switchToTab(
              1,
              focus: 'businesses',
              openFilters: true,
            );
          } else {
            Navigator.pushNamed(
              context,
              AppRoutes.categoryScreen,
              arguments: {
                'initialExploreFocus': 'businesses',
                'openFilters': true,
              },
            );
          }
        }
      },
    );
  }
}
