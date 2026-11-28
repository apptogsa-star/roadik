import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import '../../../../../../core/widgets/custom_container.dart';
import '../../../../data/models/product_details_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ProductVariantSelector
// Shows dynamic choice chips for each variant attribute (e.g. نوع التقطيع).
// ─────────────────────────────────────────────────────────────────────────────
class ProductVariantSelector extends StatelessWidget {
  final List<VariantAttribute> attributes;
  final Map<int, int> selectedAttributes; // attribute_id -> value_id
  final Function(int attributeId, int valueId) onAttributeSelected;

  const ProductVariantSelector({
    super.key,
    required this.attributes,
    required this.selectedAttributes,
    required this.onAttributeSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (attributes.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: attributes.map((attr) {
        final selectedValueId = selectedAttributes[attr.id];

        return Padding(
          padding: EdgeInsets.only(bottom: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                attr.name,
                style: context.text.titleSmall,
              ),
              AppSizes.h(6),
              Wrap(
                spacing: 10.w,
                runSpacing: 10.h,
                children: attr.values.map((val) {
                  final isSelected = val.id == selectedValueId;
                  return GestureDetector(
                    onTap: () => onAttributeSelected(attr.id, val.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: isSelected ? theme.primaryColor : theme.cardColor,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected ? theme.primaryColor : theme.dividerColor,
                          width: 1.1,
                        ),

                      ),
                      child: Text(
                        val.label,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w600,
                          color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ProductQuantitySelector
// Supports integer quantities (simple/variable) and fractional quantities (measurable).
// Also generates a "Quick-Select Grid" for measurable products.
// ─────────────────────────────────────────────────────────────────────────────
class ProductQuantitySelector extends StatelessWidget {
  final ProductDetails product;
  final double quantity;
  final Function(double) onQuantityChanged;

  const ProductQuantitySelector({
    super.key,
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMeasurable = product.type == 'measurable' && product.measurableQuantity != null;
    final measurable = product.measurableQuantity;
    
    final step = isMeasurable ? measurable!.quantityStep : 1.0;
    final minQty = isMeasurable ? measurable!.minOrderQty : 1.0;
    final maxQty = isMeasurable ? measurable!.maxOrderQty : 100.0;
    final sellingUnit = isMeasurable ? measurable!.sellingUnit : '';
    final isFractional = step < 1.0;

    // Generate Quick-Select Weights (e.g. 1kg, 1.5kg, 2kg, 2.5kg, 3kg)
    List<double> quickWeights = [];
    if (isMeasurable) {
      double current = minQty;
      int maxButtons = 6;
      while (current <= maxQty && quickWeights.length < maxButtons) {
        quickWeights.add(current);
        current += step;
      }
    }

    String displayQty = quantity.toStringAsFixed(isFractional ? 1 : 0);
    if (displayQty.endsWith('.0')) {
      displayQty = displayQty.substring(0, displayQty.length - 2);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isMeasurable ? AppStringsCatalog06.requiredWeight.tr(context) : AppStringsCatalog06.quantityLabel.tr(context),
          style: context.text.titleSmall,
        ),
        AppSizes.h(6),
        
        // Quick Select Grid (Measurable Products)
        if (quickWeights.isNotEmpty) ...[
          Wrap(
            spacing: 8.w,
            runSpacing: 10.h,
            children: quickWeights.map((weight) {
              final isSelected = (quantity - weight).abs() < 0.001;
              String wDisplay = weight.toStringAsFixed(isFractional ? 1 : 0);
              if (wDisplay.endsWith('.0')) {
                wDisplay = wDisplay.substring(0, wDisplay.length - 2);
              }
              return GestureDetector(
                onTap: () => onQuantityChanged(weight),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: isSelected ? theme.primaryColor : theme.cardColor,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: isSelected ? theme.primaryColor : theme.dividerColor,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    '$wDisplay $sellingUnit',
                    style: context.text.labelSmall?.copyWith(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w600,
                      color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          AppSizes.h(16),
        ],

        // Stepper Control
        Row(
          children: [
            CustomContainer(
              backgroundColor: theme.cardColor,
              borderRadius: 30.r,
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _QuantityButton(
                    icon: Icons.remove,
                    onTap: () {
                      if (quantity - step >= minQty) {
                        onQuantityChanged(quantity - step);
                      }
                    },
                    isEnabled: quantity > minQty,
                  ),
                  Container(
                    constraints: BoxConstraints(minWidth: 50.w),
                    alignment: Alignment.center,
                    child: Text(
                      displayQty,
                      style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  _QuantityButton(
                    icon: Icons.add,
                    onTap: () {
                      if (quantity + step <= maxQty) {
                        onQuantityChanged(quantity + step);
                      }
                    },
                    isEnabled: quantity < maxQty,
                  ),
                ],
              ),
            ),
            if (sellingUnit.isNotEmpty && sellingUnit != 'null') ...[
              AppSizes.w(12),
              Text(
                sellingUnit,
                style: context.text.labelLarge?.copyWith(
                  color: theme.hintColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isEnabled;

  const _QuantityButton({
    required this.icon,
    required this.onTap,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: isEnabled ? theme.primaryColor.withValues(alpha: 0.1) : theme.disabledColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 20.r,
            color: isEnabled ? theme.primaryColor : theme.disabledColor,
          ),
        ),
      ),
    );
  }
}
