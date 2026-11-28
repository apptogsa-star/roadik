import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/theme/theme_cubit.dart';
import 'package:roadik/core/localization/app_localizations.dart';

class MoreThemeToggle extends StatelessWidget {
  const MoreThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        final isDark = themeMode == ThemeMode.dark;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withValues(alpha: 0.02),
                blurRadius: 5,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              AppSizes.w(12),
              BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, themeMode) {
                  return Text(
                    themeMode == ThemeMode.dark
                        ? AppStringsCatalog01.darkMode.tr(context)
                        : AppStringsCatalog01.lightMode.tr(context),
                    style: context.text.bodyMedium,
                  );
                },
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    _buildToggleOption(
                      context,
                      AppStringsCatalog01.lightLabel.tr(context),
                      !isDark,
                    ),
                    _buildToggleOption(
                      context,
                      AppStringsCatalog01.darkLabel.tr(context),
                      isDark,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToggleOption(
    BuildContext context,
    String label,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () {
        context.read<ThemeCubit>().toggleTheme(
          label == AppStringsCatalog01.darkLabel.tr(context),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: isSelected ? Colors.white : context.text.bodyMedium?.color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
