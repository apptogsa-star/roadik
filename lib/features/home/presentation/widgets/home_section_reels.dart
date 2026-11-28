import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/home/presentation/utils/home_reel_feed_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_cards.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_heading.dart';

class HomeSectionReels extends StatelessWidget {
  final HomeSection section;
  final String mode;

  const HomeSectionReels({
    super.key,
    required this.section,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final items = section.items;
    if (items.isEmpty) return const SizedBox.shrink();
    final cards = List.generate(items.length, (index) {
      final item = items[index];
      final link = item.deepLink;
      return HomeSectionReelCard(
        item: item.raw,
        onTap: () {
          if (link == null || link['screen'] == 'feed') {
            HomeReelFeedNavigation.open(
              context,
              items: items,
              initialIndex: index,
            );
          } else {
            handleHomeDeepLink(context, link);
          }
        },
      );
    });
    final Widget body;
    if (mode == 'grid') {
      body = Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 0.76,
          ),
          itemCount: cards.length,
          itemBuilder: (_, index) => cards[index],
        ),
      );
    } else {
      body = SizedBox(
        height: 224.h,
        child: ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          scrollDirection: Axis.horizontal,
          itemCount: cards.length,
          separatorBuilder: (_, _) => SizedBox(width: 12.w),
          itemBuilder: (_, index) =>
              SizedBox(width: 152.w, child: cards[index]),
        ),
      );
    }
    return Column(
      children: [
        HomeSectionHeading(section: section),
        body,
        AppSizes.h(16),
      ],
    );
  }
}
