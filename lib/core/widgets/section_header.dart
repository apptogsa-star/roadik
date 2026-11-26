import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final double? horizontalPadding;
  final Color? textColor;
  final Color? accentColor;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.textColor,
    this.accentColor,
    this.onActionPressed,
    this.horizontalPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveAccent = accentColor ?? (isDark ? AppColors.roadikYellow : AppColors.roadikRed);
    final isYellowAccent = effectiveAccent == AppColors.roadikYellow ||
        effectiveAccent == const Color(0xFFF5EE3B);
    final visualAccent = (!isDark && isYellowAccent)
        ? AppColors.roadikRed
        : effectiveAccent;
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        left: horizontalPadding ?? context.horizontalPadding,
        right: horizontalPadding ?? context.horizontalPadding,
        top: 2.h,
        bottom: hasSubtitle ? 6.h : 14.h,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + Subtitle Column (tightly coupled without excess gap)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 3.5.w,
                      height: 18.h,
                      decoration: BoxDecoration(
                        color: visualAccent,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: _buildRichTitle(context, isDark, visualAccent),
                    ),
                  ],
                ),
                if (hasSubtitle) ...[
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: 11.5.w,
                      top: 1.h,
                    ),
                    child: Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: isDark ? Colors.white60 : Colors.black54,
                        height: 1.15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Action Pill Button ("عرض الكل <") on the exact same baseline row
          if (actionLabel != null &&
              actionLabel!.isNotEmpty &&
              onActionPressed != null) ...[
            SizedBox(width: 8.w),
            InkWell(
              onTap: onActionPressed,
              borderRadius: BorderRadius.circular(20.r),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 3.5.h,
                ),
                decoration: BoxDecoration(
                  color: visualAccent.withValues(alpha: isDark ? 0.12 : 0.08),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: visualAccent.withValues(alpha: isDark ? 0.55 : 0.35),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel!,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.bold,
                        color: visualAccent,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 15.sp,
                      color: visualAccent,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Builds the section title with the final keyword highlighted in [effectiveAccent].
  Widget _buildRichTitle(
    BuildContext context,
    bool isDark,
    Color effectiveAccent,
  ) {
    final words = title.trim().split(' ').where((w) => w.isNotEmpty).toList();
    final baseColor = textColor ?? (isDark ? Colors.white : Colors.black87);

    if (words.length <= 1) {
      return Text(
        title,
        style: TextStyle(
          fontSize: 17.sp,
          fontWeight: FontWeight.w900,
          color: baseColor,
          letterSpacing: -0.3,
          height: 1.15,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final firstPart = words.sublist(0, words.length - 1).join(' ');
    final lastWord = words.last;

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: TextStyle(
          fontSize: 17.sp,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.3,
          height: 1.15,
          fontFamily: Theme.of(context).textTheme.titleMedium?.fontFamily,
        ),
        children: [
          TextSpan(text: '$firstPart ', style: TextStyle(color: baseColor)),
          TextSpan(text: lastWord, style: TextStyle(color: effectiveAccent)),
        ],
      ),
    );
  }
}
