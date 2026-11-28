import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';
import 'package:roadik/features/explore/presentation/business_follow_coordinator.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_api.dart'
    hide BusinessBranch;
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/data/feed_reel_adapter.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_report_sheet.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/injection_container.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/live_business_profile_card_widgets.dart';

class LiveBusinessProfileScreen extends StatefulWidget {
  const LiveBusinessProfileScreen({
    super.key,
    this.slug,
    this.businessApi,
    this.feedApi,
    this.writeApi,
  });

  final String? slug;
  final BusinessDetailApi? businessApi;
  final FeedApi? feedApi;
  final BusinessWriteApi? writeApi;

  @override
  State<LiveBusinessProfileScreen> createState() =>
      _LiveBusinessProfileScreenState();
}

class _LiveBusinessProfileScreenState extends State<LiveBusinessProfileScreen> {
  late final BusinessDetailApi _api =
      widget.businessApi ?? sl<BusinessDetailApi>();
  late final FeedApi _feedApi = widget.feedApi ?? sl<FeedApi>();
  late final BusinessWriteApi _writeApi =
      widget.writeApi ?? sl<BusinessWriteApi>();
  String? _resolvedSlug;
  BusinessDetail? _business;
  List<BusinessReview> _reviews = const [];
  int _reviewsPage = 0;
  bool _reviewsHasMore = false;
  bool _reviewsLoading = false;
  bool _loading = true;
  bool _working = false;
  bool _isDescriptionExpanded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _resolvedSlug = widget.slug;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _updateBusinessProfileState(VoidCallback action) => setState(action);

  String _message(Object error) => error is DioException
      ? ApiResponseParser.exceptionFromDio(error).message
      : error.toString();

  void _notice(Object error) => AppToast.showInfo(context, _message(error));

