import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';

import '../../../../core/widgets/custom_network_image.dart';

class SoreMiddleContent extends StatelessWidget {
  final String imageUrl;
  final List<String> bestSellers;
  const SoreMiddleContent({super.key, required this.imageUrl, required this.bestSellers});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: CustomNetworkImage(
          imageUrl: imageUrl,
           width: double.infinity,
           fit: BoxFit.cover,
          ),
        ),
        Text(AppStringsCatalog05.topSeller,
        style: context.text.bodyLarge
        ),
        const SizedBox(height: 16),
        if (bestSellers.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CustomNetworkImage(
                    imageUrl: imageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              AppSizes.w(10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CustomNetworkImage(
                    imageUrl: imageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        Text(AppStringsCatalog05.ourProducts,
            style: context.text.bodyLarge
        ),
      ],
    );
  }
}

