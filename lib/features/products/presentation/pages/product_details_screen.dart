import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:roadik/features/cart/presentation/cubit/cart_state.dart';
import 'package:roadik/features/products/data/models/product_details_model.dart';
import 'package:roadik/features/products/presentation/cubit/product_details_cubit.dart';
import 'package:roadik/features/products/presentation/cubit/product_details_state.dart';
import 'package:roadik/features/products/presentation/pages/product_details/widgets/product_details_content.dart';
import 'package:roadik/features/products/presentation/widgets/product_details_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProductDetailsCubit>();
    cubit.clearProductData();
    cubit.getProductDetails(widget.productId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: MainAppbar(
            title: state.productDetails?.name ?? AppStrings.detailsTitle.tr(context),
          ),
          body: _buildBody(state),
        );
      },
    );
  }

  Widget _buildBody(ProductDetailsState state) {
    if (state.isLoading) {
      return const ProductDetailsShimmer();
    }
    if (state.errorMessage != null) {
      return Center(child: Text(state.errorMessage!));
    }
    if (state.productDetails != null) {
      return _ProductDetailsBody(product: state.productDetails!);
    }
    return const SizedBox.shrink();
  }
}

class _ProductDetailsBody extends StatefulWidget {
  final ProductDetails product;

  const _ProductDetailsBody({
    required this.product,
  });

  @override
  State<_ProductDetailsBody> createState() => _ProductDetailsBodyState();
}

class _ProductDetailsBodyState extends State<_ProductDetailsBody> {
  int _selectedImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartCubit, CartState>(
      listenWhen: (prev, curr) =>
          prev.successMessage != curr.successMessage ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        final success = state.successMessage;
        final error = state.errorMessage;

        if (success != null) {
          AppToast.showSuccess(context, success);
        }
        if (error != null) {
          AppToast.showError(context, error);
        }
      },
      builder: (context, cartState) {
        return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
          builder: (context, state) {
            final cubit = context.read<ProductDetailsCubit>();
            final displayImages = state.displayImages;

            if (_selectedImageIndex >= displayImages.length) {
              _selectedImageIndex = 0;
            }

            return ProductDetailsContent(
              product: widget.product,
              state: state,
              selectedImageIndex: _selectedImageIndex,
              onImageSelected: (index) => setState(() => _selectedImageIndex = index),
              cubit: cubit,
              onAddToCart: () => _handleAddToCart(state),
            );
          },
        );
      },
    );
  }

  void _handleAddToCart(ProductDetailsState state) {
    context.read<CartCubit>().addToCart(
          productId: widget.product.id,
          quantity: state.quantity,
          variantId: state.matchedVariant?.id ?? widget.product.defaultVariantId,
        );
  }
}
