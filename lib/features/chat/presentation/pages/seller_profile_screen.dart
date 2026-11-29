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
import '../widgets/seller_profile_components.dart';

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

  SliverAppBar _buildHeroSliver(String coverAsset) {
    return SliverAppBar(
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
                  AppStringsCatalog07.businessLinkCopied.tr(context),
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
    );
  }

  Widget _buildProfileIdentity(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, -28.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 68.r,
            height: 68.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1B1E26),
              border: Border.all(color: const Color(0xFF0C0E12), width: 3.5),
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
          InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _isFollowing = !_isFollowing);
              AppToast.showSuccess(
                context,
                _isFollowing
                    ? AppStringsCatalog07.followedBusinessSuccess.tr(context)
                    : AppStringsCatalog07.unfollowedBusinessSuccess.tr(context),
              );
            },
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: _isFollowing
                    ? const Color(0xFF1B1E26)
                    : AppColors.roadikYellow,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: _isFollowing ? Colors.white24 : AppColors.roadikYellow,
                  width: 1.0,
                ),
              ),
              child: Text(
                _isFollowing
                    ? AppStringsCatalog07.followingStatus.tr(context)
                    : AppStringsCatalog07.followAction.tr(context),
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.bold,
                  color: _isFollowing ? Colors.white70 : Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetails(
    BuildContext context,
    String name,
    bool effectiveIsDemo,
    bool showPhoneAction,
  ) {
    return Transform.translate(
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
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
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
              Text(
                '92 ${AppStringsCatalog03.followersCount.tr(context)}',
                style: TextStyle(color: Colors.white54, fontSize: 11.sp),
              ),
              SizedBox(width: 10.w),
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
                              : AppStringsCatalog01.cairoEgypt.tr(context),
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
          Row(
            children: [
              Expanded(
                flex: 4,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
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
                  icon: Icon(Icons.chat_bubble_outline_rounded, size: 16.sp),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      AppStringsCatalog07.message.tr(context),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              if (showPhoneAction) SizedBox(width: 8.w),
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
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: () {
                      LeadContactCoordinator.instance.startPhoneContact(
                        context: context,
                        isDemo: effectiveIsDemo,
                        targetType: LeadTargetType.business,
                        targetReference: widget.publicId.isNotEmpty
                            ? widget.publicId
                            : 'business-lead',
                        phoneUrl: widget.phoneUrl ?? '+201000000000',
                        counterpartyName: name,
                        contextLabel: name,
                      );
                    },
                    icon: Icon(Icons.call_rounded, size: 16.sp),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppStringsCatalog01.callAction.tr(context),
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              SizedBox(width: 8.w),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RoadikMapScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1E26),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.white12, width: 1.0),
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

    final requestDetails = await showModalBottomSheet<ServiceRequestDetails>(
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
                      '${AppStringsCatalog03.requestService.tr(context)}: ${service.titleKey.tr(context)}',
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
                                RequestTextField(
                                  initialValue: vehicle,
                                  onChanged: (value) => vehicle = value,
                                  label: AppStringsCatalog03.vehicleDetails.tr(
                                    context,
                                  ),
                                  hint: AppStringsCatalog03.vehicleDetailsHint
                                      .tr(context),
                                  requiredField: true,
                                ),
                                SizedBox(height: 10.h),
                              ],
                              if (kind == DemoBusinessRequestKind.roadside) ...[
                                RequestTextField(
                                  initialValue: location,
                                  onChanged: (value) => location = value,
                                  label: AppStringsCatalog03.roadsideLocation
                                      .tr(context),
                                  hint: AppStringsCatalog03.roadsideLocationHint
                                      .tr(context),
                                  requiredField: true,
                                ),
                                SizedBox(height: 10.h),
                              ],
                              if (kind == DemoBusinessRequestKind.product) ...[
                                RequestTextField(
                                  initialValue: product,
                                  onChanged: (value) => product = value,
                                  label: AppStringsCatalog03.productDetails.tr(
                                    context,
                                  ),
                                  hint: AppStringsCatalog03.productDetailsHint
                                      .tr(context),
                                  requiredField: true,
                                ),
                                SizedBox(height: 10.h),
                              ],
                              RequestTextField(
                                initialValue: details,
                                onChanged: (value) => details = value,
                                label: AppStringsCatalog03.requestDetails.tr(
                                  context,
                                ),
                                hint: service.descriptionKey.tr(context),
                                requiredField: true,
                                maxLines: 3,
                              ),
                              if (service.requiresAppointment) ...[
                                SizedBox(height: 10.h),
                                AppointmentPickerField(
                                  key: const ValueKey('service-request-date'),
                                  label: AppStringsCatalog03
                                      .preferredAppointmentDate
                                      .tr(context),
                                  hint: AppStringsCatalog03
                                      .selectAppointmentDate
                                      .tr(context),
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
                                AppointmentPickerField(
                                  key: const ValueKey('service-request-time'),
                                  label: AppStringsCatalog03
                                      .preferredAppointmentTime
                                      .tr(context),
                                  hint: AppStringsCatalog03
                                      .selectAppointmentTime
                                      .tr(context),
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
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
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
                              AppStringsCatalog03.vehicleDetails.tr(context):
                                  vehicle.trim(),
                            if (location.trim().isNotEmpty)
                              AppStringsCatalog03.roadsideLocation.tr(context):
                                  location.trim(),
                            if (product.trim().isNotEmpty)
                              AppStringsCatalog03.productDetails.tr(context):
                                  product.trim(),
                            if (preferredDate != null)
                              AppStringsCatalog03.preferredAppointmentDate.tr(
                                context,
                              ): MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(preferredDate!),
                            if (preferredTime != null)
                              AppStringsCatalog03.preferredAppointmentTime.tr(
                                context,
                              ): MaterialLocalizations.of(
                                context,
                              ).formatTimeOfDay(preferredTime!),
                            AppStringsCatalog03.requestDetails.tr(context):
                                details.trim(),
                          };
                          Navigator.pop(
                            sheetContext,
                            ServiceRequestDetails(
                              message: fields.entries
                                  .map(
                                    (entry) => '${entry.key}: ${entry.value}',
                                  )
                                  .join('\n'),
                            ),
                          );
                        },
                        child: Text(
                          AppStringsCatalog03.sendDemoRequest.tr(context),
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
        customerName: AppStringsCatalog06.anonymousUser,
        contextLabel: '$businessName · ${service.titleKey.tr(context)}',
        message: requestDetails.message,
        source: DemoLeadSource.profile,
        channel: DemoContactChannel.chat,
        status: DemoLeadStatus.waiting,
        updatedAt: DateTime.now(),
      ),
    );

    if (!context.mounted) return;
    AppToast.showSuccess(
      context,
      AppStringsCatalog03.demoRequestSent.tr(context),
    );
    Navigator.of(context).pushNamed(AppRoutes.myServiceRequests);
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
                    '${AppStringsCatalog10.viewAllReviews.tr(context)} (${widget.reviews ?? '1'})',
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
                      AppStringsCatalog07.verifiedCustomer.tr(context),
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
                    AppStringsCatalog10.oneWeekAgo.tr(context),
                    style: TextStyle(color: Colors.white38, fontSize: 10.sp),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                AppStringsCatalog10.demoReviewComment.tr(context),
                style: TextStyle(color: Colors.white70, fontSize: 11.sp),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildBusinessSections(
    BuildContext context,
    String name,
    DemoPublicBusinessContent profile,
  ) {
    return [
      _buildSectionContainer(
        title: AppStringsCatalog07.aboutBusiness.tr(context),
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
      _buildSectionContainer(
        title: AppStringsCatalog07.availableServices.tr(context),
        icon: Icons.miscellaneous_services_outlined,
        child: Column(
          children: [
            for (final service in profile.services) ...[
              BusinessServiceCard(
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
      _buildSectionContainer(
        title: AppStringsCatalog07.reelsAndVideos.tr(context),
        icon: Icons.play_circle_outline_rounded,
        child: SizedBox(
          height: 130.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: profile.recentWorks.length,
            separatorBuilder: (_, _) => SizedBox(width: 10.w),
            itemBuilder: (context, index) {
              final work = profile.recentWorks[index];
              return WebReelPreviewCard(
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
      _buildSectionContainer(
        title: AppStringsCatalog07.ratingsAndReviews.tr(context),
        icon: Icons.rate_review_outlined,
        child: _buildReviewsSummary(),
      ),
      SizedBox(height: 36.h),
    ];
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
          _buildHeroSliver(coverAsset),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileIdentity(context),
                  _buildProfileDetails(
                    context,
                    name,
                    effectiveIsDemo,
                    showPhoneAction,
                  ),
                  ..._buildBusinessSections(context, name, profile),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
