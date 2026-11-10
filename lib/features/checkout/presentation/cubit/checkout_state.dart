import 'package:equatable/equatable.dart';
import '../../domain/entities/checkout_entities.dart';

enum CheckoutStatus {
  initial,
  contextLoading,
  contextLoaded,
  contextError,
  areasLoading,
  areasLoaded,
  areasError,
  quoteLoading,
  quoteLoaded,
  quoteError,
  placeOrderLoading,
  placeOrderSuccess,
  placeOrderError,
  paymentPendingVerification,
}

class CheckoutState extends Equatable {
  final CheckoutStatus status;
  final CheckoutContextEntity? checkoutContext;
  final List<AreaEntity>? areas;
  final ShippingQuoteEntity? quote;
  final Map<String, dynamic>? validationErrors;
  final String? errorMessage;
  final PlaceOrderEntity? orderResponse;
  
  // Stored selections for reactive fetching
  final int? selectedCityId;
  final int? selectedAreaId;
  final int? selectedShippingMethodId;
  final int? selectedPickupWarehouseId;
  final String? selectedFulfillmentType;
  
  // Location details
  final double? latitude;
  final double? longitude;
  final bool isLocationLoading;

  const CheckoutState({
    this.status = CheckoutStatus.initial,
    this.checkoutContext,
    this.areas,
    this.quote,
    this.validationErrors,
    this.errorMessage,
    this.orderResponse,
    this.selectedCityId,
    this.selectedAreaId,
    this.selectedShippingMethodId,
    this.selectedPickupWarehouseId,
    this.selectedFulfillmentType,
    this.latitude,
    this.longitude,
    this.isLocationLoading = false,
  });

  CheckoutState copyWith({
    CheckoutStatus? status,
    CheckoutContextEntity? checkoutContext,
    List<AreaEntity>? areas,
    ShippingQuoteEntity? quote,
    Map<String, dynamic>? validationErrors,
    String? errorMessage,
    PlaceOrderEntity? orderResponse,
    int? selectedCityId,
    int? selectedAreaId,
    int? selectedShippingMethodId,
    int? selectedPickupWarehouseId,
    String? selectedFulfillmentType,
    double? latitude,
    double? longitude,
    bool? isLocationLoading,
    bool clearErrors = false,
    bool clearQuote = false,
  }) {
    return CheckoutState(
      status: status ?? this.status,
      checkoutContext: checkoutContext ?? this.checkoutContext,
      areas: areas ?? this.areas,
      quote: clearQuote ? null : (quote ?? this.quote),
      orderResponse: orderResponse ?? this.orderResponse,
      selectedCityId: selectedCityId ?? this.selectedCityId,
      selectedAreaId: selectedAreaId ?? this.selectedAreaId,
      selectedShippingMethodId: selectedShippingMethodId ?? this.selectedShippingMethodId,
      selectedPickupWarehouseId: selectedPickupWarehouseId ?? this.selectedPickupWarehouseId,
      selectedFulfillmentType: selectedFulfillmentType ?? this.selectedFulfillmentType,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isLocationLoading: isLocationLoading ?? this.isLocationLoading,
      validationErrors: clearErrors ? null : (validationErrors ?? this.validationErrors),
      errorMessage: clearErrors ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        checkoutContext,
        areas,
        quote,
        validationErrors,
        errorMessage,
        orderResponse,
        selectedCityId,
        selectedAreaId,
        selectedShippingMethodId,
        selectedPickupWarehouseId,
        selectedFulfillmentType,
        latitude,
        longitude,
        isLocationLoading,
      ];
}
