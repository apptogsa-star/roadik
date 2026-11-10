import 'package:roadik/core/theme/app_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomDropdown<T> extends StatelessWidget {
  final String? label;
  final String? hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final IconData? prefixIcon;
  final bool isRequired;

  const CustomDropdown({
    super.key,
    this.label,
    this.hint,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.prefixIcon,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    // Safety check: ensure value exists in items
    final T? effectiveValue = items.any((item) => item.value == value) ? value : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0, left: 4.0, right: 4.0),
            child: Text(
              textAlign: TextAlign.start,
              label! + (isRequired ? ' *' : ''),
              style: context.text.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 13.sp,
                color: context.colors.onSurface.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
        DropdownButtonFormField<T>(
          initialValue: effectiveValue,
          items: items,
          onChanged: onChanged,
          validator: validator,

          style: context.text.bodyMedium?.copyWith(
            fontSize: 13.sp,
            color: context.colors.onSurface,
            fontWeight: FontWeight.w500,

          ),
          elevation: 4,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: context.colors.primary,
            size: 22.r,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: context.text.labelMedium?.copyWith(
              fontSize: 12.sp,
              color: Theme.of(context).hintColor.withValues(alpha: 0.6),
            ),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: context.colors.primary, size: 22)
                : null,
            filled: true,
            fillColor: context.colors.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Theme.of(context).dividerColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Theme.of(context).dividerColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.colors.primary, width: 1.2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.colors.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.colors.error, width: 1.2),
            ),
          ),
          isExpanded: true,
          borderRadius: BorderRadius.circular(12),
          dropdownColor: context.colors.surface,
          menuMaxHeight: 350,
        ),
      ],
    );
  }
}
