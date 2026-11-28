import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'demo_reel_edit_dialog.dart';
import 'my_reel_auxiliary_widgets.dart';

class DemoReelTile extends StatelessWidget {
  const DemoReelTile({super.key, required this.reel});

  final DemoReel reel;

  String _statusLabel(BuildContext context) => switch (reel.status) {
    DemoReelStatus.published => AppStringsCatalog02.reelStatusPublished.tr(context),
    DemoReelStatus.draft => AppStringsCatalog02.reelStatusDraft.tr(context),
    DemoReelStatus.sold => AppStringsCatalog02.reelStatusSold.tr(context),
    DemoReelStatus.hidden => AppStringsCatalog02.reelStatusHidden.tr(context),
  };

  @override
  Widget build(BuildContext context) {
    final accent = reel.status == DemoReelStatus.published
        ? const Color(0xFF34D399)
        : AppColors.roadikYellow;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: const Color(0xFF202633),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  reel.topic == AppStringsCatalog02.generalReel
                      ? Icons.play_circle_outline_rounded
                      : Icons.directions_car_outlined,
                  color: Colors.white70,
                ),
              ),
              SizedBox(width: 11.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reel.title.tr(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      reel.topic.tr(context),
                      style: TextStyle(color: Colors.white60, fontSize: 11.sp),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                key: ValueKey('reel-actions-${reel.id}'),
                tooltip: AppStringsCatalog02.editReel.tr(context),
                color: const Color(0xFF1B202B),
                iconColor: Colors.white70,
                onSelected: (action) => _handleAction(context, action),
                itemBuilder: (_) => [
                  if (reel.status == DemoReelStatus.draft)
                    PopupMenuItem(
                      value: 'publish',
                      child: Text(AppStringsCatalog02.publishNow.tr(context)),
                    ),
                  if (reel.status == DemoReelStatus.published) ...[
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(AppStringsCatalog02.editReel.tr(context)),
                    ),
                    PopupMenuItem(
                      value: 'hide',
                      child: Text(AppStringsCatalog02.hideReel.tr(context)),
                    ),
                    PopupMenuItem(
                      value: 'sold',
                      child: Text(AppStringsCatalog02.markAsSold.tr(context)),
                    ),
                  ],
                  if (reel.status == DemoReelStatus.hidden)
                    PopupMenuItem(
                      value: 'show',
                      child: Text(AppStringsCatalog02.showReel.tr(context)),
                    ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(AppStringsCatalog02.deleteReel.tr(context)),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 11.h),
          Text(
            reel.caption.tr(context),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12.sp,
              height: 1.4,
            ),
          ),
          if (_isVehicleReel(reel) &&
              _vehicleSummary(context, reel).isNotEmpty) ...[
            SizedBox(height: 7.h),
            Row(
              children: [
                Icon(
                  Icons.directions_car_outlined,
                  color: AppColors.roadikYellow,
                  size: 15.sp,
                ),
                SizedBox(width: 5.w),
                Expanded(
                  child: Text(
                    _vehicleSummary(context, reel),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white60, fontSize: 11.sp),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 12.h),
          Row(
            children: [
              DemoReelMetric(
                icon: Icons.visibility_outlined,
                value: reel.views,
                label: AppStringsCatalog02.reelViews,
              ),
              SizedBox(width: 14.w),
              DemoReelMetric(
                icon: Icons.favorite_border_rounded,
                value: reel.likes,
                label: AppStringsCatalog02.reelLikes,
              ),
              SizedBox(width: 14.w),
              DemoReelMetric(
                icon: Icons.bookmark_border_rounded,
                value: reel.saves,
                label: AppStringsCatalog02.reelSaves,
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  _statusLabel(context),
                  style: TextStyle(
                    color: accent,
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, String action) async {
    final cubit = context.read<MerchantDemoCubit>();
    switch (action) {
      case 'publish':
        await cubit.updateReelStatus(reel.id, DemoReelStatus.published);
      case 'hide':
        await cubit.updateReelStatus(reel.id, DemoReelStatus.hidden);
      case 'show':
        await cubit.updateReelStatus(reel.id, DemoReelStatus.published);
      case 'sold':
        await cubit.updateReelStatus(reel.id, DemoReelStatus.sold);
      case 'edit':
        await _edit(context, reel);
      case 'delete':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: const Color(0xFF14171E),
            title: Text(
              AppStringsCatalog02.deleteReel.tr(context),
              style: const TextStyle(color: Colors.white),
            ),
            content: Text(
              AppStringsCatalog02.deleteReelConfirmation.tr(context),
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(AppStringsCatalog02.cancel.tr(context)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(AppStringsCatalog02.delete.tr(context)),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          await cubit.deleteReel(reel.id);
        }
    }
  }

  Future<void> _edit(BuildContext context, DemoReel reel) async {
    final hasVehicleDetails = _isVehicleReel(reel);
    final result = await showDialog<DemoReelEditValues>(
      context: context,
      builder: (_) =>
          DemoReelEditDialog(reel: reel, hasVehicleDetails: hasVehicleDetails),
    );
    if (result != null && context.mounted) {
      await context.read<MerchantDemoCubit>().updateReelDetails(
        reel: reel,
        title: result.title,
        caption: result.caption,
        vehicleBrand: result.vehicleBrand,
        vehicleModel: result.vehicleModel,
        vehicleYear: result.vehicleYear,
        mileage: result.mileage,
        generation: result.generation,
        price: result.price,
      );
    }
  }

  bool _isVehicleReel(DemoReel reel) => [
    AppStringsCatalog02.newCars,
    AppStringsCatalog02.usedCars,
    AppStringsCatalog02.carRental,
  ].contains(reel.topic);

  String _vehicleSummary(BuildContext context, DemoReel reel) => [
    reel.vehicleBrand,
    reel.vehicleModel,
    reel.vehicleYear,
    reel.mileage,
    reel.generation,
    if (reel.topic == AppStringsCatalog02.usedCars && reel.price.isNotEmpty)
      '${AppStringsCatalog01.price.tr(context)} ${reel.price}',
  ].where((part) => part.trim().isNotEmpty).join(' · ');
}
