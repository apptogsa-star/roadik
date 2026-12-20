import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/map_filter_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';

class MapLocationButton extends StatelessWidget {
  const MapLocationButton({
    super.key,
    required this.isCentered,
    required this.isLoading,
    required this.onPressed,
  });

  final bool isCentered;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final size = 44.r < 44 ? 44.0 : 44.r;
    final active = isCentered && !isLoading;
    final label =
        (isLoading
                ? MapFilterStrings.locating
                : isCentered
                ? MapFilterStrings.centeredOnYou
                : MapFilterStrings.centerOnYou)
            .tr(context);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      enabled: !isLoading,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isLoading ? null : onPressed,
            borderRadius: BorderRadius.circular(12.r),
            child: SizedBox(
              width: size,
              height: size,
              child: Center(
                child: Ink(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    color: active ? AppColors.roadikRed : colors.surface,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: active ? AppColors.roadikRed : colors.border,
                    ),
                  ),
                  child: Center(
                    child: isLoading
                        ? SizedBox(
                            width: 18.r,
                            height: 18.r,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed,
                            ),
                          )
                        : Icon(
                            active
                                ? Icons.my_location_rounded
                                : Icons.location_searching_rounded,
                            size: 19.r,
                            color: active ? Colors.white : colors.iconPrimary,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
