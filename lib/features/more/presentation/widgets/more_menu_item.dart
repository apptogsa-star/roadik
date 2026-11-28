import 'package:flutter_svg/flutter_svg.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';

class MoreMenuItem extends StatelessWidget {
  final String? assetPath;
  final IconData? icon;
  final String title;
  final VoidCallback onTap;
  final bool isLogout;
  final bool isDelete;

  const MoreMenuItem({
    super.key,
    this.assetPath,
    this.icon,
    required this.title,
    required this.onTap,
    this.isLogout = false,
    this.isDelete = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isHighlighted = isLogout || isDelete;
    final Color highlightColor = AppColors.danger;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: icon != null
                  ? Icon(
                      icon,
                      size: 20,
                      color: isHighlighted ? highlightColor : AppColors.primary,
                    )
                  : SvgPicture.asset(
                      assetPath ?? '',
                      width: 20,
                      colorFilter: ColorFilter.mode(
                        isHighlighted ? highlightColor : AppColors.primary,
                        BlendMode.srcIn,
                      ),
                    ),
            ),
            AppSizes.w(16),
            Expanded(
              child: Text(
                title,
                style: context.text.bodyMedium?.copyWith(
                  color: isHighlighted
                      ? highlightColor
                      : context.text.bodyMedium?.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
