import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/explore/presentation/pages/live_business_profile_screen.dart';
import 'package:roadik/injection_container.dart';

class FollowingBusinessesScreen extends StatefulWidget {
  const FollowingBusinessesScreen({super.key, this.api});

  final BusinessDetailApi? api;

  @override
  State<FollowingBusinessesScreen> createState() =>
      _FollowingBusinessesScreenState();
}

class _FollowingBusinessesScreenState extends State<FollowingBusinessesScreen> {
  late final BusinessDetailApi _api = widget.api ?? sl<BusinessDetailApi>();
  List<BusinessSummary> _items = const [];
  bool _loading = true;
  bool _hasMore = false;
  int _page = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool next = false}) async {
    final nextPage = next ? _page + 1 : 1;
    setState(() {
      _loading = true;
      if (!next) _error = null;
    });

    try {
      final response = await _api.getFollowing(page: nextPage);
      if (!mounted) return;
      setState(() {
        _page = nextPage;
        _items = next ? [..._items, ...response.items] : response.items;
        _hasMore = response.hasMore;
        _loading = false;
      });
    } on DioException catch (dioError) {
      if (!mounted) return;
      setState(() {
        _error = ApiResponseParser.exceptionFromDio(dioError).message;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is Exception
            ? error.toString()
            : error.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    if (!AppPreferences().isLoggedIn) {
      return Scaffold(
        backgroundColor: colors.surface,
        appBar: MainAppbar(
          title: AppStringsCatalog07.followingBusinesses.tr(context),
          showBottomBorder: true,
        ),
        body: RoadikGuestPlaceholder(
          icon: Icons.storefront_outlined,
          title: AppStringsCatalog07.followingBusinesses.tr(context),
          message: AppStringsCatalog10.guestModeMessage.tr(context),
          onLoggedIn: _load,
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: MainAppbar(
        title: AppStringsCatalog07.followingBusinesses.tr(context),
        showBottomBorder: true,
      ),
      body: _loading && _items.isEmpty
          ? _buildFollowingShimmer()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 56.h,
                        horizontal: 12.w,
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          vertical: 32.h,
                          horizontal: 20.w,
                        ),
                        decoration: BoxDecoration(
                          color: colors.cardBackground,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 68.r,
                              height: 68.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.roadikRed.withValues(
                                  alpha: colors.isDark ? 0.14 : 0.10,
                                ),
                                border: Border.all(
                                  color: AppColors.roadikRed.withValues(
                                    alpha: 0.35,
                                  ),
                                  width: 1.2,
                                ),
                              ),
                              child: Icon(
                                Icons.wifi_off_rounded,
                                color: AppColors.roadikRed,
                                size: 30.r,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              Localizations.localeOf(context).languageCode == 'ar'
                                  ? 'تعذر تحميل الأنشطة'
                                  : 'Couldn\'t load businesses',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 12.5.sp,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                                foregroundColor: colors.isDark
                                    ? Colors.black
                                    : Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 22.w,
                                  vertical: 10.h,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                              onPressed: _load,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: Text(
                                AppStringsCatalog04.retry.tr(context),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_items.isEmpty && _error == null)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 48.h,
                        horizontal: 24.w,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68.r,
                            height: 68.r,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.cardBackground,
                              border: Border.all(
                                color: colors.border.withValues(alpha: 0.6),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.storefront_outlined,
                              color: colors.isDark
                                  ? AppColors.roadikYellow
                                  : colors.primary,
                              size: 32.r,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            AppStringsCatalog07.followingBusinesses.tr(context),
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 15.sp,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            Localizations.localeOf(context).languageCode == 'ar'
                                ? 'لم تقم بمتابعة أي ورش أو معارض حتى الآن. تابع الأنشطة للوصول السريع إليها هنا.'
                                : 'You haven\'t followed any businesses yet. Follow businesses for quick access here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 12.sp,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final business in _items)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.border),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          leading: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.isDark
                                    ? AppColors.roadikYellow
                                    : colors.primary,
                                width: 1.2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 20.r,
                              backgroundColor: colors.bg,
                              backgroundImage: business.logoUrl != null
                                  ? NetworkImage(business.logoUrl!)
                                  : null,
                              child: business.logoUrl == null
                                  ? Icon(
                                      Icons.storefront_rounded,
                                      color: colors.isDark
                                          ? AppColors.roadikYellow
                                          : colors.primary,
                                      size: 20,
                                    )
                                  : null,
                            ),
                          ),
                          title: Text(
                            business.name,
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        subtitle: Text(
                          business.city,
                          style: TextStyle(color: colors.textSecondary, fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: colors.textSecondary,
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  LiveBusinessProfileScreen(slug: business.slug),
                            ),
                          );
                          if (mounted) await _load();
                        },
                      ),
                    ),
                  ),
                  if (_hasMore)
                    TextButton(
                      onPressed: _loading ? null : () => _load(next: true),
                      child: Text(AppStringsCatalog02.more.tr(context)),
                    ),
                  if (_loading && _items.isNotEmpty)
                    const Center(child: CircularProgressIndicator()),
                ],
              ),
            ),
    );
  }

  Widget _buildFollowingShimmer() {
    final colors = AppColors.of(context);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            CustomShimmer.circular(radius: 20.r),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const CustomShimmer.rectangular(
                      height: 14,
                      width: 120,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const CustomShimmer.rectangular(
                      height: 10,
                      width: 70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
