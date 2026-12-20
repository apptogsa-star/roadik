import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_heading.dart';

class HomeSectionQuickActions extends StatelessWidget {
  final HomeSection section;
  final String mode;

  const HomeSectionQuickActions({
    super.key,
    required this.section,
    required this.mode,
  });
  @override
  Widget build(BuildContext context) {
    final section = this.section;
    final mode = this.mode;

    final rawActions = section.data['actions'];
    final actions = rawActions is List
        ? rawActions
              .whereType<Map>()
              .map((value) => Map<String, dynamic>.from(value))
              .toList()
        : <Map<String, dynamic>>[];
    if (actions.isEmpty) return const SizedBox.shrink();
    final tiles = actions.map((action) {
      final iconName = action['icon']?.toString() ?? '';
      final icon = _quickActionIcon(iconName);
      final deepLink = action['deep_link'] is Map
          ? Map<String, dynamic>.from(action['deep_link'] as Map)
          : null;
      final actionLink = action['link'] is Map
          ? Map<String, dynamic>.from(action['link'] as Map)
          : null;
      final linkUrl = actionLink?['url']?.toString().trim() ?? '';
      final parsedUri = Uri.tryParse(linkUrl);
      final hasExternalHttpLink =
          actionLink != null &&
          actionLink['type']?.toString() == 'url' &&
          parsedUri != null &&
          (parsedUri.scheme == 'https' || parsedUri.scheme == 'http') &&
          parsedUri.host.isNotEmpty;
      final canTap =
          (deepLink != null && deepLink['type']?.toString() == 'screen') ||
          (deepLink == null && hasExternalHttpLink);
      return InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: !canTap
            ? null
            : () => handleContractLinkTap(
                context,
                deepLink: deepLink,
                link: actionLink,
              ),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 24.r),
              SizedBox(height: 5.h),
              Text(
                action['label']?.toString() ?? '',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
    final heading = HomeSectionHeading(section: section);
    final body = mode == 'grid'
        ? Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10.w,
              mainAxisSpacing: 10.h,
              childAspectRatio: 1.15,
              children: tiles,
            ),
          )
        : SizedBox(
            height: 98.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              itemCount: tiles.length,
              separatorBuilder: (_, _) => SizedBox(width: 10.w),
              itemBuilder: (_, index) =>
                  SizedBox(width: 96.w, child: tiles[index]),
            ),
          );
    return Column(children: [heading, body, AppSizes.h(16)]);
  }

  IconData _quickActionIcon(String name) => switch (name) {
    'compass' => Icons.explore_outlined,
    'play' => Icons.play_circle_outline_rounded,
    'map' => Icons.map_outlined,
    'navigation' => Icons.near_me_outlined,
    'search' => Icons.search_rounded,
    'chat' => Icons.chat_bubble_outline_rounded,
    'phone' => Icons.call_outlined,
    'category' => Icons.grid_view_rounded,
    _ => Icons.circle_outlined,
  };
}
