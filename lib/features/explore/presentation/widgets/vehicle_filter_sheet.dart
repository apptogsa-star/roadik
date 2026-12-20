import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/explore/domain/vehicle_filter_selection.dart';
import '../controllers/vehicle_filter_controller.dart';
import 'vehicle_filter_fields.dart';

class VehicleFilterSheet extends StatelessWidget {
  const VehicleFilterSheet({required this.controller, super.key});

  final VehicleFilterController controller;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final accent = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => SafeArea(
        top: false,
        child: Container(
          height: MediaQuery.sizeOf(context).height * 0.7,
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 18.h),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  Icon(
                    Icons.directions_car_filled_rounded,
                    color: accent,
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      AppStringsCatalog03.filterVehicles.tr(context),
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: c.textSecondary),
                  ),
                ],
              ),
              Text(
                AppStringsCatalog03.vehicleFilterHint.tr(context),
                style: TextStyle(color: c.textSecondary, fontSize: 11.5.sp),
              ),
              SizedBox(height: 14.h),
              Expanded(
                child: SingleChildScrollView(
                  child: VehicleFilterFields(controller: controller),
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: c.isDark ? Colors.black : Colors.white,
                      ),
                      onPressed: () =>
                          Navigator.pop(context, controller.selection),
                      child: Text(AppStringsCatalog06.applyFilters.tr(context)),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  OutlinedButton(
                    onPressed: () =>
                        Navigator.pop(context, const VehicleFilterSelection()),
                    child: Text(AppStringsCatalog06.reset.tr(context)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
