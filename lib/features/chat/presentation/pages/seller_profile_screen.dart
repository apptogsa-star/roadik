import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';
import 'package:roadik/features/merchant_flow/domain/entities/public_business_demo.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'package:roadik/features/reels/data/reel_demo_media.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';

class SellerProfileScreen extends StatelessWidget {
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
  });

  final String publicId;
  final String? sellerName;
  final String? category;
  final String? categoryId;
  final String? city;
  final String? rating;
  final String? reviews;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    final name = sellerName?.trim().isNotEmpty == true
        ? sellerName!.trim()
        : 'Roadik';
    final profile = DemoPublicBusinessContent.forCategory(
      categoryId: categoryId,
      categoryName: category,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      appBar: AppBar(
        title: Text(AppStrings.publicBusiness.tr(context)),
        backgroundColor: const Color(0xFF0C0E12),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
        children: [
          _BusinessSummary(
            name: name,
            category: category,
            city: city,
            rating: rating,
            reviews: reviews,
            isVerified: isVerified,
          ),
          SizedBox(height: 22.h),
          _SectionHeading(title: AppStrings.businessAbout.tr(context)),
          SizedBox(height: 8.h),
          Text(
            profile.descriptionKey.tr(context),
            style: TextStyle(
              color: Colors.white70,
              height: 1.5,
              fontSize: 13.sp,
            ),
          ),
          SizedBox(height: 22.h),
          _SectionHeading(title: AppStrings.businessServices.tr(context)),
          SizedBox(height: 9.h),
          for (final service in profile.services) ...[
            _BusinessServiceCard(
              service: service,
              onTap: publicId.isEmpty
                  ? null
                  : () => _requestService(context, name, service),
            ),
            SizedBox(height: 9.h),
          ],
          SizedBox(height: 13.h),
          _SectionHeading(title: AppStrings.businessReels.tr(context)),
          SizedBox(height: 9.h),
          SizedBox(
            height: 104.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: profile.recentWorks.length,
              separatorBuilder: (_, _) => SizedBox(width: 9.w),
              itemBuilder: (context, index) {
                final work = profile.recentWorks[index];
                return _RecentWorkPreview(
                  key: ValueKey('business-reel-$index'),
                  title: work.titleKey.tr(context),
                  thumbnailPath: work.thumbnailPath,
                  onTap: () => TikTokStyleReelPlayer.open(
                    context,
                    reels: [
                      ReelVideoItem(
                        id: '$publicId-work-$index',
                        videoUrl: ReelDemoMedia.videoForPoster(
                          work.thumbnailPath,
                        ),
                        thumbnailUrl: work.thumbnailPath,
                        authorName: name,
                        authorCategory: category ?? '',
                        title: work.titleKey.tr(context),
                        isDemoData: true,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            AppStrings.demoDataNotice.tr(context),
            style: TextStyle(color: Colors.white54, fontSize: 11.sp),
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
    var details = '';
    var vehicle = '';
    var location = '';
    var product = '';
    DateTime? preferredDate;
    TimeOfDay? preferredTime;
    final kind = service.requestKind;
    const asksForVehicle = true;

    final requestDetails = await showModalBottomSheet<_ServiceRequestDetails>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF14171E),
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          top: false,
          child: FractionallySizedBox(
            heightFactor: .84,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                18.w,
                6.h,
                18.w,
                MediaQuery.viewInsetsOf(sheetContext).bottom + 12.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.titleKey.tr(context),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    AppStrings.chooseRequestDetails.tr(context),
                    style: TextStyle(color: Colors.white60, fontSize: 12.sp),
                  ),
                  SizedBox(height: 12.h),
                  Expanded(
                    child: Form(
                      key: formKey,
                      child: ListView(
                        padding: EdgeInsets.only(bottom: 10.h),
                        children: [
                          if (asksForVehicle) ...[
                            _RequestTextField(
                              initialValue: vehicle,
                              onChanged: (value) => vehicle = value,
                              label: AppStrings.vehicleDetails.tr(context),
                              hint: AppStrings.vehicleDetailsHint.tr(context),
                              requiredField:
                                  kind == DemoBusinessRequestKind.vehicle ||
                                  kind == DemoBusinessRequestKind.roadside,
                            ),
                            SizedBox(height: 10.h),
                          ],
                          if (kind == DemoBusinessRequestKind.roadside) ...[
                            _RequestTextField(
                              initialValue: location,
                              onChanged: (value) => location = value,
                              label: AppStrings.roadsideLocation.tr(context),
                              hint: AppStrings.roadsideLocationHint.tr(context),
                              requiredField: true,
                            ),
                            SizedBox(height: 10.h),
                          ],
                          if (kind == DemoBusinessRequestKind.product) ...[
                            _RequestTextField(
                              initialValue: product,
                              onChanged: (value) => product = value,
                              label: AppStrings.productDetails.tr(context),
                              hint: AppStrings.productDetailsHint.tr(context),
                            ),
                            SizedBox(height: 10.h),
                          ],
                          if (service.requiresAppointment) ...[
                            _AppointmentPreference(
                              label: AppStrings.preferredAppointmentDate.tr(
                                context,
                              ),
                              value: preferredDate == null
                                  ? AppStrings.appointmentNotSelected.tr(
                                      context,
                                    )
                                  : MaterialLocalizations.of(
                                      context,
                                    ).formatMediumDate(preferredDate!),
                              icon: Icons.calendar_today_outlined,
                              onPressed: () async {
                                final now = DateTime.now();
                                final picked = await showDatePicker(
                                  context: sheetContext,
                                  firstDate: DateTime(
                                    now.year,
                                    now.month,
                                    now.day,
                                  ),
                                  lastDate: DateTime(now.year + 1),
                                  initialDate: preferredDate ?? now,
                                );
                                if (picked != null) {
                                  setSheetState(() => preferredDate = picked);
                                }
                              },
                            ),
                            SizedBox(height: 8.h),
                            _AppointmentPreference(
                              label: AppStrings.preferredAppointmentTime.tr(
                                context,
                              ),
                              value: preferredTime == null
                                  ? AppStrings.appointmentNotSelected.tr(
                                      context,
                                    )
                                  : MaterialLocalizations.of(
                                      context,
                                    ).formatTimeOfDay(preferredTime!),
                              icon: Icons.schedule_outlined,
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: sheetContext,
                                  initialTime: preferredTime ?? TimeOfDay.now(),
                                );
                                if (picked != null) {
                                  setSheetState(() => preferredTime = picked);
                                }
                              },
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
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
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
                        Navigator.pop(
                          sheetContext,
                          _ServiceRequestDetails(
                            message: _composeRequestMessage(
                              context: context,
                              service: service,
                              details: details.trim(),
                              vehicle: vehicle.trim(),
                              location: location.trim(),
                              product: product.trim(),
                              date: preferredDate,
                              time: preferredTime,
                            ),
                          ),
                        );
                      },
                      child: Text(AppStrings.sendDemoRequest.tr(context)),
                    ),
                  ),
                ],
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
        isCustomerRequest: true,
      ),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.demoRequestSent.tr(context))),
    );
    Navigator.pushNamed(context, AppRoutes.myServiceRequests);
  }

  String _composeRequestMessage({
    required BuildContext context,
    required DemoBusinessService service,
    required String details,
    required String vehicle,
    required String location,
    required String product,
    required DateTime? date,
    required TimeOfDay? time,
  }) {
    final lines = <String>[];
    if (vehicle.isNotEmpty) {
      lines.add('${AppStrings.vehicleDetails.tr(context)}: $vehicle');
    }
    if (location.isNotEmpty) {
      lines.add('${AppStrings.roadsideLocation.tr(context)}: $location');
    }
    if (product.isNotEmpty) {
      lines.add('${AppStrings.productDetails.tr(context)}: $product');
    }
    if (date != null) {
      lines.add(
        '${AppStrings.preferredAppointmentDate.tr(context)}: '
        '${MaterialLocalizations.of(context).formatMediumDate(date)}',
      );
    }
    if (time != null) {
      lines.add(
        '${AppStrings.preferredAppointmentTime.tr(context)}: '
        '${MaterialLocalizations.of(context).formatTimeOfDay(time)}',
      );
    }
    lines.add(details);
    return lines.join('\n');
  }
}

class _BusinessSummary extends StatelessWidget {
  const _BusinessSummary({
    required this.name,
    required this.category,
    required this.city,
    required this.rating,
    required this.reviews,
    required this.isVerified,
  });

  final String name;
  final String? category;
  final String? city;
  final String? rating;
  final String? reviews;
  final bool isVerified;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(17.r),
    decoration: BoxDecoration(
      color: const Color(0xFF14171E),
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: const Color(0xFF262C3A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 28.r,
              backgroundColor: AppColors.primary.withValues(alpha: .14),
              child: Icon(
                Icons.storefront_outlined,
                color: AppColors.primary,
                size: 27.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (category?.isNotEmpty == true) ...[
                    SizedBox(height: 4.h),
                    Text(
                      category!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                    ),
                  ],
                ],
              ),
            ),
            if (isVerified) ...[
              SizedBox(width: 8.w),
              Tooltip(
                message: AppStrings.businessVerified.tr(context),
                child: Icon(
                  Icons.verified_rounded,
                  color: AppColors.roadikYellow,
                  size: 20.sp,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 17.h),
        _InfoRow(
          icon: Icons.location_on_outlined,
          label: AppStrings.businessLocation.tr(context),
          value: city?.isNotEmpty == true ? city! : '—',
        ),
        if (rating?.isNotEmpty == true)
          _InfoRow(
            icon: Icons.star_outline_rounded,
            label: AppStrings.businessRating.tr(context),
            value: reviews?.isNotEmpty == true ? '$rating · $reviews' : rating!,
          ),
      ],
    ),
  );
}

class _BusinessServiceCard extends StatelessWidget {
  const _BusinessServiceCard({required this.service, required this.onTap});

  final DemoBusinessService service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF14171E),
    borderRadius: BorderRadius.circular(14.r),
    child: InkWell(
      key: ValueKey('request-service-${service.id}'),
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  service.requiresAppointment
                      ? Icons.event_available_outlined
                      : Icons.miscellaneous_services_outlined,
                  color: AppColors.roadikYellow,
                  size: 19.sp,
                ),
                SizedBox(width: 9.w),
                Expanded(
                  child: Text(
                    service.titleKey.tr(context),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white54,
                  size: 20.sp,
                ),
              ],
            ),
            SizedBox(height: 7.h),
            Text(
              service.descriptionKey.tr(context),
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.sp,
                height: 1.4,
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.servicePriceOnRequest.tr(context),
                    style: TextStyle(color: Colors.white54, fontSize: 11.sp),
                  ),
                ),
                Text(
                  AppStrings.requestService.tr(context),
                  style: TextStyle(
                    color: AppColors.roadikYellow,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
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

class _RecentWorkPreview extends StatelessWidget {
  const _RecentWorkPreview({
    super.key,
    required this.title,
    required this.thumbnailPath,
    required this.onTap,
  });

  final String title;
  final String thumbnailPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF14171E),
    borderRadius: BorderRadius.circular(14.r),
    child: InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: 190.w,
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFF262C3A)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: SizedBox(
                width: 55.w,
                height: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  alignment: Alignment.center,
                  children: [
                    Image.asset(thumbnailPath, fit: BoxFit.cover),
                    ColoredBox(color: Colors.black26),
                    Icon(
                      Icons.play_circle_fill_rounded,
                      color: AppColors.roadikYellow,
                      size: 25.sp,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 9.w),
            Expanded(
              child: Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.5.sp,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: TextStyle(
      color: Colors.white,
      fontSize: 16.sp,
      fontWeight: FontWeight.bold,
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

class _AppointmentPreference extends StatelessWidget {
  const _AppointmentPreference({
    required this.label,
    required this.value,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFF343B49)),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
    ),
    child: Row(
      children: [
        Icon(icon, size: 17.sp, color: AppColors.roadikYellow),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 10.5.sp, color: Colors.white60),
              ),
              SizedBox(height: 3.h),
              Text(value, style: TextStyle(fontSize: 12.sp)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ServiceRequestDetails {
  const _ServiceRequestDetails({required this.message});

  final String message;
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: Row(
      children: [
        Icon(icon, color: Colors.white60, size: 17.sp),
        SizedBox(width: 8.w),
        Text(
          '$label: ',
          style: TextStyle(color: Colors.white60, fontSize: 12.sp),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(color: Colors.white, fontSize: 12.sp),
          ),
        ),
      ],
    ),
  );
}
