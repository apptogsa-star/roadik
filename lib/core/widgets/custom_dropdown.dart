import 'package:flutter/material.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'custom_dropdown_field.dart';

/// Item model for [RoadikDropdown] and [CustomDropdown]
class RoadikDropdownItem<T> {
  final T value;
  final String label;
  final Widget? child;
  final Widget? icon;
  final String? subtitle;
  final bool enabled;

  const RoadikDropdownItem({
    required this.value,
    required this.label,
    this.child,
    this.icon,
    this.subtitle,
    this.enabled = true,
  });

  /// Factory helper from value and label
  factory RoadikDropdownItem.fromValue(T value, [String? label]) {
    return RoadikDropdownItem<T>(
      value: value,
      label: label ?? value.toString(),
    );
  }
}

/// A modern, elegant Roadik Custom Dropdown that replaces Flutter's default
/// rigid square fullscreen DropdownButton with a sleek, responsive bottom-sheet picker.
class CustomDropdown<T> extends FormField<T> {
  final String? label;
  final String? hint;
  final List<RoadikDropdownItem<T>> dropdownItems;
  final ValueChanged<T?>? onChanged;
  final Widget? prefix;
  final IconData? prefixIcon;
  final bool isRequired;
  final bool? isSearchable;
  final String? searchHint;
  final String? sheetTitle;
  final Color? fillColor;
  final Color? borderColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final bool allowClear;
  final double? sheetMaxHeightRatio;

  CustomDropdown({
    super.key,
    this.label,
    this.hint,
    T? value,
    List<RoadikDropdownItem<T>>? roadikItems,
    List<DropdownMenuItem<T>>? items,
    this.onChanged,
    super.validator,
    super.autovalidateMode,
    this.prefix,
    this.prefixIcon,
    this.isRequired = false,
    this.isSearchable,
    this.searchHint,
    this.sheetTitle,
    this.fillColor,
    this.borderColor,
    this.borderRadius,
    this.contentPadding,
    this.allowClear = false,
    this.sheetMaxHeightRatio,
    super.enabled = true,
  }) : dropdownItems =
           roadikItems ??
           _convertDropdownMenuItems(items ?? <DropdownMenuItem<T>>[]),
       super(
         initialValue: value,
         builder: (FormFieldState<T> field) {
           final CustomDropdownState<T> state = field as CustomDropdownState<T>;
           return state.buildDropdown(state.context);
         },
       );

  static List<RoadikDropdownItem<T>> _convertDropdownMenuItems<T>(
    List<DropdownMenuItem<T>> items,
  ) {
    return items.map((item) {
      String label = '';
      if (item.child is Text) {
        label = (item.child as Text).data ?? '';
      } else {
        label = item.value?.toString() ?? '';
      }
      return RoadikDropdownItem<T>(
        value: item.value as T,
        label: label,
        child: item.child,
        enabled: item.enabled,
      );
    }).toList();
  }

  @override
  FormFieldState<T> createState() => CustomDropdownState<T>();
}

/// Convenience alias for [CustomDropdown]
typedef RoadikDropdown<T> = CustomDropdown<T>;
