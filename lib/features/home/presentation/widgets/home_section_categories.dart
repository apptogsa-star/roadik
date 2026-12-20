import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/features/categories/domain/entities/category.dart';
import 'package:roadik/features/categories/presentation/widgets/categories.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/home_category_section_cards.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_cards.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_heading.dart';

class HomeSectionCategories extends StatelessWidget {
  final HomeSection section;
  final String mode;

  const HomeSectionCategories({
    super.key,
    required this.section,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final items = section.items;
    if (items.isEmpty) return const SizedBox.shrink();

    final isChipsSection = section.type == 'category_chips';
    final effectiveMode = !isChipsSection && mode == 'carousel'
        ? 'legacy_circles'
        : mode;

    final Widget body = switch (effectiveMode) {
      'grid' => _buildPhotoGrid(context, items),
      'carousel' => _buildCarousel(context, items),
      'list' => _buildWrappedChips(context, items),
      'chips' => isChipsSection
          ? _buildHorizontalChips(context, items)
          : _buildWrappedChips(context, items),
      _ => _buildLegacyCircleRow(items),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HomeSectionHeading(section: section),
        if (section.subtitle.isNotEmpty) SizedBox(height: 6.h),
        body,
        AppSizes.h(16),
      ],
    );
  }

  Widget _buildPhotoGrid(BuildContext context, List<HomeSectionItem> items) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10.w,
          mainAxisSpacing: 10.h,
          childAspectRatio: 1.05,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return HomeCategoryPhotoCard(
            name: item.raw['name']?.toString() ?? '',
            slug: item.raw['slug']?.toString() ?? '',
            imageUrl: _itemImage(item),
            index: index,
            onTap: () => _openItem(context, item, fallbackScreen: 'explore'),
          );
        },
      ),
    );
  }

  Widget _buildHorizontalChips(
    BuildContext context,
    List<HomeSectionItem> items,
  ) {
    final visibleItems = items
        .where((item) => (item.raw['name']?.toString() ?? '').isNotEmpty)
        .toList();
    if (visibleItems.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 46.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: visibleItems.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final item = visibleItems[index];
          return Center(
            child: HomeCategoryChipPill(
              name: item.raw['name']?.toString() ?? '',
              slug: item.raw['slug']?.toString() ?? '',
              imageUrl: _itemImage(item),
              index: index,
              onTap: () => _openItem(context, item, fallbackScreen: 'explore'),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWrappedChips(
    BuildContext context,
    List<HomeSectionItem> items,
  ) {
    final visibleItems = items
        .where((item) => (item.raw['name']?.toString() ?? '').isNotEmpty)
        .toList();
    if (visibleItems.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          for (int i = 0; i < visibleItems.length; i++)
            HomeCategoryChipPill(
              name: visibleItems[i].raw['name']?.toString() ?? '',
              slug: visibleItems[i].raw['slug']?.toString() ?? '',
              imageUrl: _itemImage(visibleItems[i]),
              index: i,
              onTap: () => _openItem(
                context,
                visibleItems[i],
                fallbackScreen: 'explore',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCarousel(BuildContext context, List<HomeSectionItem> items) {
    return SizedBox(
      height: 120.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(width: 10.w),
        itemBuilder: (context, index) => HomeSectionCategoryCard(
          item: items[index],
          onTap: () =>
              _openItem(context, items[index], fallbackScreen: 'explore'),
        ),
      ),
    );
  }

  Widget _buildLegacyCircleRow(List<HomeSectionItem> items) {
    final categories = items
        .map(
          (item) => Category(
            id: item.raw['id'] ?? 0,
            name: item.raw['name']?.toString() ?? '',
            slug: item.raw['slug']?.toString() ?? '',
            imageUrl: _itemImage(item),
            subCategories: const [],
          ),
        )
        .toList();
    return HomeCategoryChip(category: categories);
  }

  String? _itemImage(HomeSectionItem item) {
    return (item.raw['image_url'] ?? item.raw['image'])?.toString();
  }

  void _openItem(
    BuildContext context,
    HomeSectionItem item, {
    required String fallbackScreen,
  }) {
    if (item.deepLink != null) {
      if (item.deepLink!['type']?.toString() == 'screen') {
        final deepLink = Map<String, dynamic>.from(item.deepLink!);
        if (deepLink['screen']?.toString() == 'explore') {
          final existingParams = deepLink['params'];
          final params = existingParams is Map
              ? Map<String, dynamic>.from(existingParams)
              : <String, dynamic>{};
          params['focus'] = 'businesses';
          deepLink['params'] = params;
        }
        handleHomeDeepLink(context, deepLink);
      }
      return;
    }
    final value = item.raw['slug'] ?? item.raw['id'];
    if (value == null) return;
    final params = fallbackScreen == 'business'
        ? {'slug': value}
        : {'category': value, 'focus': 'businesses'};
    handleHomeDeepLink(context, {
      'type': 'screen',
      'screen': fallbackScreen,
      'params': params,
    });
  }
}
