import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/features/checkout/domain/entities/checkout_entities.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

class CheckoutPickupSection extends StatelessWidget {
  final List<PickupWarehouseEntity> pickupWarehouses;
  final int? selectedPickupWarehouseId;
  final TextEditingController notesController;
  final ValueChanged<int> onPickupWarehouseChanged;

  const CheckoutPickupSection({
    super.key,
    required this.pickupWarehouses,
    required this.selectedPickupWarehouseId,
    required this.notesController,
    required this.onPickupWarehouseChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fillColor = theme.dividerColor.withValues(alpha: 0.05);

    PickupWarehouseEntity? selectedWarehouse;
    for (final warehouse in pickupWarehouses) {
      if (warehouse.id == selectedPickupWarehouseId) {
        selectedWarehouse = warehouse;
        break;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomDropdown<int>(
          label: AppStrings.selectBranch.tr(context),
          value: selectedPickupWarehouseId,
          items: pickupWarehouses
              .map(
                (warehouse) => DropdownMenuItem<int>(
                  value: warehouse.id,
                  child: Text('${warehouse.name ?? ''} - ${warehouse.city ?? ''}'),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              onPickupWarehouseChanged(value);
            }
          },
        ),
        if (selectedWarehouse != null) ...[
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.storefront, color: AppColors.primary, size: 20.r),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        selectedWarehouse.name ?? '',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                if ((selectedWarehouse.city ?? '').isNotEmpty || (selectedWarehouse.address ?? '').isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.location_on_outlined, color: theme.hintColor, size: 18.r),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          '${selectedWarehouse.city ?? ''}${selectedWarehouse.city != null && selectedWarehouse.address != null ? '، ' : ''}${selectedWarehouse.address ?? ''}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.hintColor,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        if (AppBootstrapService.instance.settings.integrations.mapbox.isConfigured &&
            selectedWarehouse?.lat != null &&
            selectedWarehouse?.lng != null) ...[
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: SizedBox(
              height: 180.h,
              child: Stack(
                children: [
                  MapWidget(
                    key: ValueKey('pickup_${selectedWarehouse!.id}'),
                    cameraOptions: CameraOptions(
                      center: Point(
                        coordinates: Position(selectedWarehouse.lng!, selectedWarehouse.lat!),
                      ),
                      zoom: 14,
                    ),
                  ),
                  IgnorePointer(
                    child: Center(
                      child: Icon(Icons.location_on, color: AppColors.primary, size: 34.r),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        SizedBox(height: 16.h),
        CheckoutTextField(
          controller: notesController,
          label: AppStrings.deliveryNotes.tr(context),
          hintText: 'مثلاً: يرجى تجهيز الطلب قبل وصولي بـ 10 دقائق',
          fillColor: fillColor,
        ),
      ],
    );
  }
}
