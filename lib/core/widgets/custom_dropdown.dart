import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';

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
  })  : dropdownItems = roadikItems ??
            _convertDropdownMenuItems(items ?? <DropdownMenuItem<T>>[]),
        super(
          initialValue: value,
          builder: (FormFieldState<T> field) {
            final _CustomDropdownState<T> state =
                field as _CustomDropdownState<T>;
            return state._buildDropdown(state.context);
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
  FormFieldState<T> createState() => _CustomDropdownState<T>();
}

/// Convenience alias for [CustomDropdown]
typedef RoadikDropdown<T> = CustomDropdown<T>;

class _CustomDropdownState<T> extends FormFieldState<T> {
  bool _isOpen = false;

  @override
  CustomDropdown<T> get widget => super.widget as CustomDropdown<T>;

  RoadikDropdownItem<T>? get _selectedItem {
    final curVal = value;
    if (curVal == null) return null;
    try {
      return widget.dropdownItems.firstWhere(
        (item) => item.value == curVal,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _openSheet() async {
    if (!widget.enabled) return;

    setState(() => _isOpen = true);
    FocusScope.of(context).unfocus();

    final result = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (sheetContext) => _RoadikDropdownSheet<T>(
        title: widget.sheetTitle ?? widget.label ?? widget.hint ?? 'اختر',
        items: widget.dropdownItems,
        selectedValue: value,
        isSearchable:
            widget.isSearchable ?? (widget.dropdownItems.length > 6),
        searchHint: widget.searchHint,
        maxHeightRatio: widget.sheetMaxHeightRatio ?? 0.68,
      ),
    );

    if (mounted) {
      setState(() => _isOpen = false);
    }

    if (result != null) {
      if (result != value) {
        didChange(result);
        widget.onChanged?.call(result);
      }
    }
  }

  Widget _buildDropdown(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _selectedItem;

    final defaultBg =
        isDark ? const Color(0xFF1B202B) : const Color(0xFFF9FAFB);
    final defaultBorder =
        isDark ? const Color(0xFF2B3344) : const Color(0xFFE5E7EB);
    final activeBorder =
        isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final errorBorder = Theme.of(context).colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null && widget.label!.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 6.h, left: 4.w, right: 4.w),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label!,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? const Color(0xFFE4E4E7)
                        : const Color(0xFF27272A),
                  ),
                ),
                if (widget.isRequired)
                  Text(
                    ' *',
                    style: TextStyle(
                      color: AppColors.roadikRed,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                    ),
                  ),
              ],
            ),
          ),
        ],
        InkWell(
          onTap: widget.enabled ? _openSheet : null,
          borderRadius: widget.borderRadius ?? BorderRadius.circular(12.r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: widget.contentPadding ??
                EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
            decoration: BoxDecoration(
              color: widget.enabled
                  ? (widget.fillColor ?? defaultBg)
                  : (isDark
                      ? const Color(0xFF151820)
                      : const Color(0xFFF1F5F9)),
              borderRadius: widget.borderRadius ?? BorderRadius.circular(12.r),
              border: Border.all(
                color: hasError
                    ? errorBorder
                    : (_isOpen
                        ? activeBorder
                        : (widget.borderColor ?? defaultBorder)),
                width: (_isOpen || hasError) ? 1.5 : 1.0,
              ),
              boxShadow: _isOpen
                  ? [
                      BoxShadow(
                        color:
                            activeBorder.withValues(alpha: isDark ? 0.2 : 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                if (widget.prefixIcon != null) ...[
                  Icon(
                    widget.prefixIcon,
                    size: 20.sp,
                    color: _isOpen
                        ? activeBorder
                        : (isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B)),
                  ),
                  SizedBox(width: 10.w),
                ] else if (widget.prefix != null) ...[
                  widget.prefix!,
                  SizedBox(width: 10.w),
                ],
                Expanded(
                  child: selected != null
                      ? (selected.child ??
                          Text(
                            selected.label,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ))
                      : Text(
                          widget.hint ?? '',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w400,
                            color: isDark
                                ? const Color(0xFF64748B)
                                : const Color(0xFF94A3B8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
                if (widget.allowClear && value != null && widget.enabled) ...[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      didChange(null);
                      widget.onChanged?.call(null);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18.sp,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
                AnimatedRotation(
                  turns: _isOpen ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 22.sp,
                    color: _isOpen
                        ? activeBorder
                        : (isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B)),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasError && errorText != null) ...[
          Padding(
            padding: EdgeInsets.only(top: 5.h, right: 6.w, left: 6.w),
            child: Text(
              errorText!,
              style: TextStyle(
                color: errorBorder,
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _RoadikDropdownSheet<T> extends StatefulWidget {
  final String title;
  final List<RoadikDropdownItem<T>> items;
  final T? selectedValue;
  final bool isSearchable;
  final String? searchHint;
  final double maxHeightRatio;

  const _RoadikDropdownSheet({
    required this.title,
    required this.items,
    this.selectedValue,
    required this.isSearchable,
    this.searchHint,
    required this.maxHeightRatio,
  });

  @override
  State<_RoadikDropdownSheet<T>> createState() =>
      _RoadikDropdownSheetState<T>();
}

class _RoadikDropdownSheetState<T> extends State<_RoadikDropdownSheet<T>> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RoadikDropdownItem<T>> get _filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return widget.items;
    return widget.items.where((item) {
      final label = item.label.toLowerCase();
      final subtitle = (item.subtitle ?? '').toLowerCase();
      return label.contains(query) || subtitle.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1B202B) : Colors.white;
    final searchBg =
        isDark ? const Color(0xFF131720) : const Color(0xFFF4F4F5);
    final borderColor =
        isDark ? const Color(0xFF2B3344) : const Color(0xFFE4E4E7);
    final primaryColor =
        isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final filtered = _filteredItems;

    return Container(
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.of(context).size.height * widget.maxHeightRatio,
      ),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        border: Border(
          top: BorderSide(color: borderColor, width: 1),
          left: BorderSide(color: borderColor, width: 1),
          right: BorderSide(color: borderColor, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.15),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Center(
              child: Container(
                margin: EdgeInsets.only(top: 10.h, bottom: 8.h),
                width: 44.w,
                height: 4.5.h,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF333D52)
                      : const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ),

            // Header (Title & Close Button)
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 4.h, 14.w, 10.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20.r),
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF262D3D)
                            : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18.sp,
                        color: textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar (if searchable)
            if (widget.isSearchable) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                child: Container(
                  height: 42.h,
                  decoration: BoxDecoration(
                    color: searchBg,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.searchHint ?? 'بحث...',
                      hintStyle: TextStyle(
                        fontSize: 12.5.sp,
                        color: textSecondary,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 19.sp,
                        color: textSecondary,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear_rounded,
                                size: 17.sp,
                                color: textSecondary,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6.h),
            ],

            Divider(height: 1, thickness: 0.8, color: borderColor),

            // Items List
            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 36.h, horizontal: 20.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 40.sp,
                            color: textSecondary.withValues(alpha: 0.6),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            'لا توجد نتائج مطابقة',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.w, vertical: 6.h),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        thickness: 0.5,
                        color: isDark
                            ? const Color(0xFF242A38)
                            : const Color(0xFFF1F5F9),
                      ),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final isSelected =
                            item.value == widget.selectedValue;

                        return InkWell(
                          onTap: item.enabled
                              ? () => Navigator.of(context).pop(item.value)
                              : null,
                          borderRadius: BorderRadius.circular(10.r),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: EdgeInsets.symmetric(
                                horizontal: 14.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primaryColor.withValues(
                                      alpha: isDark ? 0.14 : 0.08)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Row(
                              children: [
                                if (item.icon != null) ...[
                                  item.icon!,
                                  SizedBox(width: 10.w),
                                ],
                                Expanded(
                                  child: item.child ??
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            item.label,
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? primaryColor
                                                  : textPrimary,
                                            ),
                                          ),
                                          if (item.subtitle != null &&
                                              item.subtitle!.isNotEmpty) ...[
                                            SizedBox(height: 2.h),
                                            Text(
                                              item.subtitle!,
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: textSecondary,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 20.sp,
                                    color: primaryColor,
                                  )
                                else
                                  Icon(
                                    Icons.circle_outlined,
                                    size: 18.sp,
                                    color: textSecondary
                                        .withValues(alpha: 0.3),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
