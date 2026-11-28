import 'package:flutter/material.dart';

import 'package:roadik/features/stores/data/models/store_model.dart';
import 'package:roadik/features/stores/presentation/widgets/store_card.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

import '../../../../config/routes/app_routes.dart';

class StoresList extends StatelessWidget {
  final List<Store> stores;

  const StoresList({super.key, required this.stores});

  @override
  Widget build(BuildContext context) {
    if (stores.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(
            AppStringsCatalog06.topStores.tr(context),
            style: theme.textTheme.bodyLarge,
          ),
        ),
        GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 0.0,
            crossAxisSpacing: 8.0,
            childAspectRatio: 0.42,
          ),
          itemCount: stores.length,
          itemBuilder: (context, index) {
            final store = stores[index];
            return StoreCard(
              store: store,
              onVisit: () {
                Navigator.pushNamed(context, AppRoutes.storeDetails, arguments: store.id.toString());
              },
            );
          },
        ),
      ],
    );
  }
}

