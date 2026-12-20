import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/home/data/models/curated_banner_item.dart';
import 'package:roadik/features/home/presentation/utils/home_banner_navigation.dart';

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

  static const List<CuratedBannerItem> _curatedBanners = [
    CuratedBannerItem(
      titleKey: AppStringsCatalog06.curatedBanner1Title,
      subtitleKey: AppStringsCatalog06.curatedBanner1Subtitle,
      badgeTextKey: AppStringsCatalog06.curatedBanner1Badge,
      badgeColor: AppColors.roadikRed,
      assetPath: 'assets/images/categories/cat_roadside.webp',
      categoryId: 'roadside-assistance',
      categoryName: AppStringsCatalog01.roadsideAssistance,
    ),
    CuratedBannerItem(
      titleKey: AppStringsCatalog06.curatedBanner2Title,
      subtitleKey: AppStringsCatalog06.curatedBanner2Subtitle,
      badgeTextKey: AppStringsCatalog07.curatedBanner2Badge,
      badgeColor: AppColors.roadikYellow,
      assetPath: 'assets/images/categories/cat_maintenance.webp',
      categoryId: 'maintenance-repair',
      categoryName: AppStringsCatalog10.maintenanceAndRepair,
    ),
    CuratedBannerItem(
      titleKey: AppStringsCatalog07.curatedBanner3Title,
      subtitleKey: AppStringsCatalog07.curatedBanner3Subtitle,
      badgeTextKey: AppStringsCatalog07.curatedBanner3Badge,
      badgeColor: Color(0xFFFF9800),
      assetPath: 'assets/images/categories/cat_tires_batteries.webp',
      categoryId: 'tires-batteries',
      categoryName: AppStringsCatalog10.tiresAndBatteries,
    ),
    CuratedBannerItem(
      titleKey: AppStringsCatalog07.curatedBanner4Title,
      subtitleKey: AppStringsCatalog07.curatedBanner4Subtitle,
      badgeTextKey: AppStringsCatalog07.curatedBanner4Badge,
      badgeColor: Color(0xFF00BCD4),
      assetPath: 'assets/images/categories/cat_detailing.webp',
      categoryId: 'detailing-protection',
      categoryName: AppStringsCatalog10.careAndDetailing,
    ),
    CuratedBannerItem(
      titleKey: AppStringsCatalog07.curatedBanner5Title,
      subtitleKey: AppStringsCatalog07.curatedBanner5Subtitle,
      badgeTextKey: AppStringsCatalog07.curatedBanner5Badge,
      badgeColor: AppColors.roadikYellow,
      assetPath: 'assets/images/categories/cat_vehicles.webp',
      categoryId: 'vehicles',
      categoryName: AppStringsCatalog10.showroomsAndCars,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Prefer server slides when provided; fall back to curated slides only when allowed.
    final hasValidRemoteBanners =
        widget.banners.isNotEmpty &&
        widget.banners.any((b) => b.hasRemoteImage);
    final useRemoteBanners =
        hasValidRemoteBanners ||
        (!widget.allowCuratedFallback && widget.banners.isNotEmpty);

    if (!useRemoteBanners && !widget.allowCuratedFallback) {
      return const SizedBox.shrink();
    }

    final c = AppColors.of(context);
    final isDark = c.isDark;
    final itemCount = useRemoteBanners
        ? widget.banners.length
        : _curatedBanners.length;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 3.h),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: isDark ? const Color(0xFF262C3A) : c.border,
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.10),
                  blurRadius: isDark ? 14 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15.r),
              child: CarouselSlider(
                key: const PageStorageKey('home_banners'),
                items: useRemoteBanners
                    ? widget.banners
                          .map((banner) => _buildRemoteBannerSlide(context, banner))
                          .toList()
                    : _curatedBanners.map((curated) {
                        return GestureDetector(
                          onTap: () => HomeBannerNavigation.openCurated(
                            context,
                            curated,
                          ),
                          child: _BannerSlideOverlay(
                            background: Image.asset(
                              curated.assetPath,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                            badgeText: curated.badgeTextKey.tr(context),
                            badgeColor: curated.badgeColor,
                            title: curated.titleKey.tr(context),
                            subtitle: curated.subtitleKey.tr(context),
                          ),
                        );
                      }).toList(),
                options: CarouselOptions(
                  aspectRatio: 2 / 1,
                  autoPlay: itemCount > 1,
                  autoPlayInterval: const Duration(seconds: 4),
                  autoPlayAnimationDuration: const Duration(milliseconds: 600),
                  viewportFraction: 1.0,
                  enableInfiniteScroll: itemCount > 1,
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
        if (itemCount > 1) ...[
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
                      ? (isDark ? AppColors.roadikYellow : c.primary)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.22)
                          : Colors.black.withValues(alpha: 0.18)),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _buildRemoteBannerSlide(BuildContext context, BannerModel banner) {
    final imageWidget = CustomNetworkImage(
      imageUrl: banner.image,
      fallbackImageUrl: banner.fallbackImage,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
    );
    final hasOverlayText =
        (banner.title?.isNotEmpty ?? false) ||
        (banner.description?.isNotEmpty ?? false) ||
        (banner.buttonText?.isNotEmpty ?? false);

    return GestureDetector(
      onTap: () => HomeBannerNavigation.handleTap(context, banner),
      child: hasOverlayText
          ? _BannerSlideOverlay(
              background: imageWidget,
              badgeText: banner.buttonText,
              badgeColor: AppColors.roadikYellow,
              title: banner.title,
              subtitle: banner.description,
            )
          : imageWidget,
    );
  }
}

class _BannerSlideOverlay extends StatelessWidget {
  final Widget background;
  final String? badgeText;
  final Color badgeColor;
  final String? title;
  final String? subtitle;

  const _BannerSlideOverlay({
    required this.background,
    required this.badgeColor,
    this.badgeText,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        background,
        DecoratedBox(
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
        Positioned(
          left: 14.w,
          right: 14.w,
          bottom: 12.h,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (badgeText != null && badgeText!.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 3.h,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    badgeText!,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
              ],
              if (title != null && title!.isNotEmpty) ...[
                Text(
                  title!,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    shadows: const [
                      Shadow(color: Colors.black, blurRadius: 4),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  SizedBox(height: 2.h),
              ],
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: TextStyle(color: Colors.white70, fontSize: 11.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
