import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../../core/utils/app_assets.dart';
import '../../../../../../core/theme/app_theme.dart';

class EmptyCartView extends StatelessWidget {
  const EmptyCartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            AppAssets.solarCart, 
            width: 80.r, 
            colorFilter: ColorFilter.mode(Theme.of(context).dividerColor, BlendMode.srcIn)
          ),
          AppSizes.h(16),
          Text(
            AppStrings.emptyCartTitle.tr(context),
            style: context.text.titleLarge?.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
          AppSizes.h(8),
          Text(
            AppStrings.emptyCartDesc.tr(context),
            style: context.text.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
          ),
        ],
      ),
    );
  }
}
