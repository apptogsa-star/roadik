import 'package:equatable/equatable.dart';
import '../../data/models/product_details_model.dart';

class ProductDetailsState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final ProductDetails? productDetails;
  
  // Selection State
  final Map<int, int> selectedAttributes; // attributeId -> valueId
  final ProductVariant? matchedVariant;
  final double quantity; // Used as weight multiplier for measurable products

  const ProductDetailsState({
    this.isLoading = false,
    this.errorMessage,
    this.productDetails,
    this.selectedAttributes = const {},
    this.matchedVariant,
    this.quantity = 1.0,
  });

  ProductDetailsState copyWith({
    bool? isLoading,
    String? errorMessage,
    ProductDetails? productDetails,
    Map<int, int>? selectedAttributes,
    ProductVariant? matchedVariant,
    double? quantity,
  }) {
    return ProductDetailsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      productDetails: productDetails ?? this.productDetails,
      selectedAttributes: selectedAttributes ?? this.selectedAttributes,
      matchedVariant: matchedVariant ?? this.matchedVariant,
      quantity: quantity ?? this.quantity,
    );
  }

  // Derived Properties
  double get effectivePrice {
    if (matchedVariant != null) return matchedVariant!.price;
    // For measurable products, pricePerUnit from measurableQuantity takes priority
    final measurablePrice = productDetails?.measurableQuantity?.pricePerUnit;
    if (measurablePrice != null && measurablePrice > 0) return measurablePrice;
    return productDetails?.price ?? 0.0;
  }
  
  double get totalPrice => effectivePrice * quantity;
  
  bool get isInStock => matchedVariant != null 
      ? matchedVariant!.inStock 
      : (productDetails?.isAvailable ?? false);

  List<String> get displayImages {
    if (matchedVariant != null && matchedVariant!.images.isNotEmpty) {
      return matchedVariant!.images;
    }
    
    List<String> images = [];
    if (productDetails != null) {
      images.addAll(productDetails!.generalImages.map((e) => e.url));
    }
    if (images.isEmpty && productDetails?.cover != null) {
      images.add(productDetails!.cover!);
    }
    return images;
  }

  @override
  List<Object?> get props => [
    isLoading,
    errorMessage,
    productDetails,
    selectedAttributes,
    matchedVariant,
    quantity,
  ];
}
