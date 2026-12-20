import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_business_card.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_business_carousel_card.dart';
import 'package:roadik/features/home/presentation/widgets/home_section_heading.dart';

class HomeSectionBusinesses extends StatelessWidget {
  final HomeSection section;
  final String mode;

  const HomeSectionBusinesses({
    super.key,
    required this.section,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final section = this.section;
    final mode = this.mode;
    final items = section.items;
    if (items.isEmpty) return const SizedBox.shrink();
    final locationAvailable =
        section.type != 'nearby_businesses' ||
        section.data['location_available'] == true;
    final cards = items.map((item) {
      return HomeSectionBusinessCard(
        item: item.raw,
        locationAvailable: locationAvailable,
        onTap: () => _openBusinessProfile(context, item),
      );
    }).toList();

    Widget body;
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
            childAspectRatio: 1.18,
          ),
          itemCount: cards.length,
          itemBuilder: (_, index) => cards[index],
        ),
      );
    } else if (mode == 'list') {
      body = Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(children: cards),
      );
    } else {
      body = SizedBox(
        height: 116.h,
        child: ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, _) => SizedBox(width: 12.w),
          itemBuilder: (_, index) {
            final item = items[index];
            return SizedBox(
              width: 255.w,
              child: HomeSectionBusinessCarouselCard(
                item: item.raw,
                locationAvailable: locationAvailable,
                onTap: () => _openBusinessProfile(context, item),
              ),
            );
          },
        ),
      );
    }
    final heading = section.type == 'nearby_businesses' && !locationAvailable
        ? HomeSectionHeading(
            section: HomeSection(
              id: section.id,
              type: section.type,
              order: section.order,
              title: section.title.isEmpty
                  ? AppStringsCatalog07.suggestedActivities.tr(context)
                  : section.title,
              subtitle: section.subtitle,
              viewAllLabel: section.viewAllLabel,
              displayMode: section.displayMode,
              layout: section.layout,
              data: section.data,
            ),
          )
        : HomeSectionHeading(section: section);
    return Column(children: [heading, body, AppSizes.h(16)]);
  }

  void _openBusinessProfile(BuildContext context, HomeSectionItem item) {
    final deepLink = item.deepLink;
    if (deepLink != null) {
      if (deepLink['type']?.toString() != 'screen') return;
      final screen = deepLink['screen']?.toString().trim();
      if (screen != null && screen.isNotEmpty && screen != 'business') {
        handleHomeDeepLink(context, deepLink);
        return;
      }
    }
    final raw = item.raw;
    final deepLinkParams = deepLink?['params'] is Map
        ? Map<String, dynamic>.from(deepLink!['params'] as Map)
        : <String, dynamic>{};

    final slug = raw['slug']?.toString() ?? deepLinkParams['slug']?.toString();
    final publicId =
        (raw['public_id'] ??
                raw['id'] ??
                deepLinkParams['public_id'] ??
                slug ??
                '')
            .toString();
    if ((slug == null || slug.isEmpty) && publicId.isEmpty) return;
    final name =
        (raw['name'] ??
                raw['seller_name'] ??
                deepLinkParams['name'] ??
                slug ??
                'النشاط التجاري')
            .toString();
    final category =
        (raw['category'] ??
                raw['category_name'] ??
                raw['business_type'] ??
                raw['tagline'] ??
                deepLinkParams['category'])
            ?.toString();
    final city = (raw['city'] ?? deepLinkParams['city'])?.toString();
    final rating =
        (raw['reviews_avg'] ??
                raw['avg_rating'] ??
                raw['rating'] ??
                deepLinkParams['rating'])
            ?.toString();
    final reviews =
        (raw['reviews_count'] ?? raw['reviews'] ?? deepLinkParams['reviews'])
            ?.toString();
    final isVerified =
        raw['verified'] == true ||
        raw['is_verified'] == true ||
        deepLinkParams['is_verified'] == true;
    final isDemo = raw['is_demo'] == true || deepLinkParams['is_demo'] == true;
    final phoneUrl = (raw['phone_url'] ?? deepLinkParams['phone_url'])
        ?.toString();

    Navigator.pushNamed(
      context,
      AppRoutes.sellerProfile,
      arguments: {
        'public_id': publicId,
        if (!isDemo && slug != null && slug.isNotEmpty) 'business_slug': slug,
        'name': name,
        'category': category,
        'category_id': (raw['category_id'] ?? deepLinkParams['category_id'])
            ?.toString(),
        'city': city,
        'rating': rating,
        'reviews': reviews,
        'is_verified': isVerified,
        'phone_url': phoneUrl,
        'is_demo': isDemo,
      },
    );
  }
}
