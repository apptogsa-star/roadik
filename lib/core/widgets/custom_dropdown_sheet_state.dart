import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'custom_dropdown.dart';
import 'custom_dropdown_sheet.dart';

class RoadikDropdownSheetState<T> extends State<RoadikDropdownSheet<T>> {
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
    final searchBg = isDark ? const Color(0xFF131720) : const Color(0xFFF4F4F5);
    final borderColor = isDark
        ? const Color(0xFF2B3344)
        : const Color(0xFFE4E4E7);
    final primaryColor = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    final filtered = _filteredItems;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * widget.maxHeightRatio,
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
                    style: TextStyle(fontSize: 13.sp, color: textPrimary),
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
                        vertical: 36.h,
                        horizontal: 20.w,
                      ),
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
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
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
                        final isSelected = item.value == widget.selectedValue;

                        return InkWell(
                          onTap: item.enabled
                              ? () => Navigator.of(context).pop(item.value)
                              : null,
                          borderRadius: BorderRadius.circular(10.r),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primaryColor.withValues(
                                      alpha: isDark ? 0.14 : 0.08,
                                    )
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
                                  child:
                                      item.child ??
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
                                    color: textSecondary.withValues(alpha: 0.3),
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
