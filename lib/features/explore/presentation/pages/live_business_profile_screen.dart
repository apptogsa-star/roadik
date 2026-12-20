import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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
import 'package:roadik/features/chat/presentation/pages/live_seller_profile_screen.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';
import 'package:roadik/features/explore/presentation/business_follow_coordinator.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_api.dart'
    hide BusinessBranch;
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_grid_card_components.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_report_sheet.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';
import 'package:roadik/features/reels/services/reel_thumbnail_service.dart';
import 'package:roadik/injection_container.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/live_business_profile_card_widgets.dart';

class LiveBusinessProfileScreen extends StatefulWidget {
  const LiveBusinessProfileScreen({
    super.key,
    this.slug,
    this.isOwnBusiness = false,
    this.previewIfUnpublished = false,
    this.ownPublicId,
    this.ownDisplayName,
    this.businessApi,
    this.feedApi,
    this.writeApi,
  });

  final String? slug;
  final bool isOwnBusiness;
  final bool previewIfUnpublished;
  final String? ownPublicId;
  final String? ownDisplayName;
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
  late final BusinessWriteApi? _optionalWriteApi =
      widget.writeApi ??
      (sl.isRegistered<BusinessWriteApi>() ? sl<BusinessWriteApi>() : null);
  BusinessWriteApi get _writeApi => _optionalWriteApi ?? sl<BusinessWriteApi>();
  String? _resolvedSlug;
  BusinessDetail? _business;
  List<BusinessReview> _reviews = const [];
  int _reviewsPage = 0;
  bool _reviewsHasMore = false;
  bool _reviewsLoading = false;
  bool _loading = true;
  bool _working = false;
  bool _isDescriptionExpanded = false;
  bool _ownUnpublished = false;
  bool _isOwnSlugMatch = false;
  BusinessProfile? _ownProfile;
  String? _error;

  bool _canReport(BusinessDetail business) =>
      !widget.isOwnBusiness &&
      _ownProfile == null &&
      !_isOwnSlugMatch &&
      !business.isOwner &&
      business.canReport &&
      !business.reels.any((reel) => reel.isOwnReel);

  bool get _ownNeedsVerification {
    final own = _ownProfile;
    if (own == null || own.status == 'published') return false;
    if (own.fields['can_publish_profile'] == true ||
        own.actions['can_publish'] == true) {
      return false;
    }
    final verif = own.fields['verification'];
    final verifStatus = verif is Map ? verif['status']?.toString() : null;
    if (verifStatus == 'pending' || verifStatus == 'under_review') {
      return false;
    }
    final progress = verif is Map && verif['progress'] is Map
        ? verif['progress'] as Map
        : null;
    return own.fields['can_upload_verification_documents'] == true ||
        (progress != null && progress['complete'] != true);
  }

  bool get _ownVerificationPending {
    final verif = _ownProfile?.fields['verification'];
    final status = verif is Map ? verif['status']?.toString() : null;
    return status == 'pending' || status == 'under_review';
  }

  String _ownUnpublishedMessage({required bool isAr}) {
    if (_ownVerificationPending) {
      return isAr
          ? 'ملف النشاط التجاري غير منشور للعامة بعد. مستندات التوثيق قيد المراجعة حاليًا.'
          : 'Your business profile is not published yet. Verification documents are under review.';
    }
    if (_ownNeedsVerification) {
      return isAr
          ? 'ملف النشاط التجاري غير منشور للعامة بعد. ارفع مستندات التوثيق المطلوبة أولًا لتتمكن من النشر.'
          : 'Your business profile is not published yet. Upload the required verification documents first to unlock publishing.';
    }
    return isAr
        ? 'ملف النشاط التجاري غير منشور للعامة بعد. افتح «إدارة النشاط التجاري» ثم اضغط «نشر» ليظهر للجميع.'
        : 'Your business profile is not published yet. Open Business Management and publish it so everyone can view it.';
  }

