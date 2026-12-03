import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class HomeCategoryVisualSpec {
  const HomeCategoryVisualSpec({
    required this.icon,
    required this.accent,
    this.fallbackAssetPath,
  });

  final IconData icon;
  final Color accent;
  final String? fallbackAssetPath;

  static bool hasUsableRemoteImage(String? imageUrl) {
    final trimmed = imageUrl?.trim() ?? '';
    if (trimmed.isEmpty || !trimmed.startsWith('http')) return false;
    final lower = trimmed.toLowerCase();
    return !lower.endsWith('/placeholder.png') &&
        !lower.endsWith('/placeholder.jpg') &&
        !lower.endsWith('/default.png');
  }

  static HomeCategoryVisualSpec resolve({
    required String slug,
    required String name,
    int index = 0,
  }) {
    final token = '${slug.toLowerCase()} ${name.toLowerCase()}';

    if (slug == 'maintenance-repair') {
      return const HomeCategoryVisualSpec(
        icon: Icons.build_rounded,
        accent: AppColors.roadikYellow,
        fallbackAssetPath: 'assets/images/categories/cat_maintenance.webp',
      );
    }
    if (slug == 'vehicles') {
      return const HomeCategoryVisualSpec(
        icon: Icons.directions_car_rounded,
        accent: AppColors.roadikRed,
        fallbackAssetPath: 'assets/images/categories/cat_vehicles.webp',
      );
    }
    if (slug == 'detailing-protection') {
      return const HomeCategoryVisualSpec(
        icon: Icons.auto_awesome_rounded,
        accent: Color(0xFF00BCD4),
        fallbackAssetPath: 'assets/images/categories/cat_detailing.webp',
      );
    }
    if (slug == 'roadside-assistance') {
      return const HomeCategoryVisualSpec(
        icon: Icons.car_crash_rounded,
        accent: Color(0xFFFF5722),
        fallbackAssetPath: 'assets/images/categories/cat_roadside.webp',
      );
    }
    if (slug == 'products') {
      return const HomeCategoryVisualSpec(
        icon: Icons.inventory_2_rounded,
        accent: Color(0xFF9C27B0),
        fallbackAssetPath: 'assets/images/categories/cat_accessories.webp',
      );
    }
    if (slug == 'tires-batteries') {
      return const HomeCategoryVisualSpec(
        icon: Icons.tire_repair_rounded,
        accent: Color(0xFFFF9800),
        fallbackAssetPath: 'assets/images/categories/cat_tires_batteries.webp',
      );
    }

    if (token.contains('rent') || token.contains('تأجير') || token.contains('ايجار')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.car_rental_rounded,
        accent: Color(0xFF38BDF8),
      );
    }
    if (token.contains('used') || token.contains('مستعمل')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.directions_car_filled_rounded,
        accent: Color(0xFFFF9800),
      );
    }
    if (token.contains('new') ||
        token.contains('vehicle') ||
        token.contains('car') ||
        token.contains('سيار')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.directions_car_rounded,
        accent: AppColors.roadikYellow,
      );
    }
    if (token.contains('تكييف') ||
        token.contains('ac') ||
        token.contains('air') ||
        token.contains('conditioning')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.ac_unit_rounded,
        accent: Color(0xFF22D3EE),
      );
    }
    if (token.contains('electric') || token.contains('كهرب')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.electric_bolt_rounded,
        accent: Color(0xFFFACC15),
      );
    }
    if (token.contains('maint') ||
        token.contains('repair') ||
        token.contains('صيان') ||
        token.contains('ميكانيك') ||
        token.contains('ورشة') ||
        token.contains('ورش') ||
        token.contains('عفش')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.build_rounded,
        accent: AppColors.roadikYellow,
      );
    }
    if (token.contains('tire') ||
        token.contains('battery') ||
        token.contains('إطار') ||
        token.contains('بطار')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.tire_repair_rounded,
        accent: Color(0xFFFF9800),
      );
    }
    if (token.contains('detail') ||
        token.contains('ppf') ||
        token.contains('nano') ||
        token.contains('حماي') ||
        token.contains('نانو')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.auto_awesome_rounded,
        accent: Color(0xFF00BCD4),
      );
    }
    if (token.contains('roadside') ||
        token.contains('tow') ||
        token.contains('ونش') ||
        token.contains('إنقاذ') ||
        token.contains('طريق')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.local_shipping_rounded,
        accent: Color(0xFFFF5722),
      );
    }
    if (token.contains('part') ||
        token.contains('oil') ||
        token.contains('قطع') ||
        token.contains('غيار') ||
        token.contains('زيت')) {
      return const HomeCategoryVisualSpec(
        icon: Icons.settings_suggest_rounded,
        accent: Color(0xFFA855F7),
      );
    }

    const palette = [
      AppColors.roadikYellow,
      Color(0xFF38BDF8),
      Color(0xFFFF5722),
      Color(0xFF22D3EE),
      Color(0xFFA855F7),
      Color(0xFFFF9800),
    ];
    return HomeCategoryVisualSpec(
      icon: Icons.grid_view_rounded,
      accent: palette[index % palette.length],
    );
  }
}

