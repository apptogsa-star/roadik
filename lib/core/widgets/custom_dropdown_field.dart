import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'custom_dropdown.dart';
import 'custom_dropdown_sheet.dart';

class CustomDropdownState<T> extends FormFieldState<T> {
  bool _isOpen = false;

  @override
  CustomDropdown<T> get widget => super.widget as CustomDropdown<T>;

  RoadikDropdownItem<T>? get _selectedItem {
    final curVal = value;
    if (curVal == null) return null;
    try {
      return widget.dropdownItems.firstWhere((item) => item.value == curVal);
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
      builder: (sheetContext) => RoadikDropdownSheet<T>(
        title: widget.sheetTitle ?? widget.label ?? widget.hint ?? 'اختر',
        items: widget.dropdownItems,
        selectedValue: value,
        isSearchable: widget.isSearchable ?? (widget.dropdownItems.length > 6),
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

  Widget buildDropdown(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _selectedItem;

    final defaultBg = isDark
        ? const Color(0xFF1B202B)
        : const Color(0xFFF9FAFB);
    final defaultBorder = isDark
        ? const Color(0xFF2B3344)
        : const Color(0xFFE5E7EB);
    final activeBorder = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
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
            padding:
                widget.contentPadding ??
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
                        color: activeBorder.withValues(
                          alpha: isDark ? 0.2 : 0.1,
                        ),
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
