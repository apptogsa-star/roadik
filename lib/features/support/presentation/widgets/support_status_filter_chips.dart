import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class SupportStatusFilterChips extends StatelessWidget {
  const SupportStatusFilterChips({
    super.key,
    required this.selectedStatus,
    required this.isDark,
    required this.onSelected,
  });

  final String selectedStatus;
  final bool isDark;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final statuses = [
      {'key': '', 'label': AppStringsCatalog10.allStatuses.tr(context)},
      {'key': 'open', 'label': AppStringsCatalog10.statusOpen.tr(context)},
      {
        'key': 'awaiting_admin',
        'label': AppStringsCatalog10.statusAwaitingAdmin.tr(context),
      },
      {
        'key': 'awaiting_user',
        'label': AppStringsCatalog10.statusAwaitingUser.tr(context),
      },
      {
        'key': 'resolved',
        'label': AppStringsCatalog10.statusResolved.tr(context),
      },
      {'key': 'closed', 'label': AppStringsCatalog10.statusClosed.tr(context)},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: statuses.map((item) {
          final isSelected = selectedStatus == item['key'];
          final activeCol = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
          final activeFg = isDark ? const Color(0xFF18181B) : Colors.white;
          return Padding(
            padding: EdgeInsets.only(left: 6.w),
            child: ChoiceChip(
              label: Text(
                item['label']!,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? activeFg
                      : (isDark ? Colors.white70 : Colors.black87),
                ),
              ),
              selected: isSelected,
              selectedColor: activeCol,
              backgroundColor: isDark
                  ? const Color(0xFF1E2129)
                  : const Color(0xFFF1F5F9),
              side: BorderSide(
                color: isSelected
                    ? activeCol
                    : (isDark
                          ? const Color(0xFF2A2E39)
                          : const Color(0xFFE2E8F0)),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              onSelected: (selected) {
                if (selected) onSelected(item['key']!);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}
