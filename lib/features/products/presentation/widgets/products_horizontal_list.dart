import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/features/products/data/models/product_model.dart';
import 'package:roadik/core/widgets/product_card.dart';


class ProductsHorizontalList extends StatelessWidget {
  final List<HomeProduct> products;

  const ProductsHorizontalList({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 230.h, // adjusted height for compact card
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCard(
                product: product,
                width: 165.w,
                margin: EdgeInsets.only(left: 10.w, bottom: 8.h, top: 4.h),
              );
            },
          ),
        ),
      ],
    );
  }
}
