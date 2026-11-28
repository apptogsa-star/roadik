import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/merchant_flow/business_write/business_write_api.dart';

class BusinessBranchCard extends StatelessWidget {
  const BusinessBranchCard({
    super.key,
    required this.branch,
    required this.isDark,
    required this.showDelete,
    required this.onEdit,
    required this.onDelete,
  });

  final BusinessBranch branch;
  final bool isDark;
  final bool showDelete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: branch.isPrimary
              ? const Color(0xFF10B981).withValues(alpha: 0.4)
              : (isDark
                    ? const Color(0xFF262C3A)
                    : Colors.grey.withValues(alpha: 0.18)),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color:
                        (branch.isPrimary
                                ? const Color(0xFF10B981)
                                : AppColors.roadikYellow)
                            .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Center(
                    child: Icon(
                      branch.isPrimary
                          ? Icons.star_rounded
                          : Icons.storefront_rounded,
                      color: branch.isPrimary
                          ? const Color(0xFF10B981)
                          : AppColors.roadikYellow,
                      size: 20.sp,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        branch.name,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (branch.isPrimary) ...[
                        SizedBox(height: 3.h),
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: const Color(0xFF10B981),
                              size: 13.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              AppStringsCatalog08.primaryBranch.tr(context),
                              style: TextStyle(
                                color: const Color(0xFF10B981),
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (showDelete)
                  IconButton(
                    tooltip: AppStringsCatalog08.deleteBranch.tr(context),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red.shade400,
                      size: 20.sp,
                    ),
                    onPressed: onDelete,
                  ),
              ],
            ),

            // Details: Address, Phone
            if ((branch.fields['address'] != null &&
                    branch.fields['address'].toString().trim().isNotEmpty) ||
                (branch.fields['phone'] != null &&
                    branch.fields['phone'].toString().trim().isNotEmpty)) ...[
              Divider(
                height: 20.h,
                color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade200,
              ),
            ],

            if (branch.fields['address'] != null &&
                branch.fields['address'].toString().trim().isNotEmpty) ...[
              Row(
                children: [
                  Icon(
                    Icons.pin_drop_outlined,
                    color: isDark ? Colors.white38 : Colors.black38,
                    size: 15.sp,
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      branch.fields['address'].toString(),
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black87,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
            ],

            if (branch.fields['phone'] != null &&
                branch.fields['phone'].toString().trim().isNotEmpty) ...[
              Row(
                children: [
                  Icon(
                    Icons.phone_outlined,
                    color: isDark ? Colors.white38 : Colors.black38,
                    size: 15.sp,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    branch.fields['phone'].toString(),
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black87,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
            ],

            SizedBox(height: 6.h),

            // Action row
            Row(
              children: [
                const Spacer(),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF2E3547)
                          : Colors.grey.shade300,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: Text(
                    AppStringsCatalog08.editBranch.tr(context),
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  onPressed: onEdit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
