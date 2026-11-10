import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/features/stores/presentation/widgets/store_card.dart';
import '../../../../config/routes/app_routes.dart';
import 'package:roadik/features/stores/data/models/store_model.dart';

class CategoryStoresGrid extends StatelessWidget {
  final List<Store> stores;

  const CategoryStoresGrid({
    super.key,
    required this.stores,
  });

  @override
  Widget build(BuildContext context) {
    if (stores.isEmpty) return const SizedBox.shrink();

    final double width = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;
    if (width >= 900) {
      crossAxisCount = 4;
    } else if (width >= 600) {
      crossAxisCount = 3;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 12.0.h,
          crossAxisSpacing: 10.0.w,
          childAspectRatio: 0.46,
        ),
        itemCount: stores.length,
        itemBuilder: (context, index) {
          final store = stores[index];
          return StoreCard(
            store: store,
            onVisit: () {
              Navigator.pushNamed(context, AppRoutes.storeDetails, arguments: store.slug);
            },
          );
        },
      ),
    );
  }
}

