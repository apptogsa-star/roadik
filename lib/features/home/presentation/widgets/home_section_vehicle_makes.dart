import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/home_category_section_cards.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_heading.dart';

/// Renders backend-driven `vehicle_makes` ("Explore your car") sections
/// across `carousel`, `grid`, `chips`, and `list` display modes while
/// preserving Roadik's signature circular yellow brand disc styling.
class HomeSectionVehicleMakes extends StatelessWidget {
  const HomeSectionVehicleMakes({
    super.key,
    required this.section,
    required this.mode,
  });

  final HomeSection section;
  final String mode;

  @override
  Widget build(BuildContext context) {
    final items = section.items;
    if (items.isEmpty) return const SizedBox.shrink();

    final Widget body = switch (mode) {
      'grid' => _buildGrid(context, items),
      'chips' => _buildChips(context, items),
      'list' => _buildList(context, items),
      _ => _buildCarousel(context, items),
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

  Widget _buildCarousel(BuildContext context, List<HomeSectionItem> items) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimaryLight;

    return SizedBox(
      height: 108.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          final item = items[index];
          final name = _makeName(item);
          return InkWell(
            onTap: () => _openMake(context, item),
            borderRadius: BorderRadius.circular(16.r),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            child: SizedBox(
              width: 80.w,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _MakeEmblemDisc(
                    name: name,
                    imageUrl: _makeImage(item),
                    size: 62.r,
                    padding: 11.r,
                  ),
                  SizedBox(height: 7.h),
                  SizedBox(
                    height: 17.h,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        name,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<HomeSectionItem> items) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF151924) : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF283044)
        : Colors.black.withValues(alpha: 0.08);
    final textColor = isDark ? Colors.white : const Color(0xFF111827);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10.w,
          mainAxisSpacing: 10.h,
          childAspectRatio: 0.94,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final name = _makeName(item);
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openMake(context, item),
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: cardBorder, width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.28 : 0.05,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _MakeEmblemDisc(
                      name: name,
                      imageUrl: _makeImage(item),
                      size: 48.r,
                      padding: 7.r,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChips(BuildContext context, List<HomeSectionItem> items) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chipBg = isDark ? const Color(0xFF151924) : Colors.white;
    final chipBorder = isDark
        ? const Color(0xFF283044)
        : Colors.black.withValues(alpha: 0.08);
    final textColor = isDark ? Colors.white : const Color(0xFF111827);

    return SizedBox(
      height: 46.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final item = items[index];
          final name = _makeName(item);
          return Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _openMake(context, item),
                borderRadius: BorderRadius.circular(24.r),
                child: Container(
                  padding: EdgeInsetsDirectional.fromSTEB(6.w, 6.h, 14.w, 6.h),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(color: chipBorder, width: 1.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.25 : 0.05,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MakeEmblemDisc(
                        name: name,
                        imageUrl: _makeImage(item),
                        size: 28.r,
                        padding: 4.r,
                        showShadow: false,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                          height: 1.1,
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
    );
  }

  Widget _buildList(BuildContext context, List<HomeSectionItem> items) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rowBg = isDark ? const Color(0xFF151924) : Colors.white;
    final rowBorder = isDark
        ? const Color(0xFF283044)
        : Colors.black.withValues(alpha: 0.08);
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final chevronColor = isDark ? Colors.white54 : Colors.black45;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(height: 8.h),
        itemBuilder: (context, index) {
          final item = items[index];
          final name = _makeName(item);
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openMake(context, item),
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: rowBg,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: rowBorder, width: 1.0),
                ),
                child: Row(
                  children: [
                    _MakeEmblemDisc(
                      name: name,
                      imageUrl: _makeImage(item),
                      size: 42.r,
                      padding: 6.r,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: chevronColor,
                      size: 20.r,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _makeName(HomeSectionItem item) => item.raw['name']?.toString() ?? '';

  String? _makeImage(HomeSectionItem item) =>
      (item.raw['image_url'] ?? item.raw['image'])?.toString();

  void _openMake(BuildContext context, HomeSectionItem item) {
    if (item.deepLink != null) {
      handleHomeDeepLink(context, item.deepLink);
      return;
    }
    final slug = item.raw['slug']?.toString() ?? _makeName(item);
    if (slug.isEmpty) return;
    handleHomeDeepLink(context, {
      'type': 'screen',
      'screen': 'explore',
      'params': {'make': slug, 'intent': 'vehicle', 'focus': 'reels'},
    });
  }
}

class _MakeEmblemDisc extends StatelessWidget {
  const _MakeEmblemDisc({
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.padding,
    this.showShadow = false,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final double padding;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final discColor = AppColors.secondary;
    final hasImage = HomeCategoryVisualSpec.hasUsableRemoteImage(imageUrl);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: discColor,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: hasImage
              ? CachedNetworkImage(
                  imageUrl: imageUrl!.trim(),
                  fit: BoxFit.contain,
                  placeholder: (_, _) => _fallbackInitial(),
                  errorWidget: (_, _, _) => _fallbackInitial(),
                )
              : _fallbackInitial(),
        ),
      ),
    );
  }

  Widget _fallbackInitial() {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}
