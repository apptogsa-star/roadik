import 'package:flutter/material.dart';
import 'package:roadik/core/widgets/product_card.dart';

import 'package:roadik/features/products/data/models/product_model.dart';

class CategoryProductsGrid extends StatelessWidget {
  final List<HomeProduct> products;

  const CategoryProductsGrid({
    super.key,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    final theme = Theme.of(context);
    final double width = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;
    if (width >= 900) {
      crossAxisCount = 4;
    } else if (width >= 600) {
      crossAxisCount = 3;
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 12.0,
          crossAxisSpacing: 12.0,
          childAspectRatio: 0.75, // Consistent with other grids
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final product = products[index];
            return ProductCard(
              product: product,
              margin: EdgeInsets.zero,
            );
          },
          childCount: products.length,
        ),
      ),
    );
  }
}
