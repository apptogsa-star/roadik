import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/stores/presentation/pages/store_details_screen.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:url_launcher/url_launcher.dart';

class MapPlacePopup extends StatelessWidget {
  final Map<String, dynamic> place;
  final VoidCallback? onOpenChat;

  const MapPlacePopup({
    super.key,
    required this.place,
    this.onOpenChat,
  });

  static void show(BuildContext context, Map<String, dynamic> place, {VoidCallback? onOpenChat}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MapPlacePopup(place: place, onOpenChat: onOpenChat),
    );
  }

  Future<void> _launchDirections(double? lat, double? lng) async {
    final latitude = lat ?? 30.0444;
    final longitude = lng ?? 31.2357;
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchWhatsApp(String? phone) async {
    final cleanPhone = (phone ?? '201012345678').replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchPhoneCall(String? phone) async {
    final phoneNum = phone ?? '201012345678';
    final uri = Uri.parse('tel:$phoneNum');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLive = place['isLive'] == true;
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final cardBg = c.surface;

    final name = place['name']?.toString() ?? 'مركز القاهرة للإطارات والبطاريات';
    final category = place['category']?.toString() ?? 'محل إطارات';
    final city = place['city']?.toString() ?? 'Cairo';
    final branch = place['branch']?.toString() ?? 'Downtown Branch';
    final street = place['address']?.toString() ?? 'Ramses Square';
    final phone = place['phone']?.toString() ?? (isLive ? null : '+201012345678');
    final lat = (place['latitude'] as num?)?.toDouble() ?? 30.0444;
    final lng = (place['longitude'] as num?)?.toDouble() ?? 31.2357;
    final imageUrl = place['imageUrl']?.toString() ?? '';
    final slug = place['slug']?.toString() ?? place['id']?.toString() ?? 'cairo-tires';

    return SafeArea(
      child: Container(
        margin: EdgeInsets.only(left: 14.w, right: 14.w, bottom: 16.h),
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 25,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Header: Business Logo, Title, Address & Close Button (Screenshot 4)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo Avatar
                Container(
                  width: 58.r,
                  height: 58.r,
                  decoration: BoxDecoration(
                    color: c.surfaceSecondary,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: c.border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13.r),
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildFallbackLogo(category),
                          )
                        : _buildFallbackLogo(category),
                  ),
                ),
                SizedBox(width: 14.w),

                // Business Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: c.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        '$category · $city',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: c.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '$branch - $street',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: c.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Close Button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16.sp,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // Button 1: عرض النشاط التجاري (Screenshot 4 - Black Primary Button)
            SizedBox(
              height: 44.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E2129),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  if (isLive) {
                    navigator.pushNamed(AppRoutes.sellerProfile, arguments: {
                      'business_slug': slug,
                      'is_demo': false,
                    });
                  } else {
                    navigator.push(MaterialPageRoute(
                      builder: (_) => StoreDetailsScreen(storeId: slug),
                    ));
                  }
                },
                child: Text(
                  AppStrings.viewBusiness.tr(context),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),

            // Button 2: الحصول على الاتجاهات (Screenshot 4 - Light Blue Outline/Button)
            SizedBox(
              height: 42.h,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: isDark ? const Color(0xFF0F2942) : const Color(0xFFF0F9FF),
                  side: const BorderSide(color: Color(0xFF38BDF8), width: 1.2),
                  foregroundColor: const Color(0xFF0284C7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: () => _launchDirections(lat, lng),
                icon: const Icon(Icons.directions_rounded, size: 18, color: Color(0xFF0284C7)),
                label: Text(
                  AppStrings.getDirections.tr(context),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0284C7),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),

            // Row 3: واتساب (Green) & اتصال (Outline)
            Row(
              children: [
                // WhatsApp Button
                Expanded(
                  child: SizedBox(
                    height: 40.h,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: isDark ? const Color(0xFF0F3924) : const Color(0xFFDCFCE7),
                        side: const BorderSide(color: Color(0xFF22C55E), width: 1.2),
                        foregroundColor: const Color(0xFF16A34A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      onPressed: () => _launchWhatsApp(phone),
                      icon: const Icon(Icons.chat_rounded, size: 16, color: Color(0xFF16A34A)),
                      label: Text(
                        AppStrings.whatsapp.tr(context),
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF16A34A),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),

                // Call Button
                Expanded(
                  child: SizedBox(
                    height: 40.h,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: c.surface,
                        side: BorderSide(color: c.border, width: 1.2),
                        foregroundColor: c.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      onPressed: () => _launchPhoneCall(phone),
                      icon: Icon(Icons.phone_outlined, size: 16, color: isDark ? Colors.white70 : Colors.black87),
                      label: Text(
                        AppStrings.callAction.tr(context),
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackLogo(String category) {
    IconData icon = Icons.storefront_rounded;
    Color color = AppColors.roadikRed;

    if (category.contains('إطارات') || category.contains('بطاريات')) {
      icon = Icons.battery_charging_full_rounded;
      color = const Color(0xFFEC4899);
    } else if (category.contains('وقود') || category.contains('بنزين')) {
      icon = Icons.local_gas_station_rounded;
      color = const Color(0xFFF97316);
    } else if (category.contains('ميكانيكا') || category.contains('ورش')) {
      icon = Icons.build_rounded;
      color = const Color(0xFF10B981);
    } else if (category.contains('ونش')) {
      icon = Icons.local_shipping_rounded;
      color = const Color(0xFF3B82F6);
    } else if (category.contains('معرض') || category.contains('سيارات')) {
      icon = Icons.directions_car_filled_rounded;
      color = const Color(0xFF06B6D4);
    }

    return Container(
      color: color.withValues(alpha: 0.12),
      child: Center(
        child: Icon(icon, color: color, size: 28.sp),
      ),
    );
  }
}
