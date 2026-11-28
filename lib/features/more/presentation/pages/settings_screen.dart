import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/theme/theme_cubit.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final currentLang = Localizations.localeOf(context).languageCode;
    final languages = AppBootstrapService.instance.languages;
    final settings = AppBootstrapService.instance.settings;

    return Scaffold(
      appBar: MainAppbar(
        title: AppStringsCatalog01.settings.tr(context),
        backBtn: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                if ((settings.logoUrl ?? '').isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      settings.logoUrl!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.storefront_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.storefront_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        settings.storeName?.isNotEmpty == true
                            ? settings.storeName!
                            : settings.appName,
                        style: context.text.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if ((settings.currencyCode ?? '').isNotEmpty ||
                          (settings.currencySymbol ?? '').isNotEmpty)
                        Text(
                          '${settings.currencyCode ?? ''} ${settings.currencySymbol ?? ''}'
                              .trim(),
                          style: context.text.bodySmall?.copyWith(
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              AppStringsCatalog01.language.tr(context),
              style: context.text.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          if (languages.isEmpty)
            ListTile(
              title: Text(
                currentLang == 'ar' ? 'العربية' : 'English',
                style: context.text.bodyLarge,
              ),
              trailing: const Icon(Icons.swap_horiz),
              onTap: () {
                final nextLang = currentLang == 'ar' ? 'en' : 'ar';
                context.read<LocalizationCubit>().changeLanguage(nextLang);
              },
            )
          else
            ...languages.map(
              (language) => RadioListTile<String>(
                value: language.code,
                groupValue: currentLang,
                title: Text(language.name, style: context.text.bodyLarge),
                activeColor: Theme.of(context).primaryColor,
                onChanged: (value) {
                  if (value != null) {
                    context.read<LocalizationCubit>().changeLanguage(value);
                  }
                },
              ),
            ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              AppStringsCatalog01.darkMode.tr(context),
              style: context.text.titleMedium,
            ),
          ),
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              final isDark = themeMode == ThemeMode.dark;
              return SwitchListTile(
                value: isDark,
                activeThumbColor: Theme.of(context).primaryColor,
                title: Text(
                  isDark
                      ? AppStringsCatalog01.darkLabel.tr(context)
                      : AppStringsCatalog01.lightLabel.tr(context),
                  style: context.text.bodyLarge,
                ),
                onChanged: (value) =>
                    context.read<ThemeCubit>().toggleTheme(value),
              );
            },
          ),
        ],
      ),
    );
  }
}
