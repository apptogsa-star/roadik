import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';
import 'package:roadik/features/merchant_flow/domain/entities/public_business_demo.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'package:roadik/features/reels/data/reel_demo_media.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import '../../../map/presentation/pages/roadik_map_screen.dart';

class SellerProfileScreen extends StatefulWidget {
  const SellerProfileScreen({
    super.key,
    required this.publicId,
    this.sellerName,
    this.category,
    this.categoryId,
    this.city,
    this.rating,
    this.reviews,
    this.isVerified = false,
    this.phoneUrl,
    this.isDemo = false,
  });

  final String publicId;
  final String? sellerName;
  final String? category;
  final String? categoryId;
  final String? city;
  final String? rating;
  final String? reviews;
  final bool isVerified;
  final String? phoneUrl;
  final bool isDemo;

  @override
  State<SellerProfileScreen> createState() => _SellerProfileScreenState();
}

class _SellerProfileScreenState extends State<SellerProfileScreen> {
  bool _isFollowing = false;

  String _getCoverAsset(String? categoryId, String? category) {
    final cat = (category ?? categoryId ?? '').toLowerCase();
    if (cat.contains('صيانة') || cat.contains('maintenance')) {
      return 'assets/images/categories/cat_maintenance.webp';
    } else if (cat.contains('طريق') ||
        cat.contains('roadside') ||
        cat.contains('ونش')) {
      return 'assets/images/categories/cat_roadside.webp';
    } else if (cat.contains('بطار') ||
        cat.contains('إطار') ||
        cat.contains('tires')) {
      return 'assets/images/categories/cat_tires_batteries.webp';
    } else if (cat.contains('تلميع') ||
        cat.contains('عناية') ||
        cat.contains('detailing')) {
      return 'assets/images/categories/cat_detailing.webp';
    } else if (cat.contains('معارض') ||
        cat.contains('تأجير') ||
        cat.contains('vehicles')) {
      return 'assets/images/categories/cat_vehicles.webp';
    }
    return 'assets/images/home_hero_cover.jpg';
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.sellerName?.trim().isNotEmpty == true
        ? widget.sellerName!.trim()
        : 'Roadik';
    final effectiveIsDemo = widget.isDemo || widget.publicId.startsWith('demo');
    final showPhoneAction =
        effectiveIsDemo || widget.phoneUrl?.trim().isNotEmpty == true;
    final profile = DemoPublicBusinessContent.forCategory(
      categoryId: widget.categoryId,
      categoryName: widget.category,
    );
    final coverAsset = _getCoverAsset(widget.categoryId, widget.category);

    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: CustomScrollView(
        slivers: [
          // 1. Web-grade Luxury Cover Hero with Frosted Glass Back & Share buttons
          SliverAppBar(
            expandedHeight: 180.h,
            pinned: true,
            backgroundColor: const Color(0xFF0C0E12),
            leading: Padding(
              padding: EdgeInsets.all(8.r),
              child: CircleAvatar(
                backgroundColor: Colors.black.withValues(alpha: 0.65),
                child: IconButton(
                  icon: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.chevron_right_rounded
                        : Icons.chevron_left_rounded,
                    color: Colors.white,
                    size: 22.sp,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: EdgeInsets.all(8.r),
                child: CircleAvatar(
                  backgroundColor: Colors.black.withValues(alpha: 0.65),
                  child: IconButton(
                    icon: Icon(
                      Icons.share_outlined,
                      color: Colors.white,
                      size: 18.sp,
                    ),
                    onPressed: () {
                      AppToast.showSuccess(
                        context,
                        AppStrings.businessLinkCopied.tr(context),
                      );
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    coverAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.45),
                          Colors.transparent,
                          const Color(0xFF0C0E12),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Profile Details, Actions, About, Services, Reels & Reviews
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Overlapping Avatar + Follow Button Row
                  Transform.translate(
                    offset: Offset(0, -28.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Large circular logo avatar matching Web
                        Container(
                          width: 68.r,
                          height: 68.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF1B1E26),
                            border: Border.all(
                              color: const Color(0xFF0C0E12),
                              width: 3.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.storefront_rounded,
                              color: AppColors.roadikYellow,
                              size: 32.sp,
                            ),
                          ),
                        ),
                        const Spacer(),

                        // "+ متابعة" / "✓ المتابَعون" Interactive Pill
                        InkWell(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setState(() => _isFollowing = !_isFollowing);
                            AppToast.showSuccess(
                              context,
                              _isFollowing
                                  ? AppStrings.followedBusinessSuccess.tr(
                                      context,
                                    )
                                  : AppStrings.unfollowedBusinessSuccess.tr(
                                      context,
                                    ),
                            );
                          },
                          borderRadius: BorderRadius.circular(20.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: _isFollowing
                                  ? const Color(0xFF1B1E26)
                                  : AppColors.roadikYellow,
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: _isFollowing
                                    ? Colors.white24
                                    : AppColors.roadikYellow,
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              _isFollowing
                                  ? AppStrings.followingStatus.tr(context)
                                  : AppStrings.followAction.tr(context),
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.bold,
                                color: _isFollowing
                                    ? Colors.white70
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Business Name + Verified Check
                  Transform.translate(
                    offset: Offset(0, -18.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18.5.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (widget.isVerified) ...[
                              SizedBox(width: 6.w),
                              RoadikVerifiedBadge(size: 18.r),
                            ],
                          ],
                        ),
                        SizedBox(height: 5.h),

                        // Tagline
                        if (widget.category?.isNotEmpty == true)
                          Text(
                            widget.category!,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        SizedBox(height: 8.h),

                        // Meta Facts Row: Rating, Followers, Location
                        Row(
                          children: [
                            // Rating
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 13.sp,
                                    color: Colors.orange.shade600,
                                  ),
                                  SizedBox(width: 3.w),
                                  Text(
                                    '${widget.rating ?? '5.0'} (${widget.reviews ?? '1'})',
                                    style: TextStyle(
                                      color: Colors.orange.shade500,
                                      fontSize: 10.5.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10.w),

                            // Followers Count
                            Text(
                              '92 ${AppStrings.followersCount.tr(context)}',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 11.sp,
                              ),
                            ),
                            SizedBox(width: 10.w),

                            // Location link (tappable)
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const RoadikMapScreen(),
                                    ),
                                  );
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_on_rounded,
                                      size: 13.sp,
                                      color: AppColors.roadikRed,
                                    ),
                                    SizedBox(width: 3.w),
                                    Expanded(
                                      child: Text(
                                        widget.city?.isNotEmpty == true
                                            ? widget.city!
                                            : AppStrings.cairoEgypt.tr(context),
                                        style: TextStyle(
                                          color: Colors.white60,
                                          fontSize: 11.sp,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Colors.white24,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),

                        // 3. Web-style Action Buttons Row
                        Row(
                          children: [
                            // 1. مراسلة (Chat CTA)
                            Expanded(
                              flex: 4,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.roadikYellow,
                                  foregroundColor: Colors.black,
                                  padding: EdgeInsets.symmetric(vertical: 10.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  LeadContactCoordinator.instance.startChat(
                                    context: context,
                                    isDemo: effectiveIsDemo,
                                    targetType: LeadTargetType.business,
                                    targetReference: widget.publicId.isNotEmpty
                                        ? widget.publicId
                                        : 'business-lead',
                                    counterpartyName: name,
                                    contextLabel: name,
                                  );
                                },
                                icon: Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 16.sp,
                                ),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    AppStrings.message.tr(context),
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (showPhoneAction) SizedBox(width: 8.w),

                            // 2. اتصال (Call CTA)
                            if (showPhoneAction)
                              Expanded(
                                flex: 3,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF10B981),
                                    side: const BorderSide(
                                      color: Color(0xFF10B981),
                                      width: 1.0,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                  onPressed: () {
                                    LeadContactCoordinator.instance
                                        .startPhoneContact(
                                          context: context,
                                          isDemo: effectiveIsDemo,
                                          targetType: LeadTargetType.business,
                                          targetReference:
                                              widget.publicId.isNotEmpty
                                              ? widget.publicId
                                              : 'business-lead',
                                          phoneUrl:
                                              widget.phoneUrl ??
                                              '+201000000000',
                                          counterpartyName: name,
                                          contextLabel: name,
                                        );
                                  },
                                  icon: Icon(Icons.call_rounded, size: 16.sp),
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      AppStrings.callAction.tr(context),
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            SizedBox(width: 8.w),

                            // 3. خريطة (Map CTA)
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RoadikMapScreen(),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(12.r),
                              child: Container(
                                width: 42.r,
                                height: 42.r,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1B1E26),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: Colors.white12,
                                    width: 1.0,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.roadikRed,
                                  size: 20.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 4. "عن النشاط" (About Card)
                  _buildSectionContainer(
                    title: AppStrings.aboutBusiness.tr(context),
                    icon: Icons.info_outline_rounded,
                    child: Text(
                      profile.descriptionKey.tr(context),
                      style: TextStyle(
                        color: Colors.white70,
                        height: 1.55,
                        fontSize: 12.5.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // 5. "الخدمات المتاحة" (Services List)
                  _buildSectionContainer(
                    title: AppStrings.availableServices.tr(context),
                    icon: Icons.miscellaneous_services_outlined,
                    child: Column(
                      children: [
                        for (final service in profile.services) ...[
                          _BusinessServiceCard(
                            service: service,
                            onTap: widget.publicId.isEmpty
                                ? null
                                : () => _requestService(context, name, service),
                          ),
                          SizedBox(height: 8.h),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // 6. "الريلات" (Reels Section)
                  _buildSectionContainer(
                    title: AppStrings.reelsAndVideos.tr(context),
                    icon: Icons.play_circle_outline_rounded,
                    child: SizedBox(
                      height: 130.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: profile.recentWorks.length,
                        separatorBuilder: (_, _) => SizedBox(width: 10.w),
                        itemBuilder: (context, index) {
                          final work = profile.recentWorks[index];
                          return _WebReelPreviewCard(
                            key: ValueKey('business-reel-$index'),
                            title: work.titleKey.tr(context),
                            thumbnailPath: work.thumbnailPath,
                            onTap: () => TikTokStyleReelPlayer.open(
                              context,
                              reels: [
                                ReelVideoItem(
                                  id: '${widget.publicId}-work-$index',
                                  videoUrl: ReelDemoMedia.videoForPoster(
                                    work.thumbnailPath,
                                  ),
                                  thumbnailUrl: work.thumbnailPath,
                                  authorName: name,
                                  authorCategory: widget.category ?? '',
                                  title: work.titleKey.tr(context),
                                  isDemoData: true,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // 7. "التقييمات" (Reviews Section)
                  _buildSectionContainer(
                    title: AppStrings.ratingsAndReviews.tr(context),
                    icon: Icons.rate_review_outlined,
                    child: _buildReviewsSummary(),
                  ),
                  SizedBox(height: 36.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16.sp, color: AppColors.roadikYellow),
              SizedBox(width: 7.w),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          child,
        ],
      ),
    );
  }

  Widget _buildReviewsSummary() {
    return Column(
      children: [
        Row(
          children: [
            Text(
              widget.rating ?? '5.0',
              style: TextStyle(
                fontSize: 28.sp,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade500,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(
                      5,
                      (i) => Icon(
                        Icons.star_rounded,
                        size: 16.sp,
                        color: Colors.orange.shade600,
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${AppStrings.viewAllReviews.tr(context)} (${widget.reviews ?? '1'})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white54, fontSize: 10.5.sp),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Container(
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            color: const Color(0xFF1B1E26),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.verifiedCustomer.tr(context),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    AppStrings.oneWeekAgo.tr(context),
                    style: TextStyle(color: Colors.white38, fontSize: 10.sp),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                AppStrings.demoReviewComment.tr(context),
                style: TextStyle(color: Colors.white70, fontSize: 11.sp),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _requestService(
    BuildContext context,
    String businessName,
    DemoBusinessService service,
  ) async {
    final formKey = GlobalKey<FormState>();
    final kind = service.requestKind;
    String details = '';
    String vehicle = '';
    String location = '';
    String product = '';
    DateTime? preferredDate;
    TimeOfDay? preferredTime;

    final requestDetails = await showModalBottomSheet<_ServiceRequestDetails>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF14171E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              border: Border.all(color: const Color(0xFF262C3A)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      '${AppStrings.requestService.tr(context)}: ${service.titleKey.tr(context)}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight:
                            MediaQuery.of(sheetContext).size.height * .58,
                      ),
                      child: SingleChildScrollView(
                        child: Form(
                          key: formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (kind == DemoBusinessRequestKind.vehicle ||
                                  kind == DemoBusinessRequestKind.roadside) ...[
                                _RequestTextField(
                                  initialValue: vehicle,
                                  onChanged: (value) => vehicle = value,
                                  label: AppStrings.vehicleDetails.tr(context),
                                  hint: AppStrings.vehicleDetailsHint.tr(
                                    context,
                                  ),
                                  requiredField: true,
                                ),
                                SizedBox(height: 10.h),
                              ],
                              if (kind == DemoBusinessRequestKind.roadside) ...[
                                _RequestTextField(
                                  initialValue: location,
                                  onChanged: (value) => location = value,
                                  label: AppStrings.roadsideLocation.tr(
                                    context,
                                  ),
                                  hint: AppStrings.roadsideLocationHint.tr(
                                    context,
                                  ),
                                  requiredField: true,
                                ),
                                SizedBox(height: 10.h),
                              ],
                              if (kind == DemoBusinessRequestKind.product) ...[
                                _RequestTextField(
                                  initialValue: product,
                                  onChanged: (value) => product = value,
                                  label: AppStrings.productDetails.tr(context),
                                  hint: AppStrings.productDetailsHint.tr(
                                    context,
                                  ),
                                  requiredField: true,
                                ),
                                SizedBox(height: 10.h),
                              ],
                              _RequestTextField(
                                initialValue: details,
                                onChanged: (value) => details = value,
                                label: AppStrings.requestDetails.tr(context),
                                hint: service.descriptionKey.tr(context),
                                requiredField: true,
                                maxLines: 3,
                              ),
                              if (service.requiresAppointment) ...[
                                SizedBox(height: 10.h),
                                _AppointmentPickerField(
                                  key: const ValueKey('service-request-date'),
                                  label: AppStrings.preferredAppointmentDate.tr(
                                    context,
                                  ),
                                  hint: AppStrings.selectAppointmentDate.tr(
                                    context,
                                  ),
                                  value: preferredDate == null
                                      ? ''
                                      : MaterialLocalizations.of(
                                          context,
                                        ).formatMediumDate(preferredDate!),
                                  icon: Icons.calendar_today_outlined,
                                  onPressed: () async {
                                    final now = DateTime.now();
                                    final selected = await showDatePicker(
                                      context: context,
                                      initialDate: preferredDate ?? now,
                                      firstDate: DateTime(
                                        now.year,
                                        now.month,
                                        now.day,
                                      ),
                                      lastDate: DateTime(now.year + 2),
                                    );
                                    if (selected != null) {
                                      setSheetState(
                                        () => preferredDate = selected,
                                      );
                                    }
                                  },
                                ),
                                SizedBox(height: 8.h),
                                _AppointmentPickerField(
                                  key: const ValueKey('service-request-time'),
                                  label: AppStrings.preferredAppointmentTime.tr(
                                    context,
                                  ),
                                  hint: AppStrings.selectAppointmentTime.tr(
                                    context,
                                  ),
                                  value: preferredTime == null
                                      ? ''
                                      : MaterialLocalizations.of(
                                          context,
                                        ).formatTimeOfDay(preferredTime!),
                                  icon: Icons.schedule_outlined,
                                  onPressed: () async {
                                    final selected = await showTimePicker(
                                      context: context,
                                      initialTime:
                                          preferredTime ?? TimeOfDay.now(),
                                    );
                                    if (selected != null) {
                                      setSheetState(
                                        () => preferredTime = selected,
                                      );
                                    }
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    SizedBox(
                      width: double.infinity,
                      height: 44.h,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.roadikYellow,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final fields = <String, String>{
                            if (vehicle.trim().isNotEmpty)
                              AppStrings.vehicleDetails.tr(context): vehicle
                                  .trim(),
                            if (location.trim().isNotEmpty)
                              AppStrings.roadsideLocation.tr(context): location
                                  .trim(),
                            if (product.trim().isNotEmpty)
                              AppStrings.productDetails.tr(context): product
                                  .trim(),
                            if (preferredDate != null)
                              AppStrings.preferredAppointmentDate.tr(
                                context,
                              ): MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(preferredDate!),
                            if (preferredTime != null)
                              AppStrings.preferredAppointmentTime.tr(
                                context,
                              ): MaterialLocalizations.of(
                                context,
                              ).formatTimeOfDay(preferredTime!),
                            AppStrings.requestDetails.tr(context): details
                                .trim(),
                          };
                          Navigator.pop(
                            sheetContext,
                            _ServiceRequestDetails(
                              message: fields.entries
                                  .map(
                                    (entry) => '${entry.key}: ${entry.value}',
                                  )
                                  .join('\n'),
                            ),
                          );
                        },
                        child: Text(
                          AppStrings.sendDemoRequest.tr(context),
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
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
      ),
    );

    if (requestDetails == null || !context.mounted) return;

    await context.read<MerchantDemoCubit>().addLead(
      DemoLead(
        id: 'DEMO-LEAD-${DateTime.now().microsecondsSinceEpoch}',
        customerName: AppStrings.anonymousUser,
        contextLabel: '$businessName · ${service.titleKey.tr(context)}',
        message: requestDetails.message,
        source: DemoLeadSource.profile,
        channel: DemoContactChannel.chat,
        status: DemoLeadStatus.waiting,
        updatedAt: DateTime.now(),
      ),
    );

    if (!context.mounted) return;
    AppToast.showSuccess(context, AppStrings.demoRequestSent.tr(context));
    Navigator.of(context).pushNamed(AppRoutes.myServiceRequests);
  }
}

class _WebReelPreviewCard extends StatelessWidget {
  const _WebReelPreviewCard({
    super.key,
    required this.title,
    required this.thumbnailPath,
    required this.onTap,
  });

  final String title;
  final String thumbnailPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    key: key,
    onTap: onTap,
    borderRadius: BorderRadius.circular(12.r),
    child: Container(
      width: 95.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 0.8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(thumbnailPath, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            Center(
              child: Container(
                width: 32.r,
                height: 32.r,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white30, width: 1.0),
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
            ),
            Positioned(
              bottom: 6.h,
              left: 6.w,
              right: 6.w,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BusinessServiceCard extends StatelessWidget {
  const _BusinessServiceCard({required this.service, required this.onTap});

  final DemoBusinessService service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF1B1E26),
    borderRadius: BorderRadius.circular(12.r),
    child: InkWell(
      key: ValueKey('request-service-${service.id}'),
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(12.r),
        child: Row(
          children: [
            Icon(
              service.requiresAppointment
                  ? Icons.event_available_outlined
                  : Icons.miscellaneous_services_outlined,
              color: AppColors.roadikYellow,
              size: 18.sp,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.titleKey.tr(context),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    service.descriptionKey.tr(context),
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 10.5.sp,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColors.roadikYellow.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                AppStrings.orderServiceAction.tr(context),
                style: TextStyle(
                  color: AppColors.roadikYellow,
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RequestTextField extends StatelessWidget {
  const _RequestTextField({
    required this.initialValue,
    required this.onChanged,
    required this.label,
    required this.hint,
    this.requiredField = false,
    this.maxLines = 1,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;
  final String label;
  final String hint;
  final bool requiredField;
  final int maxLines;

  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: initialValue,
    onChanged: onChanged,
    maxLines: maxLines,
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: const TextStyle(color: Colors.white54),
      filled: true,
      fillColor: const Color(0xFF1B202B),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF343B49)),
      ),
    ),
    validator: requiredField
        ? (value) => value == null || value.trim().isEmpty
              ? AppStrings.requiredField.tr(context)
              : null
        : null,
  );
}

class _AppointmentPickerField extends StatelessWidget {
  const _AppointmentPickerField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String hint;
  final String value;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: Colors.white70)),
      SizedBox(height: 6.h),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18.sp),
          label: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value.isEmpty ? hint : value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            alignment: AlignmentDirectional.centerStart,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
            side: const BorderSide(color: Color(0xFF343B49)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ),
      ),
    ],
  );
}

class _ServiceRequestDetails {
  const _ServiceRequestDetails({required this.message});

  final String message;
}
