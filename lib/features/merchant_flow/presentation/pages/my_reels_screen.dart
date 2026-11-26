import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_state.dart';
import 'package:roadik/features/reels/presentation/widgets/roadik_top_header.dart';

class MyReelsScreen extends StatefulWidget {
  const MyReelsScreen({super.key});

  @override
  State<MyReelsScreen> createState() => _MyReelsScreenState();
}

class _MyReelsScreenState extends State<MyReelsScreen> {
  DemoReelStatus? _filter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Column(
          children: [
            const RoadikTopHeader(showBack: true),
            Expanded(
              child: BlocBuilder<MerchantDemoCubit, MerchantDemoState>(
                builder: (context, state) {
                  final reels = state.reels
                      .where(
                        (reel) => _filter == null || reel.status == _filter,
                      )
                      .toList();
                  return ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                    children: [
                      Text(
                        AppStrings.myReels.tr(context),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      _DemoNotice(),
                      SizedBox(height: 14.h),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _filterChip(context, null, AppStrings.allReels),
                            _filterChip(
                              context,
                              DemoReelStatus.published,
                              AppStrings.publishedReels,
                            ),
                            _filterChip(
                              context,
                              DemoReelStatus.draft,
                              AppStrings.draftReels,
                            ),
                            _filterChip(
                              context,
                              DemoReelStatus.sold,
                              AppStrings.soldReels,
                            ),
                            _filterChip(
                              context,
                              DemoReelStatus.hidden,
                              AppStrings.hiddenReels,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      if (state.isLoading && !state.isLoaded)
                        _buildReelsListShimmer()
                      else if (reels.isEmpty)
                        _EmptyReels()
                      else
                        ...reels.map((reel) => _ReelTile(reel: reel)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReelsListShimmer() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF141720),
      highlightColor: const Color(0xFF262C3A),
      child: Column(
        children: List.generate(
          3,
          (index) => Container(
            height: 120.h,
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip(
    BuildContext context,
    DemoReelStatus? status,
    String label,
  ) {
    final selected = _filter == status;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8.w),
      child: ChoiceChip(
        label: Text(label.tr(context)),
        selected: selected,
        onSelected: (_) => setState(() => _filter = status),
        selectedColor: AppColors.roadikYellow,
        backgroundColor: const Color(0xFF14171E),
        labelStyle: TextStyle(
          color: selected ? Colors.black : Colors.white70,
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: Color(0xFF262C3A)),
        showCheckmark: false,
      ),
    );
  }
}

class _ReelTile extends StatelessWidget {
  const _ReelTile({required this.reel});

  final DemoReel reel;

  String _statusLabel(BuildContext context) => switch (reel.status) {
    DemoReelStatus.published => AppStrings.reelStatusPublished.tr(context),
    DemoReelStatus.draft => AppStrings.reelStatusDraft.tr(context),
    DemoReelStatus.sold => AppStrings.reelStatusSold.tr(context),
    DemoReelStatus.hidden => AppStrings.reelStatusHidden.tr(context),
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
                  reel.topic == AppStrings.generalReel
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
                tooltip: AppStrings.editReel.tr(context),
                color: const Color(0xFF1B202B),
                iconColor: Colors.white70,
                onSelected: (action) => _handleAction(context, action),
                itemBuilder: (_) => [
                  if (reel.status == DemoReelStatus.draft)
                    PopupMenuItem(
                      value: 'publish',
                      child: Text(AppStrings.publishNow.tr(context)),
                    ),
                  if (reel.status == DemoReelStatus.published) ...[
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(AppStrings.editReel.tr(context)),
                    ),
                    PopupMenuItem(
                      value: 'hide',
                      child: Text(AppStrings.hideReel.tr(context)),
                    ),
                    PopupMenuItem(
                      value: 'sold',
                      child: Text(AppStrings.markAsSold.tr(context)),
                    ),
                  ],
                  if (reel.status == DemoReelStatus.hidden)
                    PopupMenuItem(
                      value: 'show',
                      child: Text(AppStrings.showReel.tr(context)),
                    ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(AppStrings.deleteReel.tr(context)),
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
              _Metric(
                icon: Icons.visibility_outlined,
                value: reel.views,
                label: AppStrings.reelViews,
              ),
              SizedBox(width: 14.w),
              _Metric(
                icon: Icons.favorite_border_rounded,
                value: reel.likes,
                label: AppStrings.reelLikes,
              ),
              SizedBox(width: 14.w),
              _Metric(
                icon: Icons.bookmark_border_rounded,
                value: reel.saves,
                label: AppStrings.reelSaves,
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
              AppStrings.deleteReel.tr(context),
              style: const TextStyle(color: Colors.white),
            ),
            content: Text(
              AppStrings.deleteReelConfirmation.tr(context),
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(AppStrings.cancel.tr(context)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(AppStrings.delete.tr(context)),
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
    final result = await showDialog<_ReelEditValues>(
      context: context,
      builder: (_) =>
          _ReelEditDialog(reel: reel, hasVehicleDetails: hasVehicleDetails),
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
    AppStrings.newCars,
    AppStrings.usedCars,
    AppStrings.carRental,
  ].contains(reel.topic);

  String _vehicleSummary(BuildContext context, DemoReel reel) => [
    reel.vehicleBrand,
    reel.vehicleModel,
    reel.vehicleYear,
    reel.mileage,
    reel.generation,
    if (reel.topic == AppStrings.usedCars && reel.price.isNotEmpty)
      '${AppStrings.price.tr(context)} ${reel.price}',
  ].where((part) => part.trim().isNotEmpty).join(' · ');
}

class _ReelEditValues {
  const _ReelEditValues({
    required this.title,
    required this.caption,
    required this.vehicleBrand,
    required this.vehicleModel,
    required this.vehicleYear,
    required this.mileage,
    required this.generation,
    required this.price,
  });

  final String title;
  final String caption;
  final String? vehicleBrand;
  final String? vehicleModel;
  final String? vehicleYear;
  final String? mileage;
  final String? generation;
  final String? price;
}

class _ReelEditDialog extends StatefulWidget {
  const _ReelEditDialog({required this.reel, required this.hasVehicleDetails});

  final DemoReel reel;
  final bool hasVehicleDetails;

  @override
  State<_ReelEditDialog> createState() => _ReelEditDialogState();
}

class _ReelEditDialogState extends State<_ReelEditDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _captionController;
  late final TextEditingController _vehicleBrandController;
  late final TextEditingController _vehicleModelController;
  late final TextEditingController _vehicleYearController;
  late final TextEditingController _mileageController;
  late final TextEditingController _generationController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    final reel = widget.reel;
    _titleController = TextEditingController(text: reel.title);
    _captionController = TextEditingController(text: reel.caption);
    _vehicleBrandController = TextEditingController(text: reel.vehicleBrand);
    _vehicleModelController = TextEditingController(text: reel.vehicleModel);
    _vehicleYearController = TextEditingController(text: reel.vehicleYear);
    _mileageController = TextEditingController(text: reel.mileage);
    _generationController = TextEditingController(text: reel.generation);
    _priceController = TextEditingController(text: reel.price);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _captionController.dispose();
    _vehicleBrandController.dispose();
    _vehicleModelController.dispose();
    _vehicleYearController.dispose();
    _mileageController.dispose();
    _generationController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    Key? key,
    bool numeric = false,
  }) => Padding(
    padding: EdgeInsets.only(top: 8.h),
    child: TextField(
      key: key,
      controller: controller,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(labelText: label.tr(context)),
    ),
  );

  void _save() {
    Navigator.pop(
      context,
      _ReelEditValues(
        title: _titleController.text,
        caption: _captionController.text,
        vehicleBrand: widget.hasVehicleDetails
            ? _vehicleBrandController.text
            : null,
        vehicleModel: widget.hasVehicleDetails
            ? _vehicleModelController.text
            : null,
        vehicleYear: widget.hasVehicleDetails
            ? _vehicleYearController.text
            : null,
        mileage: widget.hasVehicleDetails ? _mileageController.text : null,
        generation: widget.hasVehicleDetails
            ? _generationController.text
            : null,
        price: widget.hasVehicleDetails ? _priceController.text : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reel = widget.reel;
    return AlertDialog(
      backgroundColor: const Color(0xFF14171E),
      title: Text(
        AppStrings.editReel.tr(context),
        style: const TextStyle(color: Colors.white),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(_titleController, AppStrings.name),
              _field(_captionController, AppStrings.description),
              if (widget.hasVehicleDetails) ...[
                SizedBox(height: 10.h),
                _field(
                  _vehicleBrandController,
                  AppStrings.brand,
                  key: const ValueKey('edit-reel-vehicle-brand'),
                ),
                _field(
                  _vehicleModelController,
                  AppStrings.model,
                  key: const ValueKey('edit-reel-vehicle-model'),
                ),
                _field(
                  _vehicleYearController,
                  AppStrings.year,
                  key: const ValueKey('edit-reel-vehicle-year'),
                  numeric: true,
                ),
                _field(
                  _mileageController,
                  AppStrings.mileage,
                  key: const ValueKey('edit-reel-mileage'),
                ),
                _field(
                  _generationController,
                  AppStrings.selectGeneration,
                  key: const ValueKey('edit-reel-generation'),
                ),
                if (reel.topic == AppStrings.usedCars)
                  _field(
                    _priceController,
                    AppStrings.price,
                    key: const ValueKey('edit-reel-price'),
                    numeric: true,
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel.tr(context)),
        ),
        TextButton(
          onPressed: _save,
          child: Text(AppStrings.saveBtnLabel.tr(context)),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value, required this.label});

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${label.tr(context)} $value',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white54, size: 14.sp),
        SizedBox(width: 4.w),
        Text(
          '$value',
          style: TextStyle(color: Colors.white70, fontSize: 11.sp),
        ),
      ],
    ),
  );
}

class _DemoNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(Icons.science_outlined, color: AppColors.roadikYellow, size: 15.sp),
      SizedBox(width: 6.w),
      Text(
        AppStrings.demoDataNotice.tr(context),
        style: TextStyle(color: Colors.white54, fontSize: 11.sp),
      ),
    ],
  );
}

class _EmptyReels extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 48.h),
    child: Column(
      children: [
        Icon(Icons.video_library_outlined, size: 34.sp, color: Colors.white38),
        SizedBox(height: 10.h),
        Text(
          AppStrings.noReelsForFilter.tr(context),
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    ),
  );
}
