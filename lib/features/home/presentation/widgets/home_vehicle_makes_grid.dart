import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/home_vehicle_make_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import '../../domain/entities/home_vehicle_make.dart';
import 'home_vehicle_make_card.dart';

class HomeVehicleMakesGrid extends StatelessWidget {
  const HomeVehicleMakesGrid({super.key, required this.items});
  final List<RoadikDropdownItem<HomeVehicleMake>> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
        child: Text(
          HomeVehicleMakeStrings.empty.tr(context),
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.of(context).textSecondary),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaledText = MediaQuery.textScalerOf(context).scale(12.sp);
        final columns = constraints.maxWidth < 280 || scaledText > 18 ? 2 : 3;
        return GridView.builder(
          key: const Key('home-all-makes-grid'),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10.w,
            mainAxisSpacing: 10.h,
            mainAxisExtent: 108.r + (scaledText - 12.sp).clamp(0, 40) * 2,
          ),
          itemCount: items.length,
          itemBuilder: (_, index) => HomeVehicleMakeCard(
            key: ValueKey('home-make-${items[index].value.slug}'),
            make: items[index].value,
            maxLines: 2,
            onTap: () => Navigator.of(context).pop(items[index].value),
          ),
        );
      },
    );
  }
}
