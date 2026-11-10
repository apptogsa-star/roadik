import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/features/checkout/domain/entities/checkout_entities.dart';
import 'package:roadik/features/checkout/presentation/cubit/checkout_state.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_action_chip.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_delivery_mode_button.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CheckoutDeliverySection extends StatelessWidget {
  final CheckoutState state;
  final bool useMapDelivery;
  final String? selectedMapAddress;
  final TextEditingController addressController;
  final TextEditingController notesController;
  final VoidCallback onSwitchToManual;
  final VoidCallback onSwitchToMap;
  final ValueChanged<int> onCityChanged;
  final ValueChanged<int?> onAreaChanged;
  final VoidCallback onUseCurrentLocation;
  final VoidCallback onOpenLocationPicker;

  const CheckoutDeliverySection({
    super.key,
    required this.state,
    required this.useMapDelivery,
    required this.selectedMapAddress,
    required this.addressController,
    required this.notesController,
    required this.onSwitchToManual,
    required this.onSwitchToMap,
    required this.onCityChanged,
    required this.onAreaChanged,
    required this.onUseCurrentLocation,
    required this.onOpenLocationPicker,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fillColor = theme.dividerColor.withValues(alpha: 0.05);
    final hasAreas = state.areas != null && state.areas!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.selectLocation.tr(context),
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.hintColor,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: CheckoutDeliveryModeButton(
                title: AppStrings.manualLocationEntry.tr(context),
                icon: Icons.edit_location_alt_outlined,
                selected: !useMapDelivery,
                onTap: onSwitchToManual,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: CheckoutDeliveryModeButton(
                title: AppStrings.fromMap.tr(context),
                icon: Icons.map_outlined,
                selected: useMapDelivery,
                onTap: onSwitchToMap,
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        if (!useMapDelivery) ...[
          CustomDropdown<int>(
            label: AppStrings.city.tr(context),
            value: state.selectedCityId,
            items: (state.checkoutContext?.cities ?? const <CityEntity>[])
                .map(
                  (city) => DropdownMenuItem<int>(
                    value: city.id,
                    child: Text(city.name ?? ''),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                onCityChanged(value);
              }
            },
          ),
          if (hasAreas) ...[
            SizedBox(height: 16.h),
            CustomDropdown<int>(
              label: AppStrings.area.tr(context),
              value: state.selectedAreaId,
              items: (state.areas ?? const <AreaEntity>[])
                  .map(
                    (area) => DropdownMenuItem<int>(
                      value: area.id,
                      child: Text(area.name ?? ''),
                    ),
                  )
                  .toList(),
              onChanged: onAreaChanged,
            ),
            if (state.selectedAreaId == null) ...[
              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  AppStrings.selectAreaFirst.tr(context),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.orange.shade800,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            SizedBox(height: 16.h),
          ],
          CheckoutTextField(
            controller: addressController,
            label: AppStrings.addressDetails.tr(context),
            hintText: AppStrings.addressHint.tr(context),
            fillColor: fillColor,
            errorText: state.validationErrors?['address']?.first,
            prefixIcon: Icon(Icons.home_outlined, size: 18.r),
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            validator: (value) {
              if (!useMapDelivery && (value == null || value.trim().isEmpty)) {
                return AppStrings.requiredField.tr(context);
              }
              return null;
            },
          ),
          SizedBox(height: 10.h),
          CheckoutActionChip(
            icon: Icons.my_location,
            label: state.isLocationLoading
                ? AppStrings.determiningLocation.tr(context)
                : AppStrings.useCurrentLocation.tr(context),
            onTap: state.isLocationLoading ? null : onUseCurrentLocation,
          ),
        ] else ...[
          GestureDetector(
            onTap: onOpenLocationPicker,
            child: Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.map_outlined, size: 20.r, color: AppColors.primary),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedMapAddress ?? AppStrings.selectLocation.tr(context),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: selectedMapAddress == null ? theme.hintColor : theme.colorScheme.onSurface,
                            fontWeight: selectedMapAddress == null ? FontWeight.w500 : FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (selectedMapAddress == null)
                          Text(
                            AppStrings.locationDetermined.tr(context),
                            style: theme.textTheme.labelSmall?.copyWith(fontSize: 10.sp),
                          ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 14.r, color: theme.hintColor),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              CheckoutActionChip(
                icon: Icons.my_location,
                label: state.isLocationLoading
                    ? AppStrings.determiningLocation.tr(context)
                    : AppStrings.myLocation.tr(context),
                onTap: state.isLocationLoading ? null : onUseCurrentLocation,
              ),
              SizedBox(width: 8.w),
              CheckoutActionChip(
                icon: Icons.refresh,
                label: AppStrings.selectLocation.tr(context),
                onTap: onOpenLocationPicker,
              ),
            ],
          ),
        ],
        SizedBox(height: 16.h),
        CheckoutTextField(
          controller: notesController,
          label: AppStrings.deliveryNotes.tr(context),
          hintText: AppStrings.deliveryNotesHint.tr(context),
          fillColor: fillColor,
        ),
      ],
    );
  }
}
