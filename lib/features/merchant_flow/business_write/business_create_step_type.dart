import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:roadik/features/home/presentation/widgets/home_category_section_cards.dart';

import 'business_write_error_widgets.dart';
import 'business_write_models.dart';

class BusinessCreateStepType extends StatelessWidget {
  const BusinessCreateStepType({
    super.key,
    required this.groups,
    required this.flatTypes,
    required this.selectedGroupId,
    required this.selectedTypeId,
    required this.taglineController,
    required this.onSelectGroup,
    required this.onSelectType,
    required this.inputDecoration,
    this.errorText,
  });

  final List<BusinessTypeGroup> groups;
  final List<BusinessOption> flatTypes;
  final String? selectedGroupId;
  final String? selectedTypeId;
  final TextEditingController taglineController;
  final ValueChanged<BusinessTypeGroup> onSelectGroup;
  final ValueChanged<BusinessOption> onSelectType;
  final InputDecoration Function({
    required String label,
    IconData? icon,
    String? hint,
  })
  inputDecoration;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    final selectedGroup = groups.cast<BusinessTypeGroup?>().firstWhere(
      (g) => g?.id == selectedGroupId,
      orElse: () => null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isAr ? 'نوع نشاطك التجاري *' : 'Your business type *',
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
            ),
            Text(
              '1 / 4',
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Text(
          isAr
              ? 'اختر الفئة ثم نوع النشاط المناسب لك.'
              : 'Pick a category, then select your business type.',
          style: TextStyle(fontSize: 10.5.sp, color: c.textSecondary),
        ),
        SizedBox(height: 10.h),
        if (errorText != null) InlineError(errorText!),
        if (groups.isNotEmpty) ...[
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8.w,
              mainAxisSpacing: 8.h,
              childAspectRatio: 0.98,
            ),
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              final isSelected = group.id == selectedGroupId;
              final spec = HomeCategoryVisualSpec.resolve(
                slug: group.slug ?? group.id,
                name: group.name,
                index: index,
              );
              final hasRemote = HomeCategoryVisualSpec.hasUsableRemoteImage(
                group.imageUrl,
              );
              return InkWell(
                key: ValueKey('business-group-${group.id}'),
                borderRadius: BorderRadius.circular(12.r),
                onTap: () => onSelectGroup(group),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected
                          ? accent
                          : (isDark
                                ? Colors.white.withValues(alpha: 0.12)
                                : Colors.black.withValues(alpha: 0.08)),
                      width: isSelected ? 1.8 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.35 : 0.08,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.5.r),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (hasRemote)
                          CustomNetworkImage(
                            imageUrl: group.imageUrl!.trim(),
                            fit: BoxFit.cover,
                          )
                        else if (spec.fallbackAssetPath != null)
                          Image.asset(
                            spec.fallbackAssetPath!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: const Color(0xFF1A202E),
                              child: Icon(
                                spec.icon,
                                color: spec.accent,
                                size: 24.sp,
                              ),
                            ),
                          )
                        else
                          Container(
                            color: const Color(0xFF1A202E),
                            child: Icon(
                              spec.icon,
                              color: spec.accent,
                              size: 24.sp,
                            ),
                          ),
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.35),
                                  Colors.black.withValues(alpha: 0.92),
                                ],
                                stops: const [0.35, 0.65, 1.0],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                        if (isSelected)
                          PositionedDirectional(
                            top: 5.h,
                            end: 5.w,
                            child: Container(
                              width: 18.r,
                              height: 18.r,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                size: 11.5.sp,
                                color: isDark ? Colors.black : Colors.white,
                              ),
                            ),
                          ),
                        Positioned(
                          left: 5.w,
                          right: 5.w,
                          bottom: 6.h,
                          child: Text(
                            group.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isAr ? 11.sp : 10.sp,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                              shadows: const [
                                Shadow(
                                  color: Colors.black87,
                                  blurRadius: 4,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          if (selectedGroup != null && selectedGroup.children.isNotEmpty) ...[
            SizedBox(height: 14.h),
            Text(
              isAr ? 'اختر التخصص الفرعي *' : 'Business type *',
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            ...selectedGroup.children.map(
              (child) => _SubTypeTile(
                option: child,
                isSelected: child.id == selectedTypeId,
                accent: accent,
                isDark: isDark,
                colors: c,
                onTap: () => onSelectType(child),
              ),
            ),
          ],
        ] else ...[
          Text(
            isAr ? 'نوع النشاط التجاري *' : 'Business type *',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          ...flatTypes.map(
            (type) => _SubTypeTile(
              option: type,
              isSelected: type.id == selectedTypeId,
              accent: accent,
              isDark: isDark,
              colors: c,
              onTap: () => onSelectType(type),
            ),
          ),
        ],
        if (selectedTypeId != null) ...[
          SizedBox(height: 12.h),
          TextFormField(
            key: const ValueKey('business-tagline-input'),
            controller: taglineController,
            maxLength: 160,
            style: TextStyle(fontSize: 13.sp, color: c.textPrimary),
            decoration: inputDecoration(
              label: isAr ? 'تخصصك (اختياري)' : 'Your specialty (Optional)',
              icon: Icons.workspace_premium_outlined,
              hint: isAr
                  ? 'مثال: صيانة الفتيس الأوتوماتيك'
                  : 'e.g. Automatic transmission repair',
            ),
          ),
          Text(
            isAr
                ? 'جملة قصيرة تظهر في ملفك العام'
                : 'Shown on your public profile',
            style: TextStyle(fontSize: 10.sp, color: c.textSecondary),
          ),
        ],
      ],
    );
  }
}

class _SubTypeTile extends StatelessWidget {
  const _SubTypeTile({
    required this.option,
    required this.isSelected,
    required this.accent,
    required this.isDark,
    required this.colors,
    required this.onTap,
  });

  final BusinessOption option;
  final bool isSelected;
  final Color accent;
  final bool isDark;
  final RoadikThemeColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: isSelected
            ? accent.withValues(alpha: isDark ? 0.12 : 0.06)
            : colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isSelected ? accent : colors.border,
          width: isSelected ? 1.6 : 1.0,
        ),
      ),
      child: InkWell(
        key: ValueKey('business-type-child-${option.id}'),
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            children: [
              if (option.imageUrl != null && option.imageUrl!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: SizedBox(
                    width: 44.r,
                    height: 44.r,
                    child: CustomNetworkImage(
                      imageUrl: option.imageUrl!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.name,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (option.description != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        option.description!,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: isSelected ? accent : colors.textMuted,
                size: 20.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
