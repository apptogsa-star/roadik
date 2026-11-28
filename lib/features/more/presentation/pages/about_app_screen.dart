import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:roadik/core/utils/app_colors.dart';

class AboutAppScreen extends StatefulWidget {
  const AboutAppScreen({super.key});

  @override
  State<AboutAppScreen> createState() => _AboutAppScreenState();
}

class _AboutAppScreenState extends State<AboutAppScreen> {
  PackageInfo _packageInfo = PackageInfo(
    appName: AppStringsCatalog01.appName,
    packageName: '',
    version: '1.0.0',
    buildNumber: '1',
  );

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = info;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppBootstrapService.instance.settings;
    final logoUrl = settings.logoUrl;
    final brandName = settings.storeName?.isNotEmpty == true
        ? settings.storeName!
        : (settings.appName.isNotEmpty
              ? settings.appName
              : _packageInfo.appName);
    return Scaffold(
      appBar: MainAppbar(title: AppStringsCatalog01.aboutApp, backBtn: true),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: context.horizontalPadding,
          vertical: 24,
        ),
        child: Column(
          children: [
            SizedBox(
              height: 90,
              child: logoUrl != null && logoUrl.isNotEmpty
                  ? Image.network(
                      logoUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Image(
                        image: AssetImage('assets/icon/app_icon.png'),
                      ),
                    )
                  : const Image(image: AssetImage('assets/icon/app_icon.png')),
            ),
            Text(
              brandName,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            if ((settings.currencyCode ?? '').isNotEmpty ||
                (settings.currencySymbol ?? '').isNotEmpty)
              Text(
                '${settings.currencyCode ?? ''} ${settings.currencySymbol ?? ''}'
                    .trim(),
                style: context.text.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
              ),
            if ((settings.currencyCode ?? '').isNotEmpty ||
                (settings.currencySymbol ?? '').isNotEmpty)
              const SizedBox(height: 8),
            Text(
              '${AppStringsCatalog04.version} ${_packageInfo.version}',
              style: context.text.labelSmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
            const SizedBox(height: 40),
            _buildFeatureSection(context),
            const SizedBox(height: 40),
            Text(
              AppStringsCatalog02.copyright,
              style: context.text.labelSmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStringsCatalog02.mainFeatures,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildFeatureItem(
          AppStringsCatalog02.searchNearby,
          Icons.location_on_outlined,
        ),
        _buildFeatureItem(AppStringsCatalog02.realReviews, Icons.star_border),
        _buildFeatureItem(
          AppStringsCatalog02.reliableSecure,
          Icons.shield_outlined,
        ),
        _buildFeatureItem(
          AppStringsCatalog02.roundClockSupport,
          Icons.headset_mic_outlined,
        ),
      ],
    );
  }

  Widget _buildFeatureItem(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
