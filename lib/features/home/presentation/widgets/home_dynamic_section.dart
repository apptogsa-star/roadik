import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/app_search_bar.dart';
import 'package:roadik/core/widgets/custom_avatar.dart';
import 'package:roadik/core/widgets/product_card.dart';
import 'package:roadik/core/widgets/section_header.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'package:roadik/features/categories/data/models/categories_model.dart';
import 'package:roadik/features/categories/presentation/widgets/categories.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/banners.dart';
import 'package:roadik/features/products/data/models/product_model.dart';
import 'package:roadik/features/products/presentation/widgets/products_horizontal_list.dart';
import 'package:roadik/features/reels/data/reel_demo_media.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeDynamicSection extends StatelessWidget {
  final HomeSection section;
  final HomeLayoutContract? contract;

  const HomeDynamicSection({super.key, required this.section, this.contract});

  @override
  Widget build(BuildContext context) {
    final mode = _safeDisplayMode(
      section.type,
      section.effectiveDisplayMode(contract),
    );
    final content = _buildSectionContent(context, mode);
    if (content is SizedBox && (content.width == 0 || content.height == 0)) {
      return content;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          content,
          SizedBox(height: 6.h),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20.w),
            height: 0.8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  isDark
                      ? AppColors.borderDark.withValues(alpha: 0.45)
                      : Colors.grey.withValues(alpha: 0.18),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionContent(BuildContext context, String mode) {
    switch (section.type) {
      case 'sliders':
      case 'slider':
        final sliderItems = section.items;
        if (sliderItems.isEmpty) return const SizedBox.shrink();
        if (mode == 'grid') {
          return Column(
            children: [
              _buildHeading(context, section),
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
                  itemCount: sliderItems.length,
                  itemBuilder: (context, index) => _SliderGridCard(
                    item: sliderItems[index],
                    onTap: () =>
                        handleHomeSectionLink(context, sliderItems[index]),
                  ),
                ),
              ),
              AppSizes.h(16),
            ],
          );
        }
        final banners = sliderItems
            .map(
              (item) => BannerModel(
                id: item.raw['id'] ?? 0,
                image:
                    item.raw['mobile_image']?.toString() ??
                    item.raw['image']?.toString() ??
                    '',
                title: item.raw['title']?.toString(),
                description: item.raw['subtitle']?.toString(),
                type: 'slider',
                buttonUrl:
                    item.link?['url']?.toString() ??
                    item.raw['button_url']?.toString(),
                deepLink: item.deepLink,
                link: item.link,
              ),
            )
            .toList();
        return Column(
          children: [
            _buildHeading(context, section),
            HomePageBanners(banners: banners, allowCuratedFallback: false),
            AppSizes.h(4),
          ],
        );
      case 'category_chips':
        return _buildCategoryChips(context, section, mode);
      case 'reels_rail':
      case 'sale_reels':
        return _buildReelsSection(context, section, mode);
      case 'featured_businesses':
      case 'nearby_businesses':
        return _buildBusinessesSection(context, section, mode);
      case 'quick_actions':
        return _buildQuickActions(context, section, mode);
      case 'search':
      case 'search_bar':
        return Column(children: [const HomeSearchBar(), AppSizes.h(16)]);
      case 'categories':
      case 'category':
      case 'product_categories':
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
                  Navigator.pushNamed(
                    context,
                    AppRoutes.categoryScreen,
                    arguments: {'initialExploreFocus': 'businesses'},
                  );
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
      case 'product_list':
      case 'products_curated':
        final products = section.items
            .map((item) => HomeProduct.fromJson(item.raw))
            .toList();
        return Column(
          children: [
            if (section.title.isNotEmpty)
              SectionHeader(
                title: section.title,
                subtitle: section.subtitle,
                actionLabel: section.viewAllLabel.isNotEmpty
                    ? section.viewAllLabel
                    : AppStrings.all.tr(context),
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
            AppSizes.h(16),
          ],
        );
      case 'brands':
      case 'brand':
      case 'stores':
      case 'store':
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
                      _BrandCard(item: section.items[index].raw),
                ),
              )
            else if (mode == 'list')
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Column(
                  children: section.items
                      .map(
                        (item) => _BrandCard(item: item.raw, fullWidth: true),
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
                  separatorBuilder: (_, __) => AppSizes.w(12),
                  itemBuilder: (context, index) =>
                      _BrandCard(item: section.items[index].raw),
                ),
              ),
            AppSizes.h(16),
          ],
        );
      case 'coupons':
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
                    crossAxisCount: 2,
                    childAspectRatio: 1.3,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                  ),
                  itemCount: section.items.length,
                  itemBuilder: (context, index) => _CouponCard(
                    coupon: CouponModel.fromMap(section.items[index].raw),
                    fullWidth: false,
                  ),
                ),
              )
            else if (mode == 'list')
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Column(
                  children: section.items
                      .map(
                        (item) => _CouponCard(
                          coupon: CouponModel.fromMap(item.raw),
                          fullWidth: true,
                        ),
                      )
                      .toList(),
                ),
              )
            else
              SizedBox(
                height: 125.h,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  scrollDirection: Axis.horizontal,
                  itemCount: section.items.length,
                  separatorBuilder: (_, __) => AppSizes.w(12),
                  itemBuilder: (context, index) => _CouponCard(
                    coupon: CouponModel.fromMap(section.items[index].raw),
                    fullWidth: false,
                  ),
                ),
              ),
            AppSizes.h(16),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  String _safeDisplayMode(String type, String mode) {
    final supported = switch (type) {
      'slider' => const {'carousel', 'grid'},
      'category_chips' => const {'chips', 'grid', 'carousel'},
      'reels_rail' || 'sale_reels' => const {'carousel', 'grid'},
      'featured_businesses' => const {'carousel', 'grid', 'list'},
      'nearby_businesses' => const {'list', 'carousel'},
      'quick_actions' => const {'row', 'grid'},
      _ => const {'carousel', 'grid', 'list'},
    };
    if (supported.contains(mode)) return mode;
    return switch (type) {
      'category_chips' => 'chips',
      'nearby_businesses' => 'list',
      'quick_actions' => 'row',
      _ => 'carousel',
    };
  }

  Widget _buildHeading(BuildContext context, HomeSection section) {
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
        section.title.contains('ريلز') ||
        section.title.contains('فيديو');

    final isBusinesses =
        section.type == 'featured_businesses' ||
        section.type == 'nearby_businesses' ||
        section.title.contains('تجار') ||
        section.title.contains('موثوق') ||
        section.title.contains('معتمد') ||
        section.title.contains('ورش');

    final Color accentColor;
    if (isReels) {
      accentColor = AppColors.roadikRed;
    } else if (isBusinesses) {
      accentColor = const Color(
        0xFF10B981,
      ); // Emerald Green for trusted merchants
    } else {
      accentColor = AppColors
          .roadikYellow; // Roadik Yellow for categories, popular, and brands
    }

    return SectionHeader(
      title: section.title,
      subtitle: section.subtitle,
      accentColor: accentColor,
      actionLabel: section.viewAllLabel.isNotEmpty
          ? section.viewAllLabel
          : AppStrings.seeAll.tr(context),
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
          itemBuilder: (context, index) => _CategoryCard(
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
      children: [_buildHeading(context, section), body, AppSizes.h(16)],
    );
  }

  Widget _buildReelsSection(
    BuildContext context,
    HomeSection section,
    String mode,
  ) {
    final items = section.items;
    if (items.isEmpty) return const SizedBox.shrink();
    final cards = List.generate(items.length, (index) {
      final item = items[index];
      final link = item.deepLink;
      return _ReelCard(
        item: item.raw,
        onTap: () {
          if (link == null || link['screen'] == 'feed') {
            _openReelFeed(context, items, index);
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
      children: [_buildHeading(context, section), body, AppSizes.h(16)],
    );
  }

  void _openReelFeed(
    BuildContext context,
    List<HomeSectionItem> items,
    int initialIndex,
  ) {
    final demoPosters = ReelDemoMedia.videoByPoster.keys.toList();
    final reels = List.generate(items.length, (index) {
      final raw = items[index].raw;
      final demoPoster = demoPosters[index % demoPosters.length];
      final thumbnail = raw['thumbnail_url']?.toString();
      final reference = (raw['slug'] ?? raw['id'] ?? raw['reference'])
          ?.toString();
      final remoteVideo =
          (raw['video_url'] ?? raw['media_url'])?.toString() ?? '';
      final remoteVideoUri = Uri.tryParse(remoteVideo);
      final hasRemoteVideo =
          remoteVideoUri != null &&
          (remoteVideoUri.scheme == 'https' || remoteVideoUri.scheme == 'http');
      final isDemo =
          reference == null || reference.isEmpty || raw['is_demo'] == true;

      return ReelVideoItem(
        id: reference?.isNotEmpty == true ? reference! : 'demo-$index',
        videoUrl: hasRemoteVideo
            ? remoteVideo
            : ReelDemoMedia.videoForPoster(demoPoster),
        thumbnailUrl: thumbnail?.isNotEmpty == true ? thumbnail! : demoPoster,
        authorName:
            raw['seller_name']?.toString() ??
            raw['business_name']?.toString() ??
            'Roadik',
        authorCategory:
            raw['business_type']?.toString() ?? raw['city']?.toString() ?? '',
        title: raw['caption']?.toString() ?? raw['title']?.toString() ?? '',
        likesCount: _intFromValue(raw['likes_count']),
        backendReference: isDemo ? null : reference,
        phoneUrl: isDemo ? '+201000000000' : null,
        isDemoData: isDemo,
      );
    });

    TikTokStyleReelPlayer.open(
      context,
      reels: reels,
      initialIndex: initialIndex,
    );
  }

  int _intFromValue(dynamic value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

  Widget _buildBusinessesSection(
    BuildContext context,
    HomeSection section,
    String mode,
  ) {
    final items = section.items;
    if (items.isEmpty) return const SizedBox.shrink();
    final locationAvailable =
        section.type != 'nearby_businesses' ||
        section.data['location_available'] == true;
    final cards = items.map((item) {
      return _BusinessCard(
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
              child: _BusinessCarouselCard(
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
        ? _buildHeading(
            context,
            HomeSection(
              id: section.id,
              type: section.type,
              order: section.order,
              title: section.title.isEmpty
                  ? AppStrings.suggestedActivities.tr(context)
                  : section.title,
              subtitle: section.subtitle,
              viewAllLabel: section.viewAllLabel,
              displayMode: section.displayMode,
              layout: section.layout,
              data: section.data,
            ),
          )
        : _buildHeading(context, section);
    return Column(children: [heading, body, AppSizes.h(16)]);
  }

  void _openBusinessProfile(BuildContext context, HomeSectionItem item) {
    final raw = item.raw;
    final deepLinkParams = item.deepLink?['params'] is Map
        ? Map<String, dynamic>.from(item.deepLink!['params'] as Map)
        : <String, dynamic>{};

    final slug = raw['slug']?.toString() ?? deepLinkParams['slug']?.toString();
    final publicId =
        (raw['public_id'] ??
                raw['id'] ??
                deepLinkParams['public_id'] ??
                slug ??
                '')
            .toString();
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

  Widget _buildQuickActions(
    BuildContext context,
    HomeSection section,
    String mode,
  ) {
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
      return InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: deepLink == null
            ? null
            : () => handleHomeDeepLink(context, deepLink),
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
    final heading = _buildHeading(context, section);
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.item, required this.onTap});

  final HomeSectionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = item.raw['image_url']?.toString() ?? '';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: 106.w,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (image.isNotEmpty)
              ClipOval(
                child: CachedNetworkImage(
                  imageUrl: image,
                  width: 48.r,
                  height: 48.r,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => _placeholder(),
                  errorWidget: (_, _, _) => _placeholder(),
                ),
              )
            else
              CircleAvatar(
                radius: 24.r,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Icon(
                  Icons.category_outlined,
                  color: AppColors.primary,
                  size: 22.r,
                ),
              ),
            SizedBox(height: 7.h),
            Text(
              item.raw['name']?.toString() ?? '',
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => CircleAvatar(
    radius: 24.r,
    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
    child: Icon(Icons.category_outlined, color: AppColors.primary, size: 22.r),
  );
}

class _SliderGridCard extends StatelessWidget {
  const _SliderGridCard({required this.item, required this.onTap});

  final HomeSectionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image =
        item.raw['mobile_image']?.toString() ??
        item.raw['image']?.toString() ??
        '';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image.isNotEmpty)
              CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: Colors.black12),
                errorWidget: (_, _, _) => Container(
                  color: Colors.black12,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              )
            else
              Container(
                color: Colors.black12,
                child: const Icon(Icons.image_not_supported_outlined),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.all(9.r),
                color: Colors.black.withValues(alpha: 0.55),
                child: Text(
                  item.raw['title']?.toString() ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReelCard extends StatelessWidget {
  const _ReelCard({required this.item, required this.onTap});

  final Map<String, dynamic> item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = item['thumbnail_url']?.toString() ?? '';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image.isNotEmpty)
              CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: Colors.black12),
                errorWidget: (_, _, _) => Container(
                  color: Colors.black12,
                  child: const Icon(Icons.play_circle_outline_rounded),
                ),
              )
            else
              Container(
                color: Colors.black12,
                child: const Icon(Icons.play_circle_outline_rounded),
              ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0.35, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10.h,
              right: 10.w,
              child: Icon(
                Icons.play_circle_fill_rounded,
                color: Colors.white,
                size: 28.r,
              ),
            ),
            Positioned(
              right: 10.w,
              left: 10.w,
              bottom: 10.h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item['caption']?.toString() ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if ((item['seller_name'] ?? item['price_formatted']) !=
                      null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      [item['seller_name'], item['price_formatted']]
                          .where(
                            (value) =>
                                value != null && value.toString().isNotEmpty,
                          )
                          .join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white70, fontSize: 10.sp),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessCard extends StatelessWidget {
  const _BusinessCard({
    required this.item,
    required this.locationAvailable,
    required this.onTap,
  });

  final Map<String, dynamic> item;
  final bool locationAvailable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = item['logo_url']?.toString() ?? '';
    final distance = item['distance_km'];
    final distanceLabel = locationAvailable && distance is num
        ? '${distance.toStringAsFixed(1)} ${AppStrings.km.tr(context)}'
        : null;
    final rating = item['reviews_avg'] ?? item['avg_rating'];
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: image.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: image,
                        width: 54.r,
                        height: 54.r,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => _businessPlaceholder(),
                        placeholder: (_, _) => _businessPlaceholder(),
                      )
                    : _businessPlaceholder(),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item['name']?.toString() ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                        ),
                        if (item['verified'] == true) ...[
                          SizedBox(width: 4.w),
                          RoadikVerifiedBadge(size: 14.r),
                        ],
                      ],
                    ),
                    if ((item['tagline'] ?? item['business_type']) != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        (item['tagline'] ?? item['business_type']).toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                      ),
                    ],
                    SizedBox(height: 4.h),
                    Wrap(
                      spacing: 8.w,
                      children: [
                        if (item['city']?.toString().isNotEmpty == true)
                          Text(
                            item['city'].toString(),
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: Colors.grey,
                            ),
                          ),
                        if (distanceLabel != null)
                          Text(
                            distanceLabel,
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: AppColors.primary,
                            ),
                          ),
                        if (rating is num)
                          Text(
                            '★ ${rating.toStringAsFixed(1)}',
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: Colors.orange.shade700,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _businessPlaceholder() => Container(
    width: 58.r,
    height: 58.r,
    color: AppColors.primary.withValues(alpha: 0.1),
    child: Icon(Icons.storefront_rounded, color: AppColors.primary, size: 26.r),
  );
}

class _BusinessCarouselCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool locationAvailable;
  final VoidCallback onTap;

  const _BusinessCarouselCard({
    required this.item,
    required this.locationAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final image = item['logo_url']?.toString() ?? '';
    final name = item['name']?.toString() ?? '';
    final isVerified = item['verified'] == true || item['is_verified'] == true;
    final tagline =
        (item['tagline'] ?? item['business_type'] ?? item['category'])
            ?.toString() ??
        '';
    final rating = item['reviews_avg'] ?? item['avg_rating'];
    final city = item['city']?.toString() ?? '';

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(
          color: isDark
              ? AppColors.borderDark
              : Colors.grey.withValues(alpha: 0.15),
          width: 0.8,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Top Row: Business Name (up to 2 lines, never cut off) + Verified Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (isVerified) ...[
                    SizedBox(width: 4.w),
                    RoadikVerifiedBadge(size: 14.r),
                  ],
                ],
              ),
              SizedBox(height: 5.h),

              // 2. Bottom Row: Logo + Info Column + Action Button ("مراسلة")
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: image.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: image,
                            width: 34.r,
                            height: 34.r,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => _placeholder(),
                            placeholder: (_, _) => _placeholder(),
                          )
                        : _placeholder(),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (tagline.isNotEmpty)
                          Text(
                            tagline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: isDark ? Colors.white70 : Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        SizedBox(height: 2.h),
                        Row(
                          children: [
                            if (rating is num) ...[
                              Text(
                                '★ ${rating.toStringAsFixed(1)}',
                                style: TextStyle(
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade700,
                                ),
                              ),
                              SizedBox(width: 4.w),
                            ],
                            if (city.isNotEmpty)
                              Expanded(
                                child: Text(
                                  city,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9.5.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 7.w,
                      vertical: 3.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.45),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 11.sp,
                          color: const Color(0xFF10B981),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          AppStrings.message.tr(context),
                          style: TextStyle(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    width: 38.r,
    height: 38.r,
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8.r),
    ),
    child: Icon(Icons.storefront_rounded, color: AppColors.primary, size: 20.r),
  );
}

class _BrandCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool fullWidth;

  const _BrandCard({required this.item, this.fullWidth = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final action = HomeSectionItem.fromJson(item);
        if (action.actionType.isNotEmpty && action.actionValue.isNotEmpty) {
          handleHomeAction(
            context,
            actionType: action.actionType,
            actionValue: action.actionValue,
          );
          return;
        }
        final slug = item['slug']?.toString();
        if (slug != null && slug.isNotEmpty) {
          handleHomeAction(context, actionType: 'brand', actionValue: slug);
        }
      },
      child: Container(
        width: fullWidth ? double.infinity : 100.w,
        margin: fullWidth ? EdgeInsets.only(bottom: 12.h) : null,
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52.r,
              height: 52.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item['logo'] == null
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : Colors.grey.shade50,
                border: Border.all(color: Colors.grey.shade100, width: 1),
                image: item['logo'] != null
                    ? DecorationImage(
                        image: NetworkImage(item['logo'].toString()),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: item['logo'] == null
                  ? Center(
                      child: Text(
                        (item['name']?.toString() ?? ' ')
                            .substring(0, 1)
                            .toUpperCase(),
                        style: context.text.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : null,
            ),
            AppSizes.h(8),
            Text(
              item['name']?.toString() ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CouponCard extends StatefulWidget {
  final CouponModel coupon;
  final bool fullWidth;

  const _CouponCard({required this.coupon, required this.fullWidth});

  @override
  State<_CouponCard> createState() => _CouponCardState();
}

class _CouponCardState extends State<_CouponCard> {
  bool _isCopied = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coupon = widget.coupon;

    if (coupon.code.isEmpty) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () async {
        final copiedMessage = AppStrings.couponCopied.tr(context);
        await Clipboard.setData(ClipboardData(text: coupon.code));
        if (!mounted) return;
        AppToast.showSuccess(this.context, copiedMessage);
        setState(() => _isCopied = true);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => _isCopied = false);
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: widget.fullWidth ? double.infinity : 130.w,
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: _isCopied
                ? Colors.green.withValues(alpha: 0.5)
                : theme.dividerColor.withValues(alpha: 0.08),
            width: _isCopied ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isCopied
                  ? Colors.green.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(2.r),
                  decoration: BoxDecoration(
                    color: (_isCopied ? Colors.green : AppColors.primary)
                        .withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isCopied ? Icons.check_circle : Icons.local_offer_outlined,
                    color: _isCopied ? Colors.green : AppColors.primary,
                    size: 16.r,
                  ),
                ),
                AppSizes.w(6),
                Flexible(
                  child: Text(
                    coupon.discountLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: _isCopied ? Colors.green : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            AppSizes.h(8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                coupon.code,
                maxLines: 1,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _isCopied ? Colors.green : theme.hintColor,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            AppSizes.h(8),
            Text(
              _isCopied
                  ? AppStrings.couponCopied.tr(context)
                  : AppStrings.copy.tr(context),
              style: context.text.labelSmall?.copyWith(
                color: _isCopied ? Colors.green : AppColors.primary,
                fontWeight: FontWeight.bold,
                decoration: _isCopied ? null : TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CouponModel {
  final String code;
  final String discountLabel;

  const CouponModel({required this.code, required this.discountLabel});

  factory CouponModel.fromMap(Map<String, dynamic> map) {
    return CouponModel(
      code: map['code']?.toString() ?? '',
      discountLabel:
          map['discount_label']?.toString() ?? map['code']?.toString() ?? '',
    );
  }
}
