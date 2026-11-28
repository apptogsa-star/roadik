import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/products/data/models/product_details_model.dart';
import 'package:roadik/features/products/presentation/cubit/product_details_cubit.dart';
import 'package:roadik/features/products/presentation/cubit/product_details_state.dart';
import 'package:roadik/features/products/presentation/pages/product_details/widgets/product_details_content.dart';
import 'package:roadik/features/products/presentation/widgets/product_details_shimmer.dart';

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
            title: state.productDetails?.name ?? AppStringsCatalog05.detailsTitle.tr(context),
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
    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (context, state) {
        final cubit = context.read<ProductDetailsCubit>();
        final displayImages = state.displayImages;

        if (_selectedImageIndex >= displayImages.length) {
          _selectedImageIndex = 0;
        }

        final sellerName =
            widget.product.shop?.name ?? AppStringsCatalog10.merchant.tr(context);
        final targetRef = widget.product.shop?.slug.isNotEmpty == true
            ? widget.product.shop!.slug
            : widget.product.slug;

        return ProductDetailsContent(
          product: widget.product,
          state: state,
          selectedImageIndex: _selectedImageIndex,
          onImageSelected: (index) => setState(() => _selectedImageIndex = index),
          cubit: cubit,
          onChat: () {
            LeadContactCoordinator.instance.startChat(
              context: context,
              isDemo: false,
              targetType: LeadTargetType.seller,
              targetReference: targetRef,
              counterpartyName: sellerName,
              contextLabel: '${AppStringsCatalog10.inquiryAboutProduct.tr(context)}: ${widget.product.name}',
            );
          },
          onCall: () {
            LeadContactCoordinator.instance.startPhoneContact(
              context: context,
              isDemo: false,
              targetType: LeadTargetType.seller,
              targetReference: targetRef,
              phoneUrl: 'tel:01000000000',
              counterpartyName: sellerName,
              contextLabel: '${AppStringsCatalog10.callAboutProduct.tr(context)}: ${widget.product.name}',
            );
          },
        );
      },
    );
  }
}