  String _buildBranchesLocationText(BusinessDetail business) {
    if (business.branches.isNotEmpty) {
      final parts = <String>[];
      for (final b in business.branches) {
        final loc = [
          b.city,
          b.name,
        ].where((s) => s.trim().isNotEmpty).join(' · ');
        if (loc.isNotEmpty && !parts.contains(loc)) {
          parts.add(loc);
        }
      }
      if (parts.isNotEmpty) {
        return parts.join(' | ');
      }
    }
    return business.city ?? '';
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw;
    }
  }

  Future<void> _load() async {
    final locale = Localizations.localeOf(context).languageCode;
    _updateBusinessProfileState(() {
      _loading = true;
      _error = null;
    });
    try {
      var targetSlug = _resolvedSlug;
      if (targetSlug == null || targetSlug.isEmpty) {
        final profileState = await _writeApi.getProfile();
        targetSlug =
            profileState.profile?.fields['slug']?.toString() ??
            profileState.profile?.fields['public_id']?.toString() ??
            profileState.profile?.id.toString();
        if (targetSlug == null || targetSlug.isEmpty) {
          throw const FormatException('لم يتم العثور على ملف تجاري مسجل');
        }
        _resolvedSlug = targetSlug;
      }
      if (AppPreferences().isLoggedIn) {
        await BusinessFollowCoordinator.instance.resume(targetSlug, _feedApi);
      }
      final detail = await _api.getBusiness(targetSlug, locale: locale);
      if (!mounted) return;
      _updateBusinessProfileState(() {
        _business = detail;
        _reviews = detail.reviews;
        _reviewsPage = 0;
        _reviewsHasMore = detail.reviewsCount > detail.reviews.length;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      _updateBusinessProfileState(() {
        _error = _message(error);
        _loading = false;
      });
    }
  }

  Future<void> _loadMoreReviews() async {
    if (_reviewsLoading) return;
    _updateBusinessProfileState(() => _reviewsLoading = true);
    try {
      final slug = _resolvedSlug ?? widget.slug ?? '';
      if (slug.isEmpty) return;
      final page = await _api.getReviews(slug, page: _reviewsPage + 1);
      if (!mounted) return;
      _updateBusinessProfileState(() {
        _reviews = _reviewsPage == 0
            ? page.items
            : [..._reviews, ...page.items];
        _reviewsPage = page.page;
        _reviewsHasMore = page.hasMore;
      });
    } catch (error) {
      if (mounted) _notice(error);
    } finally {
      if (mounted) _updateBusinessProfileState(() => _reviewsLoading = false);
    }
  }

  Future<void> _toggleFollow(BusinessDetail business) async {
    if (!AppPreferences().isLoggedIn) {
      BusinessFollowCoordinator.instance.defer(business.slug);
      Navigator.pushNamed(context, AppRoutes.login);
      return;
    }
    if (!business.canFollow || _working) return;
    _updateBusinessProfileState(() => _working = true);
    try {
      await _feedApi.setFollowing(
        businessSlug: business.slug,
        follow: !business.isFollowing,
      );
      if (mounted) await _load();
    } catch (error) {
      if (mounted) _notice(error);
    } finally {
      if (mounted) _updateBusinessProfileState(() => _working = false);
    }
  }

  Future<void> _openBranchOnMap(BusinessBranch branch) async {
    Uri uri;
    if (branch.latitude != null && branch.longitude != null) {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${branch.latitude},${branch.longitude}',
      );
    } else {
      final query = [
        branch.name,
        branch.city,
        branch.address,
      ].where((s) => s != null && s.trim().isNotEmpty).join(' ');
      uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}',
      );
    }
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  Future<void> _openPrimaryMap(BusinessDetail business) async {
    if (business.branches.isNotEmpty) {
      await _openBranchOnMap(business.branches.first);
    } else {
      final query = [
        business.name,
        business.city,
      ].where((s) => s != null && s.isNotEmpty).join(' ');
      final uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}',
      );
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      } catch (_) {}
    }
  }

  void _handleLocationTap(BusinessDetail business) {
    if (business.branches.length > 1) {
      _showBranchesSheet(business);
    } else {
      _openPrimaryMap(business);
    }
  }

  void _showBranchesSheet(BusinessDetail business) {
    final isDark = context.isDark;
    final cardBg = isDark ? const Color(0xFF18181B) : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF27272A)
        : const Color(0xFFE4E4E7);
    final textPrimary = isDark
        ? const Color(0xFFFAFAFA)
        : const Color(0xFF18181B);
    final textSecondary = isDark
        ? const Color(0xFFA1A1AA)
        : const Color(0xFF71717A);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'فروع النشاط',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                    color: textSecondary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: business.branches.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: cardBorder),
                  itemBuilder: (context, i) {
                    final b = business.branches[i];
                    final fullLoc = [
                      b.name,
                      b.city,
                      b.address,
                    ].where((s) => s != null && s.isNotEmpty).join(' · ');
                    return ListTile(
                      contentPadding: EdgeInsets.symmetric(vertical: 4.h),
                      leading: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color:
                              (isDark
                                      ? AppColors.roadikYellow
                                      : AppColors.roadikRed)
                                  .withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: FaIcon(
                          FontAwesomeIcons.locationDot,
                          size: 14.sp,
                          color: isDark
                              ? AppColors.roadikYellow
                              : AppColors.roadikRed,
                        ),
                      ),
                      title: Text(
                        b.name.isNotEmpty ? b.name : b.city,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        fullLoc,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: textSecondary,
                        ),
                      ),
                      trailing: Icon(
                        Icons.directions_outlined,
                        color: isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed,
                        size: 20.sp,
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _openBranchOnMap(b);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFollowButton({
    required BusinessDetail business,
    required bool isDark,
    required Color accentColor,
    required Color accentContrast,
    required Color cardBorder,
  }) {
    final following = business.isFollowing;
    final bg = following
        ? (isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5))
        : accentColor;
    final fg = following
        ? (isDark ? const Color(0xFFFAFAFA) : const Color(0xFF3F3F46))
        : accentContrast;
    final border = following
        ? (isDark ? const Color(0xFF3F3F46) : const Color(0xFFE4E4E7))
        : Colors.transparent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _working ? null : () => _toggleFollow(business),
        borderRadius: BorderRadius.circular(999.r),
        child: Container(
          height: 30.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999.r),
            border: Border.all(color: border, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                following ? Icons.check_rounded : Icons.add_rounded,
                size: 13.sp,
                color: fg,
              ),
              SizedBox(width: 4.w),
              Text(
                (following
                        ? AppStringsCatalog07.followingStatus
                        : AppStringsCatalog07.followAction)
                    .tr(context),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons({
    required BusinessDetail business,
    required bool isDark,
    required Color accentColor,
    required Color accentContrast,
    required Color secondaryBtnBg,
    required Color secondaryBtnBorder,
    required Color secondaryBtnIcon,
    required Color textSecondary,
  }) {
    final btnBg = isDark ? const Color(0xFF22252E) : const Color(0xFFF4F4F6);
    final btnBorder = isDark
        ? const Color(0xFF333846)
        : const Color(0xFFE4E4E7);
    final iconColor = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _circularActionItem(
          key: const ValueKey('live-business-chat'),
          icon: FontAwesomeIcons.commentDots,
          label: AppStringsCatalog08.askAboutThis.tr(context),
          bgColor: btnBg,
          iconColor: iconColor,
          borderColor: btnBorder,
          onTap: () => LeadContactCoordinator.instance.startChat(
            context: context,
            isDemo: false,
            targetType: LeadTargetType.business,
            targetReference: business.slug,
            counterpartyName: business.name,
            contextLabel: business.name,
          ),
          textColor: textSecondary,
        ),
        if (business.canCall)
          _circularActionItem(
            key: const ValueKey('live-business-phone'),
            icon: FontAwesomeIcons.phone,
            label: AppStringsCatalog01.callAction.tr(context),
            bgColor: btnBg,
            iconColor: iconColor,
            borderColor: btnBorder,
            onTap: () => LeadContactCoordinator.instance.startPhoneContact(
              context: context,
              isDemo: false,
              targetType: LeadTargetType.business,
              targetReference: business.slug,
              phoneUrl: business.phoneUrl!,
              counterpartyName: business.name,
              contextLabel: business.name,
            ),
            textColor: textSecondary,
          ),
        if (business.branches.isNotEmpty || business.city?.isNotEmpty == true)
          _circularActionItem(
            key: const ValueKey('live-business-map'),
            icon: FontAwesomeIcons.locationDot,
            label: AppStringsCatalog02.viewOnMap.tr(context),
            bgColor: btnBg,
            iconColor: iconColor,
            borderColor: btnBorder,
            onTap: () => _handleLocationTap(business),
            textColor: textSecondary,
          ),
      ],
    );
  }

  Widget _circularActionItem({
    required Key key,
    required FaIconData icon,
    required String label,
    required Color bgColor,
    required Color iconColor,
    required Color borderColor,
    required VoidCallback onTap,
    required Color textColor,
  }) {
    return SizedBox(
      width: 88.w,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: key,
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: Center(
                  child: FaIcon(icon, size: 18.sp, color: iconColor),
                ),
              ),
            ),
          ),
          SizedBox(height: 6.h),
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: 38.h),
            child: Align(
              alignment: Alignment.topCenter,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMasterProfileCard({
    required BusinessDetail business,
    required bool isDark,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required Color accentColor,
    required Color accentContrast,
    required Color secondaryBtnBg,
    required Color secondaryBtnBorder,
    required Color secondaryBtnIcon,
  }) {
    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LiveBusinessProfileBanner(
            business: business,
            isDark: isDark,
            cardBackground: cardBg,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 6.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        business.name,
                        style: TextStyle(
                          fontSize: 17.5.sp,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                          height: 1.25,
                        ),
                      ),
                    ),
                    if (business.verified) ...[
                      SizedBox(width: 8.w),
                      RoadikVerifiedBadge(size: 18.r),
                    ],
                  ],
                ),
                if (business.showFollow) ...[
                  SizedBox(height: 6.h),
                  _buildFollowButton(
                    business: business,
                    isDark: isDark,
                    accentColor: accentColor,
                    accentContrast: accentContrast,
                    cardBorder: cardBorder,
                  ),
                ],
                if (business.tagline?.isNotEmpty == true ||
                    business.businessType?.isNotEmpty == true) ...[
                  SizedBox(height: 6.h),
                  Text(
                    [
                      if (business.tagline?.isNotEmpty == true)
                        business.tagline,
                      if (business.businessType?.isNotEmpty == true &&
                          business.tagline != business.businessType)
                        business.businessType,
                    ].whereType<String>().join(' · '),
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
                if (business.campaignBadge != null &&
                    business.campaignBadge!.isNotEmpty) ...[
                  SizedBox(height: 6.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: isDark ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      business.campaignBadge!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: isDark ? accentColor : AppColors.roadikRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 6.h),
                LiveBusinessProfileStatsRow(
                  business: business,
                  isDark: isDark,
                  cardBorder: cardBorder,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                Builder(
                  builder: (_) {
                    final locationText = _buildBranchesLocationText(business);
                    if (locationText.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 6.h),
                      child: InkWell(
                        onTap: () => _handleLocationTap(business),
                        borderRadius: BorderRadius.circular(6.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 3.h),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FaIcon(
                                FontAwesomeIcons.locationDot,
                                size: 13.sp,
                                color: isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                              ),
                              SizedBox(width: 6.w),
                              Flexible(
                                child: Text(
                                  locationText,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: textSecondary,
                                    decoration: TextDecoration.underline,
                                    decorationColor: textSecondary.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 6.h),
                Divider(height: 1, thickness: 0.8, color: cardBorder),
                SizedBox(height: 6.h),
                _buildActionButtons(
                  business: business,
                  isDark: isDark,
                  accentColor: accentColor,
                  accentContrast: accentContrast,
                  secondaryBtnBg: secondaryBtnBg,
                  secondaryBtnBorder: secondaryBtnBorder,
                  secondaryBtnIcon: secondaryBtnIcon,
                  textSecondary: textSecondary,
                ),
                if (business.description != null &&
                    business.description!.isNotEmpty) ...[
                  SizedBox(height: 6.h),
                  Divider(height: 1, thickness: 0.8, color: cardBorder),
                  SizedBox(height: 6.h),
                  Text(
                    business.description!,
                    maxLines: _isDescriptionExpanded ? null : 3,
                    overflow: _isDescriptionExpanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      height: 1.55,
                      color: isDark
                          ? const Color(0xFFD4D4D8)
                          : const Color(0xFF3F3F46),
                    ),
                  ),
                  if (business.description!.length > 80 ||
                      business.description!.contains('\n')) ...[
                    SizedBox(height: 6.h),
                    GestureDetector(
                      key: const ValueKey('business-bio-expand-toggle'),
                      onTap: () => _updateBusinessProfileState(
                        () => _isDescriptionExpanded = !_isDescriptionExpanded,
                      ),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _isDescriptionExpanded
                                  ? AppStringsCatalog06.showLess.tr(context)
                                  : AppStringsCatalog02.more.tr(context),
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              _isDescriptionExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 16.sp,
                              color: isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openReelsFeed(BusinessDetail business, {int initialIndex = 0}) {
    if (business.reels.isEmpty) return;
    final playerItems = business.reels.map(feedReelToPlayerItem).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TikTokStyleReelPlayer(
          reels: playerItems,
          initialIndex: initialIndex.clamp(0, playerItems.length - 1),
        ),
      ),
    );
  }

  Widget _buildReelsSection({
    required BusinessDetail business,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStringsCatalog08.reelsTitle.tr(context),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    '(${business.reels.length})',
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w600,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => _openReelsFeed(business),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  AppStringsCatalog08.openInFeed.tr(context),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          _buildReelsGrid(business, isDark),
        ],
      ),
    );
  }

  Widget _buildReelsGrid(BusinessDetail business, bool isDark) {
    final reels = business.reels;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8.w,
        mainAxisSpacing: 8.h,
        childAspectRatio: 0.70,
      ),
      itemCount: reels.length,
      itemBuilder: (context, index) {
        final reel = reels[index];
        return GestureDetector(
          onTap: () => _openReelsFeed(business, initialIndex: index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                reel.posterUrl.isNotEmpty
                    ? Image.network(
                        reel.posterUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFF1E222D),
                          child: Icon(
                            Icons.play_circle_outline_rounded,
                            color: Colors.white38,
                            size: 28.sp,
                          ),
                        ),
                      )
                    : Container(
                        color: const Color(0xFF1E222D),
                        child: Icon(
                          Icons.play_circle_outline_rounded,
                          color: Colors.white38,
                          size: 28.sp,
                        ),
                      ),
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                        stops: [0.5, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 6.h,
                  left: 6.w,
                  right: 6.w,
                  child: Row(
                    children: [
                      Icon(
                        Icons.play_circle_filled_rounded,
                        color: Colors.white,
                        size: 14.sp,
                      ),
                      SizedBox(width: 3.w),
                      Flexible(
                        child: Text(
                          reel.viewsCount > 0
                              ? _formatCount(reel.viewsCount)
                              : '',
                          style: TextStyle(
                            fontSize: 10.5.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (reel.isSold)
                  Positioned(
                    top: 6.h,
                    right: 6.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.roadikRed,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        'مُباع',
                        style: TextStyle(
                          fontSize: 9.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _writeReview(BusinessDetail business) async {
    final isDark = context.isDark;
    final sheetBg = isDark ? const Color(0xFF18181B) : Colors.white;
    final inputBg = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
    final textColor = isDark ? Colors.white : const Color(0xFF18181B);
    final hintColor = isDark ? Colors.white38 : const Color(0xFF71717A);
    final accent = isDark ? const Color(0xFFF5EE3B) : const Color(0xFFED2127);
    final accentText = isDark ? const Color(0xFF18181B) : Colors.white;

    var rating = 5;
    final comment = TextEditingController();
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (ctx, update) => Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            20.h,
            20.w,
            MediaQuery.viewInsetsOf(ctx).bottom + 24.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Text(
                AppStringsCatalog02.writeReview.tr(ctx),
                style: TextStyle(
                  color: textColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  for (var v = 1; v <= 5; v++)
                    GestureDetector(
                      onTap: () => update(() => rating = v),
                      child: Padding(
                        padding: EdgeInsets.only(left: 4.w),
                        child: Icon(
                          v <= rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: const Color(0xFFF59E0B),
                          size: 32.sp,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 14.h),
              TextField(
                controller: comment,
                maxLength: 2000,
                maxLines: 4,
                style: TextStyle(color: textColor, fontSize: 13.sp),
                decoration: InputDecoration(
                  hintText: AppStringsCatalog02.description.tr(ctx),
                  hintStyle: TextStyle(color: hintColor, fontSize: 13.sp),
                  filled: true,
                  fillColor: inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  counterStyle: TextStyle(color: hintColor),
                ),
              ),
              SizedBox(height: 12.h),
              SizedBox(
                height: 48.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: accentText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    try {
                      await _api.submitReview(
                        business.slug,
                        rating: rating,
                        comment: comment.text,
                      );
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext, true);
                      }
                    } catch (error) {
                      if (sheetContext.mounted) _notice(error);
                    }
                  },
                  child: Text(
                    AppStringsCatalog06.submitReviewBtnLabel.tr(ctx),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    comment.dispose();
    if (submitted == true && mounted) await _load();
  }

  Future<void> _showReportSheet(BusinessDetail business) async {
    if (!AppPreferences().isLoggedIn) {
      Navigator.pushNamed(context, AppRoutes.login);
      return;
    }

    final draft = await showModalBottomSheet<ContentReportDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReelReportSheet(
        target: ContentReportTarget.business,
        targetTitle: AppStringsCatalog06.reportBusiness,
        targetDescription: AppStringsCatalog06.reportBusinessDescription,
        feedApi: _feedApi,
      ),
    );

    if (draft == null || !mounted) return;

    try {
      final result = await _feedApi.submitReport(
        target: ContentReportTarget.business,
        targetSlugOrId: business.slug,
        reason: draft.effectiveReason,
        note: draft.details,
      );
      if (!mounted) return;
      if (result.success) {
        AppToast.showSuccess(
          context,
          result.message ?? AppStringsCatalog10.reportSubmitted.tr(context),
        );
      } else {
        AppToast.showError(
          context,
          result.message ?? AppStringsCatalog04.error.tr(context),
        );
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, e.toString());
      }
    }
  }

  Widget _buildStarRow(int filled) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < filled ? Icons.star_rounded : Icons.star_outline_rounded,
          color: const Color(0xFFF59E0B),
          size: 14.sp,
        );
      }),
    );
  }

  Widget _buildReviewItemShimmer(bool isDark, Color cardBg, Color cardBorder) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomShimmer.circular(radius: 17.r),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomShimmer.rectangular(
                      height: 12.h,
                      width: 110.w,
                      shapeBorder: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    CustomShimmer.rectangular(
                      height: 9.h,
                      width: 60.w,
                      shapeBorder: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ],
                ),
              ),
              CustomShimmer.rectangular(
                height: 12.h,
                width: 70.w,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          CustomShimmer.rectangular(
            height: 12.h,
            width: double.infinity,
            shapeBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(height: 6.h),
          CustomShimmer.rectangular(
            height: 12.h,
            width: 180.w,
            shapeBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(
    BusinessReview review,
    bool isDark,
    Color cardBg,
    Color cardBorder,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: isDark
                    ? const Color(0xFF27272A)
                    : const Color(0xFFF4F4F5),
                child: Text(
                  review.authorName.isNotEmpty
                      ? review.authorName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.authorName,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                    if (review.createdAt != null)
                      Text(
                        _formatDate(review.createdAt!),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              _buildStarRow(review.rating),
            ],
          ),
          if (review.comment?.isNotEmpty == true) ...[
            SizedBox(height: 10.h),
            Text(
              review.comment!,
              style: TextStyle(
                fontSize: 12.5.sp,
                color: isDark
                    ? const Color(0xFFD4D4D8)
                    : const Color(0xFF3F3F46),
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewsSection({
    required BusinessDetail business,
    required bool isDark,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final avgRating =
        business.reviewsAverage ??
        (_reviews.isEmpty
            ? 5.0
            : _reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                  _reviews.length);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        AppStringsCatalog08.ratingsTitle.tr(context),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.star_rounded,
                      color: const Color(0xFFF59E0B),
                      size: 16.sp,
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      '${avgRating.toStringAsFixed(1)} (${business.reviewsCount})',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (business.canReview && !business.hasReview)
                TextButton.icon(
                  onPressed: () => _writeReview(business),
                  style: TextButton.styleFrom(
                    foregroundColor: isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                  ),
                  icon: Icon(Icons.rate_review_outlined, size: 16.sp),
                  label: Text(
                    AppStringsCatalog02.writeReview.tr(context),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          if (_reviews.isNotEmpty)
            Container(
              padding: EdgeInsets.all(16.r),
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: cardBorder),
              ),
              child: Row(
                children: [
                  Column(
                    children: [
                      Text(
                        avgRating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 36.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFF59E0B),
                        ),
                      ),
                      _buildStarRow(avgRating.round()),
                      SizedBox(height: 4.h),
                      Text(
                        '${business.reviewsCount} تقييم',
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 20.w),
                  Expanded(
                    child: Column(
                      children: [5, 4, 3, 2, 1].map((star) {
                        final count = _reviews
                            .where((r) => r.rating == star)
                            .length;
                        final pct = _reviews.isEmpty
                            ? 0.0
                            : count / _reviews.length;
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          child: Row(
                            children: [
                              Text(
                                '$star',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: textSecondary,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Icon(
                                Icons.star_rounded,
                                size: 11.sp,
                                color: const Color(0xFFF59E0B),
                              ),
                              SizedBox(width: 6.w),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4.r),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 6.h,
                                    backgroundColor: isDark
                                        ? Colors.white12
                                        : Colors.black12,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Color(0xFFF59E0B),
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          if (_reviews.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Center(
                child: Text(
                  AppStringsCatalog10.noReviewsYet.tr(context),
                  style: TextStyle(fontSize: 13.sp, color: textSecondary),
                ),
              ),
            )
          else
            ...(_reviews.map(
              (review) => _buildReviewCard(
                review,
                isDark,
                cardBg,
                cardBorder,
                textPrimary,
                textSecondary,
              ),
            )),
          if (_reviewsHasMore) ...[
            SizedBox(height: 8.h),
            Center(
              child: TextButton(
                onPressed: _reviewsLoading ? null : _loadMoreReviews,
                child: Text(
                  AppStringsCatalog02.more.tr(context),
                  style: TextStyle(
                    color: isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          if (_reviewsLoading)
            _buildReviewItemShimmer(isDark, cardBg, cardBorder),
        ],
      ),
    );
  }

  Widget _buildProfileShimmer(bool isDark, Color cardBg, Color cardBorder) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: cardBorder, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 224.h,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomShimmer.rectangular(
                      height: 176.h,
                      shapeBorder: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16.r),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 20.w,
                      top: 130.h,
                      child: Container(
                        width: 92.r,
                        height: 92.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cardBg,
                          border: Border.all(color: cardBg, width: 4.r),
                        ),
                        child: CustomShimmer.circular(radius: 46.r),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomShimmer.rectangular(height: 22.h, width: 180.w),
                    SizedBox(height: 10.h),
                    CustomShimmer.rectangular(height: 34.h, width: 110.w),
                    SizedBox(height: 10.h),
                    CustomShimmer.rectangular(height: 14.h, width: 220.w),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        CustomShimmer.rectangular(height: 28.h, width: 90.w),
                        SizedBox(width: 8.w),
                        CustomShimmer.rectangular(height: 28.h, width: 90.w),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Divider(height: 1, thickness: 1, color: cardBorder),
                    SizedBox(height: 14.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(
                        3,
                        (_) => Column(
                          children: [
                            CustomShimmer.circular(radius: 24.r),
                            SizedBox(height: 6.h),
                            CustomShimmer.rectangular(
                              height: 12.h,
                              width: 48.w,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomShimmer.rectangular(height: 18.h, width: 100.w),
            CustomShimmer.rectangular(height: 14.h, width: 60.w),
          ],
        ),
        SizedBox(height: 12.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8.w,
            mainAxisSpacing: 8.h,
            childAspectRatio: 0.70,
          ),
          itemCount: 6,
          itemBuilder: (_, __) => ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: const CustomShimmer.rectangular(height: double.infinity),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final business = _business;
    final isDark = context.isDark;

    final bg = isDark ? const Color(0xFF09090B) : const Color(0xFFF8F8F5);
    final cardBg = isDark ? const Color(0xFF18181B) : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF27272A)
        : const Color(0xFFE4E4E7);
    final textPrimary = isDark
        ? const Color(0xFFFAFAFA)
        : const Color(0xFF18181B);
    final textSecondary = isDark
        ? const Color(0xFFA1A1AA)
        : const Color(0xFF71717A);
    final accentColor = isDark
        ? const Color(0xFFF5EE3B)
        : const Color(0xFFED2127);
    final accentContrast = isDark ? const Color(0xFF18181B) : Colors.white;
    final secondaryBtnBg = isDark
        ? const Color(0xFF18181B)
        : const Color(0xFFFAFAFA);
    final secondaryBtnBorder = isDark
        ? const Color(0xFF3F3F46)
        : const Color(0xFFE4E4E7);
    final secondaryBtnIcon = isDark
        ? const Color(0xFFE4E4E7)
        : const Color(0xFF3F3F46);

    return Scaffold(
      backgroundColor: bg,
      appBar: MainAppbar(
        title: business?.name ??
            AppStringsCatalog08.businessProfileTitle.tr(context),
        showBottomBorder: true,
        actions: [
          if (business != null)
            PopupMenuButton<String>(
              key: const ValueKey('business-more-actions'),
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                if (value == 'report') {
                  _showReportSheet(business);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  key: const ValueKey('business-action-report'),
                  value: 'report',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.flag_outlined,
                        size: 20,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(width: 8),
                      Text(AppStringsCatalog06.reportBusiness.tr(context)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _loading && business == null
          ? _buildProfileShimmer(isDark, cardBg, cardBorder)
          : business == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.business_center_outlined,
                        size: 48.sp,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        _error ?? AppStringsCatalog04.error.tr(context),
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      TextButton(
                        onPressed: _load,
                        child: Text(AppStringsCatalog04.retry.tr(context)),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: EdgeInsets.only(bottom: 32.h),
                    children: [
                      _buildMasterProfileCard(
                        business: business,
                        isDark: isDark,
                        cardBg: cardBg,
                        cardBorder: cardBorder,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        accentColor: accentColor,
                        accentContrast: accentContrast,
                        secondaryBtnBg: secondaryBtnBg,
                        secondaryBtnBorder: secondaryBtnBorder,
                        secondaryBtnIcon: secondaryBtnIcon,
                      ),
                      if (business.reels.isNotEmpty)
                        _buildReelsSection(
                          business: business,
                          isDark: isDark,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      _buildReviewsSection(
                        business: business,
                        isDark: isDark,
                        cardBg: cardBg,
                        cardBorder: cardBorder,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                    ],
                  ),
                ),
    );
  }
}
