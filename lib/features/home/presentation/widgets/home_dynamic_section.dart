import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/home/presentation/utils/home_section_display_mode.dart';
import 'package:roadik/features/home/presentation/widgets/home_dynamic_section_content.dart';

class HomeDynamicSection extends StatelessWidget {
  final HomeSection section;
  final HomeLayoutContract? contract;

  const HomeDynamicSection({super.key, required this.section, this.contract});

  @override
  Widget build(BuildContext context) {
    final mode = HomeSectionDisplayMode.forSection(
      section.type,
      section.effectiveDisplayMode(contract),
    );
    final content = HomeDynamicSectionContent(section: section, mode: mode);
    if (content.isEmptyContent) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          content,
          SizedBox(height: 6.h),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20.w),
            height: 0.8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  isDark
                      ? AppColors.borderDark.withValues(alpha: 0.45)
                      : Colors.grey.withValues(alpha: 0.18),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
