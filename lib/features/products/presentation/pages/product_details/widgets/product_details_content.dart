import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/products/data/models/product_details_model.dart';
import 'package:roadik/features/products/presentation/cubit/product_details_cubit.dart';
import 'package:roadik/features/products/presentation/cubit/product_details_state.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

import 'product_add_to_cart_bar.dart';
import 'product_image_gallery.dart';
import 'product_options.dart';
import 'product_title_price.dart';

class ProductDetailsContent extends StatelessWidget {
  final ProductDetails product;
  final ProductDetailsState state;
  final int selectedImageIndex;
  final ValueChanged<int> onImageSelected;
  final ProductDetailsCubit cubit;
  final VoidCallback onAddToCart;

  const ProductDetailsContent({
    super.key,
    required this.product,
    required this.state,
    required this.selectedImageIndex,
    required this.onImageSelected,
    required this.cubit,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final displayImages = state.displayImages;
    final step = product.type == 'measurable' && product.measurableQuantity != null
        ? product.measurableQuantity!.quantityStep
        : 1.0;
    final minQty = product.type == 'measurable' && product.measurableQuantity != null
        ? product.measurableQuantity!.minOrderQty
        : 1.0;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (displayImages.isNotEmpty)
                  ProductImageGallery(
                    imageUrls: displayImages,
                    selectedImageIndex: selectedImageIndex,
                    onImageSelected: onImageSelected,
                  ),
                AppSizes.h(20),
                ProductTitlePrice(
                  product: product,
                  price: state.effectivePrice,
                ),
                if (!state.isInStock)
                  Padding(
                    padding: EdgeInsets.only(top: 12.h),
                    child: Row(
                      children: [
                        Icon(Icons.block, color: Colors.red.shade400, size: 18.r),
                        AppSizes.w(6),
                        Text(
                          product.availabilityMessage.isNotEmpty
                              ? product.availabilityMessage
                              : AppStrings.notAvailable.tr(context),
                          style: context.text.bodyMedium?.copyWith(
                            color: Colors.red.shade400,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                AppSizes.h(16),
                if (product.variantAttributes.isNotEmpty)
                  ProductVariantSelector(
                    attributes: product.variantAttributes,
                    selectedAttributes: state.selectedAttributes,
                    onAttributeSelected: (attributeId, valueId) {
                      cubit.selectAttribute(attributeId, valueId);
                      onImageSelected(0);
                    },
                  ),
                AppSizes.h(12),
                ProductQuantitySelector(
                  product: product,
                  quantity: state.quantity,
                  onQuantityChanged: cubit.updateQuantity,
                ),
                AppSizes.h(24),
                Text(
                  AppStrings.productDetailsLabel.tr(context),
                  style: context.text.titleSmall,
                ),
                AppSizes.h(8),
                product.description.isEmpty
                    ? Text(
                        AppStrings.defaultProductDesc.tr(context),
                        style: context.text.bodyMedium,
                      )
                    : HtmlWidget(
                        product.description,
                        textStyle: context.text.bodyMedium,
                        customStylesBuilder: (element) {
                          return {'background-color': 'transparent'};
                        },
                      ),
                AppSizes.h(24),
                AppSizes.h(40),
              ],
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1.h)),
          ),
          child: SafeArea(
            child: ProductAddToCartBar(
              quantity: state.quantity,
              isAvailable: state.isInStock,
              lineTotal: state.totalPrice,
              onIncrement: () => cubit.updateQuantity(state.quantity + step),
              onDecrement: () {
                if (state.quantity - step >= minQty) {
                  cubit.updateQuantity(state.quantity - step);
                }
              },
              onAddToCart: state.isInStock ? onAddToCart : null,
            ),
          ),
        ),
      ],
    );
  }
}
