import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/features/products/domain/repositories/product_repository.dart';
import 'product_details_state.dart';
import '../../data/models/product_details_model.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  final ProductRepository repository;

  ProductDetailsCubit({required this.repository}) : super(const ProductDetailsState());

  void clearProductData() {
    emit(const ProductDetailsState());
  }

  Future<void> getProductDetails(String id) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await repository.getProductDetails(id);
    
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (details) {
        // Initialize default selections
        Map<int, int> initialAttributes = {};
        double initialQuantity = 1.0;

        if (details.type == 'measurable' && details.measurableQuantity != null) {
          final measurable = details.measurableQuantity!;
          // Use defaultOrderQty so the highlighted chip matches API intent (e.g. 1 kg, not 0.5 kg)
          initialQuantity = measurable.defaultOrderQty > 0
              ? measurable.defaultOrderQty
              : measurable.minOrderQty;
          initialQuantity = double.parse(initialQuantity.toStringAsFixed(3));
        }

        if (details.variantAttributes.isNotEmpty) {
          // Find default variant if exists
          if (details.defaultVariantId != null) {
            final defaultVariant = details.productVariants.where((v) => v.id == details.defaultVariantId).firstOrNull;
            if (defaultVariant != null) {
              for (var attr in defaultVariant.attributes) {
                initialAttributes[attr.attributeId] = attr.valueId;
              }
            }
          }

          // Fill missing with first available options
          for (var attr in details.variantAttributes) {
            if (!initialAttributes.containsKey(attr.id) && attr.values.isNotEmpty) {
              initialAttributes[attr.id] = attr.values.first.id;
            }
          }
        }

        emit(state.copyWith(
          isLoading: false,
          productDetails: details,
          selectedAttributes: initialAttributes,
          quantity: initialQuantity,
        ));

        // Attempt to match variant based on initial attributes
        _matchVariant();
      },
    );
  }

  void selectAttribute(int attributeId, int valueId) {
    if (state.productDetails == null) return;
    
    final newAttributes = Map<int, int>.from(state.selectedAttributes);
    newAttributes[attributeId] = valueId;
    
    emit(state.copyWith(selectedAttributes: newAttributes));
    _matchVariant();
  }

  void updateQuantity(double newQuantity) {
    if (state.productDetails == null) return;
    
    final product = state.productDetails!;
    if (product.type == 'measurable' && product.measurableQuantity != null) {
      final measurable = product.measurableQuantity!;
      if (newQuantity < measurable.minOrderQty) {
        newQuantity = measurable.minOrderQty;
      }
      if (newQuantity > measurable.maxOrderQty) {
        newQuantity = measurable.maxOrderQty;
      }
    } else {
      if (newQuantity < 1) newQuantity = 1;
    }

    emit(state.copyWith(quantity: newQuantity));
  }

  void _matchVariant() {
    final product = state.productDetails;
    if (product == null || product.productVariants.isEmpty) {
      emit(state.copyWith(matchedVariant: null));
      return;
    }

    // For products with no variant attributes (e.g. measurable single-SKU products),
    // auto-match to the default variant so effectivePrice is populated correctly.
    if (product.variantAttributes.isEmpty) {
      final defaultVariant = product.defaultVariantId != null
          ? product.productVariants.where((v) => v.id == product.defaultVariantId).firstOrNull
          : null;
      emit(state.copyWith(matchedVariant: defaultVariant ?? product.productVariants.first));
      return;
    }

    ProductVariant? matched;
    for (var variant in product.productVariants) {
      bool isMatch = true;
      for (var selectedAttr in state.selectedAttributes.entries) {
        final variantAttr = variant.attributes.where((a) => a.attributeId == selectedAttr.key).firstOrNull;
        if (variantAttr == null || variantAttr.valueId != selectedAttr.value) {
          isMatch = false;
          break;
        }
      }
      if (isMatch) {
        matched = variant;
        break;
      }
    }
    
    emit(state.copyWith(matchedVariant: matched));
  }
}
