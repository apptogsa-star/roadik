import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/product_card.dart';
import 'package:roadik/core/widgets/section_header.dart';
import 'package:roadik/features/home/data/models/home_coupon.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_brand_coupon_cards.dart';
import 'package:roadik/features/products/data/models/product_model.dart';
import 'package:roadik/features/products/presentation/widgets/products_horizontal_list.dart';

class HomeSectionProducts extends StatelessWidget {
  final HomeSection section;
  final String mode;

  const HomeSectionProducts({
    super.key,
    required this.section,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final products = section.items
        .map((item) => ProductModel.fromJson(item.raw))
        .toList();
    return Column(
      children: [
        if (section.title.isNotEmpty)
          SectionHeader(
            title: section.title,
            subtitle: section.subtitle,
            actionLabel: section.viewAllLabel.isNotEmpty
                ? section.viewAllLabel
                : AppStringsCatalog01.all.tr(context),
            onActionPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.categoryScreen,
              arguments: {'initialExploreFocus': 'businesses'},
            ),
          ),
        if (mode == 'grid')
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) => ProductCard(
                product: products[index],
                margin: EdgeInsets.zero,
              ),
            ),
          )
        else
          ProductsHorizontalList(products: products),
        SizedBox(height: 16.h),
      ],
    );
  }
}

class HomeSectionBrands extends StatelessWidget {
  final HomeSection section;
  final String mode;

  const HomeSectionBrands({
    super.key,
    required this.section,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (section.title.isNotEmpty)
          SectionHeader(
            title: section.title,
            subtitle: section.subtitle,
            actionLabel: section.viewAllLabel.isNotEmpty
                ? section.viewAllLabel
                : null,
          ),
        if (mode == 'grid')
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.82,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
              ),
              itemCount: section.items.length,
              itemBuilder: (context, index) =>
                  HomeSectionBrandCard(item: section.items[index].raw),
            ),
          )
        else if (mode == 'list')
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Column(
              children: section.items
                  .map(
                    (item) =>
                        HomeSectionBrandCard(item: item.raw, fullWidth: true),
                  )
                  .toList(),
            ),
          )
        else
          SizedBox(
            height: 136.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              scrollDirection: Axis.horizontal,
              itemCount: section.items.length,
              separatorBuilder: (_, __) => SizedBox(width: 12.w),
              itemBuilder: (context, index) =>
                  HomeSectionBrandCard(item: section.items[index].raw),
            ),
          ),
        SizedBox(height: 16.h),
      ],
    );
  }
}

class HomeSectionCoupons extends StatelessWidget {
  final HomeSection section;
  final String mode;

  const HomeSectionCoupons({
    super.key,
    required this.section,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final coupons = section.items
        .map((item) => HomeCoupon.fromMap(item.raw))
        .toList();
    final cards = coupons
        .map(
          (coupon) =>
              HomeSectionCouponCard(coupon: coupon, fullWidth: mode == 'list'),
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
          ),
        if (mode == 'grid')
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 1.3,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: cards,
            ),
          )
        else if (mode == 'list')
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Column(children: cards),
          )
        else
          SizedBox(
            height: 125.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              scrollDirection: Axis.horizontal,
              itemCount: cards.length,
              separatorBuilder: (_, __) => SizedBox(width: 12.w),
              itemBuilder: (_, index) => cards[index],
            ),
          ),
        SizedBox(height: 16.h),
      ],
    );
  }
}
