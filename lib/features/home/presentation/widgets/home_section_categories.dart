import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/custom_avatar.dart';
import 'package:roadik/core/widgets/section_header.dart';
import 'package:roadik/features/categories/domain/entities/category.dart';
import 'package:roadik/features/categories/presentation/widgets/categories.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_cards.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_heading.dart';
import 'package:roadik/features/main_screen/presentation/pages/main_screen.dart';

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
    return section.type == 'category_chips'
        ? _buildCategoryChips(context, section, mode)
        : _buildCategorySection(context, mode);
  }

  Widget _buildCategorySection(BuildContext context, String mode) {
    final categories = section.items
        .map(
          (item) => Category(
            id: item.raw['id'] ?? 0,
            name: item.raw['name']?.toString() ?? '',
            slug: item.raw['slug']?.toString() ?? '',
            imageUrl: item.raw['image']?.toString(),
            subCategories: const [],
          ),
        )
        .toList();
    return Column(
      children: [
        if (section.title.isNotEmpty)
          SectionHeader(
            title: section.title,
            subtitle: section.subtitle,
            actionLabel: section.viewAllLabel.isNotEmpty
                ? section.viewAllLabel
                : null,
            onActionPressed: () {
              context.read<HomeCubit>().selectCategory(0);
              final switcher = MainTabSwitcher.of(context);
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
            },
          ),
        if (mode == 'grid')
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.8,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final item = categories[index];
                return InkWell(
                  onTap: () {
                    context.read<HomeCubit>().selectCategory(index + 1);
                    Navigator.pushNamed(
                      context,
                      AppRoutes.categoryScreen,
                      arguments: {
                        'category_slug': item.slug.isNotEmpty
                            ? item.slug
                            : item.id,
                        'category': item.name,
                      },
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleImageWithBorder(
                        isBorder: false,
                        height: 60.r,
                        width: 60.r,
                        imageUrl: item.imageUrl,
                      ),
                      AppSizes.h(8),
                      Text(
                        item.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall!.copyWith(height: 1),
                      ),
                    ],
                  ),
                );
              },
            ),
          )
        else if (mode == 'chips' || mode == 'list')
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: categories
                  .map(
                    (category) => ActionChip(
                      label: Text(category.name),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.categoryScreen,
                        arguments: {
                          'category_slug': category.slug.isNotEmpty
                              ? category.slug
                              : category.id,
                          'category': category.name,
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          )
        else
          HomeCategoryChip(category: categories),
        AppSizes.h(16),
      ],
    );
  }

  Widget _buildCategoryChips(
    BuildContext context,
    HomeSection section,
    String mode,
  ) {
    final items = section.items;
    if (items.isEmpty) return const SizedBox.shrink();
    final chips = items.map((item) {
      final label = item.raw['name']?.toString() ?? '';
      if (label.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.only(left: 6.w),
        child: ActionChip(
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          label: Text(label),
          onPressed: () => _openItem(context, item, fallbackScreen: 'explore'),
        ),
      );
    }).toList();

    Widget body;
    if (mode == 'grid') {
      body = Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 10.w,
          mainAxisSpacing: 4.h,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.7,
          children: chips,
        ),
      );
    } else if (mode == 'carousel') {
      body = SizedBox(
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
    } else {
      body = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        child: Row(children: chips),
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

  void _openItem(
    BuildContext context,
    HomeSectionItem item, {
    required String fallbackScreen,
  }) {
    if (item.deepLink != null) {
      handleHomeDeepLink(context, item.deepLink);
      return;
    }
    final value = item.raw['slug'] ?? item.raw['id'];
    if (value == null) return;
    final params = fallbackScreen == 'business'
        ? {'slug': value}
        : {'category': value};
    handleHomeDeepLink(context, {
      'type': 'screen',
      'screen': fallbackScreen,
      'params': params,
    });
  }
}
