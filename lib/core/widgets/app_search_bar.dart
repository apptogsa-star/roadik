import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/search').then((_) {
                context.read<HomeCubit>().resetFilters();
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Hero(
                tag: 'search_bar',
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    height: 37,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          AppAssets.searchLogo,
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          AppStringsCatalog05.searchHint.tr(context),
                          style: context.text.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        InkWell(
          onTap: () {
            Navigator.pushNamed(context, '/search');
          },
          child: SvgPicture.asset(
            AppAssets.filterLogo,
            height: 35,
            width: 35,
            fit: BoxFit.cover,
          ),
        ),
        AppSizes.w(8),
      ],
    );
  }
}