  @override
  void initState() {
    super.initState();
    _resolvedSlug = widget.slug;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _updateBusinessProfileState(VoidCallback action) => setState(action);

  String _message(Object error) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (error is DioException) {
      if (kDebugMode) {
        debugPrint(
          '[BUSINESS PROFILE ERROR] status=${error.response?.statusCode} '
          'url=${error.requestOptions.uri} response=${error.response?.data}',
        );
      }
      final code = error.response?.statusCode;
      final parsed = ApiResponseParser.exceptionFromDio(error).message;
      final lower = parsed.trim().toLowerCase();
      if (code == 404 || lower == 'route not found' || lower == 'not found') {
        if (_ownUnpublished) {
          return _ownUnpublishedMessage(isAr: isAr);
        }
        return isAr
            ? 'هذا الملف التجاري غير متاح أو غير منشور حالياً.'
            : 'This business profile is currently unavailable or not published.';
      }
      if ((code != null && code >= 500) || lower == 'server error') {
        return isAr
            ? 'حدث خطأ مؤقت في الخادم أثناء تحميل الملف. حاول مرة أخرى.'
            : 'Temporary server error while loading the profile. Please try again.';
      }
      return parsed;
    }
    return error.toString().replaceFirst('FormatException: ', '');
  }

  void _notice(Object error) => AppToast.showInfo(context, _message(error));

  String _branchDisplayLabel(
    BusinessBranch branch,
    Map<String, int> cityCounts,
  ) {
    final city = branch.city.trim();
    final name = branch.name.trim();
    if (city.isNotEmpty) {
      if ((cityCounts[city] ?? 0) > 1 && name.isNotEmpty) {
        return '$city · $name';
      }
      return city;
    }
    return name;
  }

  String _branchSubtitle(BusinessBranch branch) => [
    branch.city,
    branch.address,
  ].where((s) => s != null && s.trim().isNotEmpty).map((s) => s!.trim()).join(' · ');

  String _formatTelUrl(String phone) {
    final trimmed = phone.trim();
    return trimmed.startsWith('tel:') ? trimmed : 'tel:$trimmed';
  }

