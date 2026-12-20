import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'custom_dropdown.dart';

/// Typed wrapper around [CustomDropdown] for lists of model objects.
///
/// The picker is the same bottom-sheet used everywhere else in the app; this
/// widget only maps objects to stable string keys and back.
class RoadikObjectDropdown<T extends Object> extends StatelessWidget {
  const RoadikObjectDropdown({
    required this.items,
    required this.value,
    required this.keyOf,
    required this.labelOf,
    required this.hint,
    required this.onChanged,
    this.enabled = true,
    this.allowClear = false,
    this.iconOf,
    this.fillColor,
    this.borderColor,
    super.key,
  });

  final List<T> items;
  final T? value;
  final String Function(T item) keyOf;
  final String Function(T item) labelOf;
  final String hint;
  final ValueChanged<T?> onChanged;
  final bool enabled;
  final bool allowClear;
  final Widget? Function(T item)? iconOf;
  final Color? fillColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final byKey = <String, T>{};
    for (final item in items) {
      byKey.putIfAbsent(keyOf(item), () => item);
    }
    final selectedKey = value == null ? null : keyOf(value as T);
    return CustomDropdown<String>(
      enabled: enabled && byKey.isNotEmpty,
      value: byKey.containsKey(selectedKey) ? selectedKey : null,
      hint: hint,
      sheetTitle: hint,
      fillColor: fillColor,
      borderColor: borderColor,
      allowClear: allowClear,
      borderRadius: BorderRadius.circular(12.r),
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      isSearchable: byKey.length > 6,
      roadikItems: [
        for (final entry in byKey.entries)
          RoadikDropdownItem<String>(
            value: entry.key,
            label: labelOf(entry.value),
            icon: iconOf?.call(entry.value),
          ),
      ],
      onChanged: (key) => onChanged(key == null ? null : byKey[key]),
    );
  }
}
