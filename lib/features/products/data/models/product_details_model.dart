import 'package:roadik/features/products/domain/entities/product_details.dart';

export 'package:roadik/features/products/domain/entities/product_details.dart';
export 'package:roadik/features/products/domain/entities/product_details_support.dart';

class ProductDetailsResponse {
  final bool status;
  final String message;
  final ProductDetails data;

  ProductDetailsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProductDetailsResponse.fromJson(Map<String, dynamic> json) {
    return ProductDetailsResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: ProductDetails.fromJson(
        json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : <String, dynamic>{},
      ),
    );
  }
}
