import 'package:roadik/features/products/domain/entities/home_product.dart';
import 'package:roadik/features/products/domain/entities/product_listing.dart';

class ShopProducts {
  final List<HomeProduct> featuredProducts;
  final ProductPagination products;
  final List<ShopCategory> categories;
  final List<dynamic> subCategories;

  const ShopProducts({
    required this.featuredProducts,
    required this.products,
    required this.categories,
    required this.subCategories,
  });
}

class ShopCategory {
  final int id;
  final String name;
  final String slug;

  const ShopCategory({
    required this.id,
    required this.name,
    required this.slug,
  });
}
