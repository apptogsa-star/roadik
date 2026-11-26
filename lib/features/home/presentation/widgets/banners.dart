import 'package:roadik/config/routes/app_routes.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';

class _CuratedBannerItem {
  final String titleKey;
  final String subtitleKey;
  final String badgeTextKey;
  final Color badgeColor;
  final String assetPath;
  final String categoryId;
  final String categoryName;

  const _CuratedBannerItem({
    required this.titleKey,
    required this.subtitleKey,
    required this.badgeTextKey,
    required this.badgeColor,
    required this.assetPath,
    required this.categoryId,
    required this.categoryName,
  });
}

class HomePageBanners extends StatefulWidget {
  final List<BannerModel> banners;
  final bool allowCuratedFallback;
  const HomePageBanners({
    super.key,
    required this.banners,
    this.allowCuratedFallback = true,
  });

  @override
  State<HomePageBanners> createState() => _HomePageBannersState();
}

class _HomePageBannersState extends State<HomePageBanners> {
  int _currentIndex = 0;

  static const List<_CuratedBannerItem> _curatedBanners = [
    _CuratedBannerItem(
      titleKey: AppStrings.curatedBanner1Title,
      subtitleKey: AppStrings.curatedBanner1Subtitle,
      badgeTextKey: AppStrings.curatedBanner1Badge,
      badgeColor: AppColors.roadikRed,
      assetPath: 'assets/images/categories/cat_roadside.webp',
      categoryId: 'roadside-assistance',
      categoryName: AppStrings.roadsideAssistance,
    ),
    _CuratedBannerItem(
      titleKey: AppStrings.curatedBanner2Title,
      subtitleKey: AppStrings.curatedBanner2Subtitle,
      badgeTextKey: AppStrings.curatedBanner2Badge,
      badgeColor: AppColors.roadikYellow,
      assetPath: 'assets/images/categories/cat_maintenance.webp',
      categoryId: 'maintenance-repair',
      categoryName: AppStrings.maintenanceAndRepair,
    ),
    _CuratedBannerItem(
      titleKey: AppStrings.curatedBanner3Title,
      subtitleKey: AppStrings.curatedBanner3Subtitle,
      badgeTextKey: AppStrings.curatedBanner3Badge,
      badgeColor: Color(0xFFFF9800),
      assetPath: 'assets/images/categories/cat_tires_batteries.webp',
      categoryId: 'tires-batteries',
      categoryName: AppStrings.tiresAndBatteries,
    ),
    _CuratedBannerItem(
      titleKey: AppStrings.curatedBanner4Title,
      subtitleKey: AppStrings.curatedBanner4Subtitle,
      badgeTextKey: AppStrings.curatedBanner4Badge,
      badgeColor: Color(0xFF00BCD4),
      assetPath: 'assets/images/categories/cat_detailing.webp',
      categoryId: 'detailing-protection',
      categoryName: AppStrings.careAndDetailing,
    ),
    _CuratedBannerItem(
      titleKey: AppStrings.curatedBanner5Title,
      subtitleKey: AppStrings.curatedBanner5Subtitle,
      badgeTextKey: AppStrings.curatedBanner5Badge,
      badgeColor: AppColors.roadikYellow,
      assetPath: 'assets/images/categories/cat_vehicles.webp',
      categoryId: 'vehicles',
      categoryName: AppStrings.showroomsAndCars,
    ),
  ];

  void _handleBannerTap(BannerModel banner) {
    if (banner.deepLink != null) {
      handleHomeDeepLink(context, banner.deepLink);
      return;
    }
    if (banner.link != null) {
      final link = banner.link!;
      if (link['type'] != 'url') return;
      final value = link['url']?.toString();
      final uri = value == null ? null : Uri.tryParse(value);
      if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
        launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
    }
    final buttonUrl = banner.buttonUrl ?? '';
    if (buttonUrl.isEmpty) return;

    final uri = Uri.tryParse(buttonUrl);
    final segments = uri?.pathSegments ?? const <String>[];
    final actionType = segments.contains('products')
        ? 'product'
        : segments.contains('categories')
        ? 'category'
        : (segments.contains('stores') || segments.contains('brands'))
        ? 'brand'
        : 'external_link';
    final actionValue = segments.isNotEmpty ? segments.last : buttonUrl;

    handleHomeAction(context, actionType: actionType, actionValue: actionValue);
  }

  void _handleCuratedTap(_CuratedBannerItem item) {
    Navigator.pushNamed(
      context,
      AppRoutes.categoryScreen,
      arguments: {
        'category_slug': item.categoryId,
        'category': item.categoryName,
        'initialExploreFocus': 'businesses',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // If backend provided valid banners with images, use them; otherwise use curated automotive slides
    final hasValidRemoteBanners =
        widget.banners.isNotEmpty &&
        widget.banners.any(
          (b) => b.image.isNotEmpty && b.image.startsWith('http'),
        );

    if (!hasValidRemoteBanners && !widget.allowCuratedFallback) {
      return const SizedBox.shrink();
    }

    final itemCount = hasValidRemoteBanners
        ? widget.banners.length
        : _curatedBanners.length;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 3.h),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15.r),
              child: CarouselSlider(
                key: const PageStorageKey('home_banners'),
                items: hasValidRemoteBanners
                    ? widget.banners.map((banner) {
                        return GestureDetector(
                          onTap: () => _handleBannerTap(banner),
                          child: CustomNetworkImage(
                            imageUrl: banner.image,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        );
                      }).toList()
                    : _curatedBanners.map((curated) {
                        return GestureDetector(
                          onTap: () => _handleCuratedTap(curated),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Background Automotive Image
                              Image.asset(
                                curated.assetPath,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                              // Gradient Overlay for text legibility
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.35),
                                      Colors.black.withValues(alpha: 0.85),
                                    ],
                                  ),
                                ),
                              ),
                              // Content Overlay
                              Positioned(
                                left: 14.w,
                                right: 14.w,
                                bottom: 12.h,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Category Tag Badge
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 3.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: curated.badgeColor,
                                        borderRadius: BorderRadius.circular(
                                          6.r,
                                        ),
                                      ),
                                      child: Text(
                                        curated.badgeTextKey.tr(context),
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    // Title
                                    Text(
                                      curated.titleKey.tr(context),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        shadows: const [
                                          Shadow(
                                            color: Colors.black,
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 2.h),
                                    // Subtitle
                                    Text(
                                      curated.subtitleKey.tr(context),
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11.sp,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                options: CarouselOptions(
                  height: 165.h,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 4),
                  autoPlayAnimationDuration: const Duration(milliseconds: 600),
                  viewportFraction: 1.0,
                  enableInfiniteScroll: true,
                  onPageChanged: (index, reason) {
                    if (mounted) {
                      setState(() {
                        _currentIndex = index;
                      });
                    }
                  },
                ),
              ),
            ),
          ),
        ),
        AppSizes.h(2),
        // Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(itemCount, (index) {
            final isActive = _currentIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: isActive ? 20.w : 6.w,
              height: 5.h,
              margin: EdgeInsets.symmetric(horizontal: 2.5.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                color: isActive
                    ? AppColors.roadikYellow
                    : Colors.white.withValues(alpha: 0.2),
              ),
            );
          }),
        ),
      ],
    );
  }
}