/// 2-column photographic category card matching [RoadikCategoriesGrid] styling.
class HomeCategoryPhotoCard extends StatelessWidget {
  const HomeCategoryPhotoCard({
    super.key,
    required this.name,
    required this.slug,
    required this.onTap,
    this.imageUrl,
    this.index = 0,
  });

  final String name;
  final String slug;
  final String? imageUrl;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spec = HomeCategoryVisualSpec.resolve(
      slug: slug,
      name: name,
      index: index,
    );
    final useRemoteImage = HomeCategoryVisualSpec.hasUsableRemoteImage(imageUrl);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.08),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.40 : 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (useRemoteImage)
                CachedNetworkImage(
                  imageUrl: imageUrl!.trim(),
                  fit: BoxFit.cover,
                  placeholder: (_, _) => _buildFallbackArtwork(spec),
                  errorWidget: (_, _, _) => _buildFallbackArtwork(spec),
                )
              else
                _buildFallbackArtwork(spec),

              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.35),
                        Colors.black.withValues(alpha: 0.92),
                      ],
                      stops: const [0.35, 0.65, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 8.w,
                right: 8.w,
                bottom: 7.h,
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize:
                        Localizations.localeOf(context).languageCode == 'en'
                        ? 11.5.sp
                        : 13.5.sp,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                    shadows: const [
                      Shadow(
                        color: Colors.black87,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackArtwork(HomeCategoryVisualSpec spec) {
    if (spec.fallbackAssetPath != null) {
      return Image.asset(
        spec.fallbackAssetPath!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildStyledIconCanvas(spec),
      );
    }
    return _buildStyledIconCanvas(spec);
  }

  Widget _buildStyledIconCanvas(HomeCategoryVisualSpec spec) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A202E),
            const Color(0xFF111520),
            const Color(0xFF0B0D12),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.25),
                  radius: 0.95,
                  colors: [
                    spec.accent.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0.0, -0.22),
            child: Container(
              width: 52.r,
              height: 52.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: spec.accent.withValues(alpha: 0.14),
                border: Border.all(
                  color: spec.accent.withValues(alpha: 0.38),
                  width: 1.1,
                ),
              ),
              child: Icon(spec.icon, color: spec.accent, size: 26.r),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sleek horizontal pill chip for Roadik dynamic categories (`chips` mode).
class HomeCategoryChipPill extends StatelessWidget {
  const HomeCategoryChipPill({
    super.key,
    required this.name,
    required this.slug,
    required this.onTap,
    this.imageUrl,
    this.index = 0,
  });

  final String name;
  final String slug;
  final String? imageUrl;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spec = HomeCategoryVisualSpec.resolve(
      slug: slug,
      name: name,
      index: index,
    );
    final useRemoteImage = HomeCategoryVisualSpec.hasUsableRemoteImage(imageUrl);
    final iconAccent = isDark
        ? spec.accent
        : Theme.of(context).colorScheme.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.r),
        child: Container(
          padding: EdgeInsetsDirectional.fromSTEB(6.w, 6.h, 14.w, 6.h),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF151924) : Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF283044)
                  : Colors.black.withValues(alpha: 0.08),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (useRemoteImage)
                ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl!.trim(),
                    width: 28.r,
                    height: 28.r,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => _buildIconCircle(spec.icon, iconAccent),
                    errorWidget: (_, _, _) =>
                        _buildIconCircle(spec.icon, iconAccent),
                  ),
                )
              else
                _buildIconCircle(spec.icon, iconAccent),
              SizedBox(width: 8.w),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF111827),
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconCircle(IconData icon, Color accent) {
    return Container(
      width: 28.r,
      height: 28.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: 0.14),
        border: Border.all(
          color: accent.withValues(alpha: 0.30),
          width: 0.8,
        ),
      ),
      child: Icon(icon, size: 15.r, color: accent),
    );
  }
}
