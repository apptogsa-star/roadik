import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/home/presentation/utils/home_banner_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/banners.dart';
import 'package:roadik/core/widgets/app_search_bar.dart';
import 'package:roadik/features/home/presentation/widgets/home_dynamic_section_catalogs.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_categories.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_reels.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_businesses.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_quick_actions.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_heading.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_cards.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_vehicle_makes.dart';

class HomeDynamicSectionContent extends StatelessWidget {
  final HomeSection section;
  final String mode;

  const HomeDynamicSectionContent({
    super.key,
    required this.section,
    required this.mode,
  });

  bool get isEmptyContent {
    final hasNoItems = section.items.isEmpty;
    return switch (section.type) {
      'sliders' ||
      'slider' ||
      'category_chips' ||
      'categories' ||
      'category' ||
      'product_categories' ||
      'vehicle_makes' ||
      'reels_rail' ||
      'sale_reels' ||
      'featured_businesses' ||
      'nearby_businesses' ||
      'product_list' ||
      'products_curated' ||
      'brands' ||
      'brand' ||
      'stores' ||
      'store' ||
      'coupons' => hasNoItems,
      'quick_actions' => _hasNoQuickActions,
      'search' || 'search_bar' => false,
      // Unknown section types are skipped cleanly with no stray spacing/divider.
      _ => true,
    };
  }

  bool get _hasNoQuickActions {
    final actions = section.data['actions'];
    return actions is! List || !actions.any((action) => action is Map);
  }

  @override
  Widget build(BuildContext context) => switch (section.type) {
    'sliders' || 'slider' => HomeSectionSlider(section: section, mode: mode),
    'category_chips' ||
    'categories' ||
    'category' ||
    'product_categories' => HomeSectionCategories(section: section, mode: mode),
    'vehicle_makes' => HomeSectionVehicleMakes(section: section, mode: mode),
    'reels_rail' ||
    'sale_reels' => HomeSectionReels(section: section, mode: mode),
    'featured_businesses' ||
    'nearby_businesses' => HomeSectionBusinesses(section: section, mode: mode),
    'quick_actions' => HomeSectionQuickActions(section: section, mode: mode),
    'search' ||
    'search_bar' => Column(children: [const HomeSearchBar(), AppSizes.h(16)]),
    'product_list' ||
    'products_curated' => HomeSectionProducts(section: section, mode: mode),
    'brands' ||
    'brand' ||
    'stores' ||
    'store' => HomeSectionBrands(section: section, mode: mode),
    'coupons' => HomeSectionCoupons(section: section, mode: mode),
    _ => const SizedBox.shrink(),
  };
}

class HomeSectionSlider extends StatelessWidget {
  final HomeSection section;
  final String mode;

  const HomeSectionSlider({
    super.key,
    required this.section,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final items = section.items;
    if (items.isEmpty) return const SizedBox.shrink();
    if (mode == 'grid') {
      return Column(
        children: [
          HomeSectionHeading(section: section),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
                childAspectRatio: 1.35,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) => HomeSectionSliderCard(
                item: items[index],
                onTap: () => HomeBannerNavigation.handleTap(
                  context,
                  BannerModel.fromJson({...items[index].raw, 'type': 'slider'}),
                ),
              ),
            ),
          ),
          AppSizes.h(16),
        ],
      );
    }

    final banners = items
        .map(
          (item) => BannerModel.fromJson({...item.raw, 'type': 'slider'}),
        )
        .toList(growable: false);
    return Column(
      children: [
        HomeSectionHeading(section: section),
        HomePageBanners(banners: banners, allowCuratedFallback: false),
        AppSizes.h(4),
      ],
    );
  }
}
