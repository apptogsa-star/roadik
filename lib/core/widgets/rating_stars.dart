import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/theme/app_theme.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final double starSize;
  final MainAxisAlignment mainAxisAlignment;

  const RatingStars({
    super.key,
    this.rating = 5.0,
    this.starSize = 11,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: List.generate(5, (i) {
            // Simple logic for filled stars (assuming 5 stars for now as per design)
            final bool isFilled = i < rating.floor();
            return SvgPicture.asset(
              AppAssets.star,
              colorFilter: ColorFilter.mode(
                isFilled ? AppColors.lightBarby : Theme.of(context).dividerColor.withValues(alpha: 0.3),
                BlendMode.srcIn,
              ),
              width: starSize.r,
            );
          }),
        ),
        AppSizes.w(4),
        Text(
          rating.toStringAsFixed(1),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: context.customColors.darkGrey,
            fontSize: (starSize).sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
