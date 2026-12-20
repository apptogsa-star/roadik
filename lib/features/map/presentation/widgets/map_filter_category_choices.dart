import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/map_filter_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../../../categories/domain/entities/category.dart';
import '../../data/map_filter_options.dart';
import '../../domain/map_category_filter.dart';

class MapFilterCategoryChoices extends StatelessWidget {
  const MapFilterCategoryChoices({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.popularType,
    required this.onChanged,
  });
  final List<Category> categories;
  final String selectedCategory;
  final String? popularType;
  final void Function(String category, String? popular) onChanged;

  @override
  Widget build(BuildContext context) {
    String label(String slug, String fallback) =>
        Localizations.localeOf(context).languageCode == 'en'
        ? MapFilterStrings.categoryLabelsEn[slug] ?? fallback
        : fallback;
    final all = _Choice(
      '',
      AppStringsCatalog01.all.tr(context),
      Icons.grid_view_rounded,
      null,
    );
    final services = [
      all,
      if (categories.isNotEmpty)
        ...categories.map(
          (c) => _Choice(c.slug, c.name, Icons.category_rounded, c.imageUrl),
        )
      else
        ...MapFilterOptions.services
            .skip(1)
            .map(
              (s) => _Choice(
                MapCategoryFilter.slug(s['name'])!,
                label(MapCategoryFilter.slug(s['name'])!, s['name']),
                s['icon'],
                s['image'],
              ),
            ),
    ];
    final selected =
        MapCategoryFilter.slug(selectedCategory, popularType: popularType) ??
        '';
    Category? parent;
    for (final category in categories) {
      if (category.slug == selected ||
          category.subCategories.any((child) => child.slug == selected)) {
        parent = category;
        break;
      }
    }
    final children = parent?.subCategories ?? const <SubCategory>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(context, AppStringsCatalog03.businessServices.tr(context)),
        _row(
          context,
          services,
          parent?.slug ?? selected,
          86,
          (s) => onChanged(s.value, null),
        ),
        if (children.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Wrap(
              spacing: 6.w,
              runSpacing: 2.h,
              children: [
                for (final child in children)
                  FilterChip(
                    key: ValueKey('map-subcategory-${child.slug}'),
                    selected: selected == child.slug,
                    label: Text(child.name, style: TextStyle(fontSize: 11.sp)),
                    onSelected: (active) =>
                        onChanged(active ? child.slug : parent!.slug, null),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _title(BuildContext context, String text) => Padding(
    padding: EdgeInsets.only(bottom: 6.h),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.of(context).textPrimary,
      ),
    ),
  );

  Widget _row(
    BuildContext context,
    List<_Choice> items,
    String selected,
    double width,
    ValueChanged<_Choice> onTap,
  ) {
    final c = AppColors.of(context);
    final accent = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: SizedBox(
        height: 94.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, __) => SizedBox(width: 10.w),
          itemBuilder: (context, index) {
            final item = items[index];
            final active = selected == item.value;
            final placeholder = ColoredBox(
              color: c.surfaceSecondary,
              child: Center(
                child: Icon(
                  item.icon,
                  color: active ? accent : c.textMuted,
                  size: 28.sp,
                ),
              ),
            );
            final image = item.image;
            return Semantics(
              selected: active,
              button: true,
              child: InkWell(
                key: ValueKey('map-category-${item.value}-${width.toInt()}'),
                onTap: () => onTap(item),
                borderRadius: BorderRadius.circular(10.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: width.w,
                  decoration: BoxDecoration(
                    color: c.inputBg,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: active ? accent : c.border,
                      width: active ? 2 : 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: image == null || image.isEmpty
                              ? placeholder
                              : image.startsWith('http')
                              ? Image.network(
                                  image,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => placeholder,
                                )
                              : Image.asset(
                                  image,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => placeholder,
                                ),
                        ),
                        Container(
                          height: 34.h,
                          alignment: Alignment.center,
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Text(
                            item.label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: active ? accent : c.textPrimary,
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Choice {
  const _Choice(this.value, this.label, this.icon, this.image);
  final String value;
  final String label;
  final IconData icon;
  final String? image;
}