  void _callBranch(BusinessDetail business, BusinessBranch branch) {
    final rawPhone = branch.phone?.trim();
    if (rawPhone == null || rawPhone.isEmpty) return;
    final branchTitle = branch.name.trim().isNotEmpty
        ? '${business.name} · ${branch.name.trim()}'
        : business.name;
    LeadContactCoordinator.instance.startPhoneContact(
      context: context,
      isDemo: false,
      targetType: LeadTargetType.business,
      targetReference: business.slug,
      phoneUrl: _formatTelUrl(rawPhone),
      counterpartyName: business.name,
      contextLabel: branchTitle,
    );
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
    final isAr = locale == 'ar';
    if (kDebugMode) {
      debugPrint(
        '[PUBLIC PROFILE LOAD] widgetSlug=${widget.slug} resolvedSlug=$_resolvedSlug '
        'prefsHasBusiness=${AppPreferences().hasBusinessProfile}',
      );
    }
    _updateBusinessProfileState(() {
      _loading = true;
      _error = null;
      _ownUnpublished = false;
      _isOwnSlugMatch = false;
      _ownProfile = null;
    });
    try {
      var targetSlug = _resolvedSlug?.trim();
      if (targetSlug == null || targetSlug.isEmpty) {
        final profileState = await _writeApi.getProfile();
        final ownProfile = profileState.profile;
        if (kDebugMode) {
          debugPrint(
            '[PUBLIC PROFILE OWN STATE] profileId=${ownProfile?.id} '
            'status=${ownProfile?.status} slug=${ownProfile?.fields['slug']} '
            'userHasBusiness=${profileState.userHasBusinessProfile} '
            'canCreate=${profileState.canCreate}',
          );
        }
        if (ownProfile == null) {
          throw FormatException(
            isAr
                ? 'لم يتم العثور على ملف تجاري مسجل.'
                : 'No registered business profile found.',
          );
        }
        _ownProfile = ownProfile;
        _ownUnpublished = ownProfile.status != 'published';
        targetSlug =
            ownProfile.fields['slug']?.toString().trim().isNotEmpty == true
            ? ownProfile.fields['slug']!.toString().trim()
            : ownProfile.fields['username']?.toString().trim() ?? '';
        if (_ownUnpublished) {
          final fallbackPublicId = widget.ownPublicId?.trim() ?? '';
          if (!widget.previewIfUnpublished && fallbackPublicId.isNotEmpty) {
            final fallbackName =
                widget.ownDisplayName?.trim().isNotEmpty == true
                ? widget.ownDisplayName!.trim()
                : (AppPreferences().name ?? '');
            if (!mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => LiveSellerProfileScreen(
                  publicId: fallbackPublicId,
                  name: fallbackName,
                  isOwnProfile: true,
                  unpublishedBusinessNotice: _ownUnpublishedMessage(isAr: isAr),
                ),
              ),
            );
            return;
          }
          final preview = _buildPreviewFromOwnProfile(ownProfile);
          if (!mounted) return;
          _updateBusinessProfileState(() {
            _resolvedSlug = targetSlug;
            _business = preview;
            _reviews = const [];
            _reviewsPage = 0;
            _reviewsHasMore = false;
            _loading = false;
          });
          return;
        }
        if (targetSlug.isEmpty) {
          throw FormatException(
            _ownUnpublished
                ? _ownUnpublishedMessage(isAr: isAr)
                : (isAr
                      ? 'لم يتم العثور على رابط النشاط التجاري.'
                      : 'Business profile slug is unavailable.'),
          );
        }
        _resolvedSlug = targetSlug;
      } else if (AppPreferences().isLoggedIn &&
          AppPreferences().hasBusinessProfile &&
          _optionalWriteApi != null) {
        try {
          final ownState = await _optionalWriteApi.getProfile();
          final ownProfile = ownState.profile;
          final ownSlug = ownProfile?.fields['slug']?.toString().trim();
          final matchesOwn =
              widget.isOwnBusiness ||
              (ownSlug != null &&
                  ownSlug.isNotEmpty &&
                  ownSlug.toLowerCase() == targetSlug.toLowerCase());
          if (matchesOwn && ownProfile != null) {
            _isOwnSlugMatch = true;
            _ownProfile = ownProfile;
            _ownUnpublished = ownProfile.status != 'published';
            if (_ownUnpublished) {
              final preview = _buildPreviewFromOwnProfile(ownProfile);
              if (!mounted) return;
              _updateBusinessProfileState(() {
                _resolvedSlug = ownSlug?.isNotEmpty == true
                    ? ownSlug
                    : targetSlug;
                _business = preview;
                _reviews = const [];
                _reviewsPage = 0;
                _reviewsHasMore = false;
                _loading = false;
              });
              return;
            }
          }
        } catch (_) {
          // Best-effort ownership check; never block public profile load.
        }
      }
      if (AppPreferences().isLoggedIn) {
        await BusinessFollowCoordinator.instance.resume(targetSlug, _feedApi);
      }
      final detail = await _api.getBusiness(targetSlug, locale: locale);
      if (!mounted) return;
      if (detail.reels.isNotEmpty) {
        unawaited(
          ReelThumbnailService.instance.prewarmReels(
            detail.reels,
            maxCount: 9,
          ),
        );
      }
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

  BusinessDetail _buildPreviewFromOwnProfile(BusinessProfile own) {
    final fields = Map<String, dynamic>.from(own.fields);
    final rawBranches = fields['branches'];
    String? primaryCity = fields['city']?.toString().trim();
    String? primaryPhone;
    bool hasWhatsapp = false;
    if (rawBranches is List) {
      Map<dynamic, dynamic>? primary;
      for (final item in rawBranches) {
        if (item is Map) {
          primary ??= item;
          if (item['is_primary'] == true) {
            primary = item;
            break;
          }
        }
      }
      if (primary != null) {
        if (primaryCity == null || primaryCity.isEmpty) {
          primaryCity = primary['city']?.toString().trim();
        }
        primaryPhone = primary['phone']?.toString().trim();
        hasWhatsapp = primary['whatsapp']?.toString().trim().isNotEmpty == true;
      }
    }
    fields['is_owner'] = true;
    fields['can_report'] = false;
    if (primaryCity != null && primaryCity.isNotEmpty) {
      fields['city'] = primaryCity;
    }
    if (fields['contact'] is! Map &&
        ((primaryPhone?.isNotEmpty ?? false) || hasWhatsapp)) {
      fields['contact'] = {
        'has_phone': primaryPhone?.isNotEmpty ?? false,
        if (primaryPhone?.isNotEmpty ?? false) 'phone_url': 'tel:$primaryPhone',
        'has_whatsapp': hasWhatsapp,
      };
    }
    return BusinessDetail.fromJson(fields);
  }

  Widget _buildOwnUnpublishedBanner({
    required bool isDark,
    required Color accentColor,
    required Color accentContrast,
  }) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final title = _ownNeedsVerification
        ? (isAr
              ? 'التوثيق يحتاج إلى تحديثات لنشر نشاطك'
              : 'Verification needs updates to publish')
        : _ownVerificationPending
        ? (isAr
              ? 'طلب التوثيق قيد المراجعة حاليًا'
              : 'Verification is currently under review')
        : (isAr
              ? 'ملف نشاطك التجاري غير منشور بعد'
              : 'Business profile not published yet');
    final actionLabel = _ownNeedsVerification
        ? (isAr ? 'التوثيق' : 'Verify')
        : (isAr ? 'إدارة النشاط' : 'Manage');
    return Container(
      key: const ValueKey('business-profile-unpublished-banner'),
      margin: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 6.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF2B2008).withValues(alpha: 0.72)
            : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.45 : 0.5),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _ownNeedsVerification
                ? Icons.verified_user_outlined
                : Icons.storefront_rounded,
            color: const Color(0xFFF59E0B),
            size: 16.sp,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF78350F),
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          InkWell(
            key: const ValueKey('business-profile-banner-manage'),
            borderRadius: BorderRadius.circular(7.r),
            onTap: () async {
              await Navigator.pushNamed(
                context,
                AppRoutes.businessManagement,
                arguments: {'tab': _ownNeedsVerification ? 2 : 0},
              );
              if (mounted) _load();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(7.r),
              ),
              child: Text(
                actionLabel,
                style: TextStyle(
                  color: accentContrast,
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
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

  void _showBranchActionsSheet(BusinessDetail business, BusinessBranch branch) {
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
    final accentColor = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final accentContrast = isDark ? Colors.black : Colors.white;

    final titleText = branch.name.trim().isNotEmpty
        ? branch.name.trim()
        : branch.city.trim();
    final subtitleText = _branchSubtitle(branch);
    final branchPhone = branch.phone?.trim();
    final hasBranchPhone = branchPhone != null && branchPhone.isNotEmpty;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: FaIcon(
                      FontAwesomeIcons.locationDot,
                      size: 16.sp,
                      color: accentColor,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titleText,
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),
                        if (subtitleText.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            subtitleText,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                        if (hasBranchPhone) ...[
                          SizedBox(height: 6.h),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.phone_outlined,
                                size: 13.sp,
                                color: accentColor,
                              ),
                              SizedBox(width: 5.w),
                              Flexible(
                                child: Text(
                                  branchPhone,
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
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
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: OutlinedButton.icon(
                        key: const ValueKey('branch-sheet-directions'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: accentColor,
                          side: BorderSide(color: accentColor, width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openBranchOnMap(branch);
                        },
                        icon: Icon(Icons.directions_outlined, size: 18.sp),
                        label: Text(
                          AppStringsCatalog09.getDirections.tr(ctx),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (hasBranchPhone) ...[
                    SizedBox(width: 10.w),
                    Expanded(
                      child: SizedBox(
                        height: 44.h,
                        child: ElevatedButton.icon(
                          key: const ValueKey('branch-sheet-call'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: accentContrast,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _callBranch(business, branch);
                          },
                          icon: Icon(Icons.phone_outlined, size: 18.sp),
                          label: Text(
                            AppStringsCatalog01.callAction.tr(ctx),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 2.h),
              Divider(height: 1, color: cardBorder.withValues(alpha: 0)),
            ],
          ),
        ),
      ),
    );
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
    final accentColor = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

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
                    AppStringsCatalog11.businessBranchesSheetTitle.tr(ctx),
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
                    final subtitle = _branchSubtitle(b);
                    final hasPhone = b.phone?.trim().isNotEmpty == true;
                    return ListTile(
                      key: ValueKey('branches-sheet-item-$i'),
                      contentPadding: EdgeInsets.symmetric(vertical: 4.h),
                      leading: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: FaIcon(
                          FontAwesomeIcons.locationDot,
                          size: 14.sp,
                          color: accentColor,
                        ),
                      ),
                      title: Text(
                        b.name.trim().isNotEmpty ? b.name.trim() : b.city.trim(),
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      subtitle: subtitle.isNotEmpty || hasPhone
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (subtitle.isNotEmpty)
                                  Text(
                                    subtitle,
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: textSecondary,
                                    ),
                                  ),
                                if (hasPhone)
                                  Text(
                                    b.phone!.trim(),
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: accentColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            )
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasPhone)
                            IconButton(
                              key: ValueKey('branches-sheet-call-$i'),
                              tooltip: AppStringsCatalog01.callAction.tr(ctx),
                              icon: Icon(
                                Icons.phone_outlined,
                                color: accentColor,
                                size: 19.sp,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: BoxConstraints.tightFor(
                                width: 34.r,
                                height: 34.r,
                              ),
                              onPressed: () {
                                Navigator.pop(ctx);
                                _callBranch(business, b);
                              },
                            ),
                          IconButton(
                            key: ValueKey('branches-sheet-directions-$i'),
                            tooltip: AppStringsCatalog09.getDirections.tr(ctx),
                            icon: Icon(
                              Icons.directions_outlined,
                              color: accentColor,
                              size: 20.sp,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints.tightFor(
                              width: 34.r,
                              height: 34.r,
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              _openBranchOnMap(b);
                            },
                          ),
                        ],
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _showBranchActionsSheet(business, b);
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
          height: 26.h,
          padding: EdgeInsets.symmetric(horizontal: 9.w),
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
                size: 12.5.sp,
                color: fg,
              ),
              SizedBox(width: 3.w),
              Text(
                (following
                        ? AppStringsCatalog07.followingStatus
                        : AppStringsCatalog07.followAction)
                    .tr(context)
                    .replaceFirst(RegExp(r'^[+✓]\s*'), ''),
                style: TextStyle(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w700,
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

    return Wrap(
      spacing: 14.w,
      runSpacing: 8.h,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        _circularActionItem(
          key: const ValueKey('live-business-chat'),
          icon: FontAwesomeIcons.commentDots,
          label: AppStringsCatalog08.askAboutThis.tr(context),
          bgColor: accentColor,
          iconColor: accentContrast,
          borderColor: accentColor,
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
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: 58.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: key,
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: Center(
                  child: FaIcon(icon, size: 15.sp, color: iconColor),
                ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9.5.sp,
              fontWeight: FontWeight.w500,
              color: textColor,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchesLocationChips({
    required BusinessDetail business,
    required bool isDark,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final pinColor = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    if (business.branches.isNotEmpty) {
      final cityCounts = <String, int>{};
      for (final b in business.branches) {
        final city = b.city.trim();
        if (city.isNotEmpty) {
          cityCounts[city] = (cityCounts[city] ?? 0) + 1;
        }
      }

      final visibleBranches = <({int index, BusinessBranch branch, String label})>[];
      for (var i = 0; i < business.branches.length; i++) {
        final b = business.branches[i];
        final label = _branchDisplayLabel(b, cityCounts);
        if (label.isNotEmpty) {
          visibleBranches.add((index: i, branch: b, label: label));
        }
      }

      if (visibleBranches.isNotEmpty) {
        return Padding(
          padding: EdgeInsets.only(top: 6.h),
          child: Wrap(
            spacing: 12.w,
            runSpacing: 4.h,
            children: [
              for (final item in visibleBranches)
                Tooltip(
                  message: item.branch.name.trim().isNotEmpty
                      ? item.branch.name.trim()
                      : item.label,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: ValueKey('business-branch-chip-${item.index}'),
                      onTap: () =>
                          _showBranchActionsSheet(business, item.branch),
                      borderRadius: BorderRadius.circular(6.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.w,
                          vertical: 2.h,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FaIcon(
                              FontAwesomeIcons.locationDot,
                              size: 11.sp,
                              color: pinColor,
                            ),
                            SizedBox(width: 4.w),
                            Flexible(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w500,
                                  color: textSecondary,
                                  decoration: TextDecoration.underline,
                                  decorationColor: textSecondary.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }
    }

    final fallbackCity = business.city?.trim() ?? '';
    if (fallbackCity.isEmpty) return const SizedBox.shrink();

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
                color: pinColor,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  fallbackCity,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: textSecondary,
                    decoration: TextDecoration.underline,
                    decorationColor: textSecondary.withValues(alpha: 0.35),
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
      margin: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 8.h),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 8,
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
            padding: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8.w,
                  runSpacing: 6.h,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            business.name,
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                              height: 1.25,
                            ),
                          ),
                        ),
                        if (business.verified) ...[
                          SizedBox(width: 5.w),
                          RoadikVerifiedBadge(size: 16.r),
                        ],
                      ],
                    ),
                    if (business.showFollow)
                      _buildFollowButton(
                        business: business,
                        isDark: isDark,
                        accentColor: accentColor,
                        accentContrast: accentContrast,
                        cardBorder: cardBorder,
                      ),
                  ],
                ),
                if (business.tagline?.isNotEmpty == true ||
                    business.businessType?.isNotEmpty == true) ...[
                  SizedBox(height: 4.h),
                  Text(
                    [
                      if (business.tagline?.isNotEmpty == true)
                        business.tagline,
                      if (business.businessType?.isNotEmpty == true &&
                          business.tagline != business.businessType)
                        business.businessType,
                    ].whereType<String>().join(' · '),
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: textSecondary,
                      height: 1.3,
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
                _buildBranchesLocationChips(
                  business: business,
                  isDark: isDark,
                  cardBorder: cardBorder,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                SizedBox(height: 8.h),
                Divider(height: 1, thickness: 0.8, color: cardBorder),
                SizedBox(height: 10.h),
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
    final reel =
        business.reels[initialIndex.clamp(0, business.reels.length - 1)];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReelsScreen(
          initialReelSlug: reel.slug,
          initialFilters: FeedQuery(business: business.slug),
          scopeTitle: business.name,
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
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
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
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    '(${business.reels.length})',
                    style: TextStyle(
                      fontSize: 11.5.sp,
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
        crossAxisSpacing: 6.w,
        mainAxisSpacing: 6.h,
        childAspectRatio: 0.65,
      ),
      itemCount: reels.length,
      itemBuilder: (context, index) {
        final reel = reels[index];
        final title = (reel.vehicleHeadline?.trim().isNotEmpty ?? false)
            ? reel.vehicleHeadline!.trim()
            : reel.caption;
        return ExploreStyleReelGridCard(
          key: ValueKey('biz-reel-${reel.slug.isNotEmpty ? reel.slug : index}'),
          posterUrl: reel.posterUrl,
          slug: reel.slug,
          videoUrl: reel.videoUrl,
          businessLogoUrl: business.logoUrl ?? reel.sellerAvatarUrl,
          title: title,
          metricIcon: Icons.favorite,
          metricLabel:
              reel.likesCount > 0 ? _formatCount(reel.likesCount) : '',
          intent: reel.intent,
          categoryText: reel.categoryName,
          isSold: reel.isSold,
          onTap: () => _openReelsFeed(business, initialIndex: index),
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
    if (!_canReport(business)) return;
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
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15.r,
                backgroundColor: isDark
                    ? const Color(0xFF27272A)
                    : const Color(0xFFF4F4F5),
                child: Text(
                  review.authorName.isNotEmpty
                      ? review.authorName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.authorName,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                    if (review.createdAt != null)
                      Text(
                        _formatDate(review.createdAt!),
                        style: TextStyle(
                          fontSize: 10.sp,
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
            SizedBox(height: 6.h),
            Text(
              review.comment!,
              style: TextStyle(
                fontSize: 11.5.sp,
                color: isDark
                    ? const Color(0xFFD4D4D8)
                    : const Color(0xFF3F3F46),
                height: 1.45,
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
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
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
                          fontSize: 14.5.sp,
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
        ? AppColors.secondary
        : AppColors.primary;
    final accentContrast = isDark ? Colors.black : Colors.white;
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
          if (business != null && _canReport(business))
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
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _ownUnpublished
                              ? (_ownNeedsVerification
                                    ? Icons.verified_user_outlined
                                    : (_ownVerificationPending
                                          ? Icons.hourglass_top_rounded
                                          : Icons.storefront_outlined))
                              : Icons.business_center_outlined,
                          size: 48.sp,
                          color: _ownUnpublished
                              ? (_ownNeedsVerification || _ownVerificationPending
                                    ? const Color(0xFFF59E0B)
                                    : accentColor)
                              : Colors.grey,
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          _error ?? AppStringsCatalog04.error.tr(context),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black54,
                            height: 1.45,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        if (_ownUnpublished)
                          ElevatedButton.icon(
                            key: const ValueKey(
                              'business-profile-open-management',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: accentContrast,
                              padding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 11.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () => Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.businessManagement,
                              arguments: {
                                'tab': _ownNeedsVerification ? 2 : 0,
                              },
                            ),
                            icon: Icon(
                              _ownNeedsVerification
                                  ? Icons.upload_file_rounded
                                  : Icons.storefront_rounded,
                              size: 18.sp,
                            ),
                            label: Text(
                              _ownNeedsVerification
                                  ? (Localizations.localeOf(
                                              context,
                                            ).languageCode ==
                                            'ar'
                                        ? 'الانتقال إلى التوثيق'
                                        : 'Go to Verification')
                                  : AppStringsCatalog08.businessManagement.tr(
                                      context,
                                    ),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        else
                          TextButton(
                            onPressed: _load,
                            child: Text(AppStringsCatalog04.retry.tr(context)),
                          ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: EdgeInsets.only(bottom: 32.h),
                    children: [
                      if (_ownUnpublished)
                        _buildOwnUnpublishedBanner(
                          isDark: isDark,
                          accentColor: accentColor,
                          accentContrast: accentContrast,
                        ),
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
