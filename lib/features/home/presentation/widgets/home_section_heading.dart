import 'package:flutter/material.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/section_header.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';

class HomeSectionHeading extends StatelessWidget {
  final HomeSection section;

  const HomeSectionHeading({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    if (section.title.isEmpty && section.viewAllLabel.isEmpty) {
      return const SizedBox.shrink();
    }
    final rawViewAll = section.data['view_all'];
    final viewAll = rawViewAll is Map
        ? Map<String, dynamic>.from(rawViewAll)
        : null;
    final isReels =
        section.type == 'reels_rail' ||
        section.type == 'sale_reels' ||
        section.title.contains('ط±ظٹظ„ط²') ||
        section.title.contains('ظپظٹط¯ظٹظˆ');
    final isBusinesses =
        section.type == 'featured_businesses' ||
        section.type == 'nearby_businesses' ||
        section.title.contains('طھط¬ط§ط±') ||
        section.title.contains('ظ…ظˆط«ظˆظ‚') ||
        section.title.contains('ظ…ط¹طھظ…ط¯') ||
        section.title.contains('ظˆط±ط´');
    final accentColor = isReels
        ? AppColors.roadikRed
        : isBusinesses
        ? const Color(0xFF10B981)
        : AppColors.roadikYellow;

    return SectionHeader(
      title: section.title,
      subtitle: section.subtitle,
      accentColor: accentColor,
      actionLabel: section.viewAllLabel.isNotEmpty
          ? section.viewAllLabel
          : AppStringsCatalog07.seeAll.tr(context),
      onActionPressed: () {
        if (viewAll != null) {
          handleHomeDeepLink(context, viewAll);
        } else if (isReels) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReelsScreen()),
          );
        } else {
          Navigator.pushNamed(
            context,
            AppRoutes.categoryScreen,
            arguments: {'initialExploreFocus': 'businesses'},
          );
        }
      },
    );
  }
}
