import 'package:roadik/core/utils/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/enums/payment_enums.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/payment_service.dart';
import '../../domain/entities/checkout_entities.dart';
import '../../domain/usecases/get_areas_by_city_usecase.dart';
import '../../domain/usecases/get_checkout_context_usecase.dart';
import '../../domain/usecases/get_shipping_quote_usecase.dart';
import '../../domain/usecases/place_order_usecase.dart';
import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final GetCheckoutContextUseCase getCheckoutContextUseCase;
  final GetAreasByCityUseCase getAreasByCityUseCase;
  final GetShippingQuoteUseCase getShippingQuoteUseCase;
  final PlaceOrderUseCase placeOrderUseCase;
  final PaymentService paymentService;

  CheckoutCubit({
    required this.getCheckoutContextUseCase,
    required this.getAreasByCityUseCase,
    required this.getShippingQuoteUseCase,
    required this.placeOrderUseCase,
    required this.paymentService,
  }) : super(const CheckoutState());

  Future<void> initCheckout({
    int? draftCityId,
    int? draftAreaId,
    String? draftFulfillmentType,
    double? draftLatitude,
    double? draftLongitude,
  }) async {
    emit(state.copyWith(status: CheckoutStatus.contextLoading, clearErrors: true));

    final result = await getCheckoutContextUseCase();
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: CheckoutStatus.contextError,
            errorMessage: failure.message,
          ),
        );
      },
      (contextData) {
        String? autoFulfillment;
        if (contextData.fulfillmentTypes?.length == 1) {
          autoFulfillment = contextData.fulfillmentTypes!.first;
        }

        int? autoShipping;
        if (contextData.shippingMethods?.length == 1) {
          autoShipping = contextData.shippingMethods!.first.id;
        }

        final defaultCity = contextData.cities?.cast<CityEntity?>().firstWhere(
              (city) => (city?.name ?? '').contains('الرياض'),
              orElse: () => null,
            );

        final firstPickupWarehouse = contextData.pickupWarehouses?.isNotEmpty == true
            ? contextData.pickupWarehouses!.first
            : null;

        final resolvedCityId = draftCityId ?? defaultCity?.id;
        final resolvedFulfillmentType = draftFulfillmentType ?? autoFulfillment;

        emit(
          state.copyWith(
            status: CheckoutStatus.contextLoaded,
            checkoutContext: contextData,
            selectedFulfillmentType: resolvedFulfillmentType,
            selectedShippingMethodId: autoShipping,
            selectedCityId: resolvedCityId,
            selectedAreaId: draftAreaId,
            selectedPickupWarehouseId:
                resolvedFulfillmentType == 'pickup' ? firstPickupWarehouse?.id : null,
            latitude: resolvedFulfillmentType == 'delivery' ? draftLatitude : (resolvedFulfillmentType == 'pickup' ? firstPickupWarehouse?.lat : null),
            longitude: resolvedFulfillmentType == 'delivery' ? draftLongitude : (resolvedFulfillmentType == 'pickup' ? firstPickupWarehouse?.lng : null),
          ),
        );

        if (resolvedCityId != null) {
          onCityChanged(resolvedCityId, autoSelectAreaId: draftAreaId);
        }
      },
    );
  }

  Future<void> onCityChanged(int cityId, {int? autoSelectAreaId}) async {
    emit(
      state.copyWith(
        status: CheckoutStatus.areasLoading,
        selectedCityId: cityId,
        selectedAreaId: null,
        quote: null,
        clearErrors: true,
      ),
    );

    final result = await getAreasByCityUseCase(cityId);
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: CheckoutStatus.areasError,
            errorMessage: failure.message,
          ),
        );
      },
      (areas) {
        emit(
          state.copyWith(
            status: CheckoutStatus.areasLoaded,
            areas: areas,
            selectedAreaId: autoSelectAreaId,
          ),
        );
      },
    );
  }

  void onAreaOrShippingChanged({
    int? areaId,
    int? shippingMethodId,
    int? pickupWarehouseId,
    String? fulfillmentType,
  }) {
    final updatedFulfillmentType = fulfillmentType ?? state.selectedFulfillmentType;
    final updatedAreaId = areaId ?? state.selectedAreaId;
    final updatedShippingMethodId = shippingMethodId ?? state.selectedShippingMethodId;
    final firstPickupWarehouse = state.checkoutContext?.pickupWarehouses?.isNotEmpty == true
        ? state.checkoutContext!.pickupWarehouses!.first
        : null;

    final resolvedPickupWarehouseId = pickupWarehouseId ??
        (updatedFulfillmentType == 'pickup'
            ? (state.selectedPickupWarehouseId ?? firstPickupWarehouse?.id)
            : null);

    PickupWarehouseEntity? selectedPickupWarehouse;
    final pickupWarehouses = state.checkoutContext?.pickupWarehouses;
    if (pickupWarehouses != null) {
      for (final warehouse in pickupWarehouses) {
        if (warehouse.id == resolvedPickupWarehouseId) {
          selectedPickupWarehouse = warehouse;
          break;
        }
      }
    }

    final shouldClearPickupLocation =
        state.selectedFulfillmentType == 'pickup' && updatedFulfillmentType != 'pickup';

    emit(
      state.copyWith(
        selectedAreaId: updatedFulfillmentType == 'pickup' ? null : updatedAreaId,
        selectedShippingMethodId: updatedShippingMethodId,
        selectedPickupWarehouseId: resolvedPickupWarehouseId,
        selectedFulfillmentType: updatedFulfillmentType,
        latitude: updatedFulfillmentType == 'pickup'
            ? selectedPickupWarehouse?.lat
            : (shouldClearPickupLocation ? null : state.latitude),
        longitude: updatedFulfillmentType == 'pickup'
            ? selectedPickupWarehouse?.lng
            : (shouldClearPickupLocation ? null : state.longitude),
        clearQuote: true,
        clearErrors: true,
      ),
    );
  }

  Future<bool> fetchQuoteForSubmission(Map<String, dynamic> requestData) async {
    emit(state.copyWith(status: CheckoutStatus.quoteLoading, clearErrors: true));

    final result = await getShippingQuoteUseCase(requestData);
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: CheckoutStatus.quoteError,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
      (quoteData) {
        emit(
          state.copyWith(
            status: CheckoutStatus.quoteLoaded,
            quote: quoteData,
          ),
        );
        return true;
      },
    );
  }

  Future<void> submitOrder(Map<String, dynamic> formData) async {
    emit(state.copyWith(status: CheckoutStatus.placeOrderLoading, clearErrors: true));
    final idempotencyKey = const Uuid().v4();

    final finalData = {
      ...formData,
      if (state.latitude != null) 'latitude': state.latitude,
      if (state.longitude != null) 'longitude': state.longitude,
    };

    final result = await placeOrderUseCase(
      finalData,
      idempotencyKey: idempotencyKey,
    );

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          emit(
            state.copyWith(
              status: CheckoutStatus.placeOrderError,
              errorMessage: failure.message,
              validationErrors: failure.errors is Map<String, dynamic> ? failure.errors : null,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: CheckoutStatus.placeOrderError,
              errorMessage: failure.message,
            ),
          );
        }
      },
      (orderData) {
        emit(
          state.copyWith(
            status: CheckoutStatus.placeOrderSuccess,
            orderResponse: orderData,
          ),
        );
      },
    );
  }

  Future<void> getCurrentLocation() async {
    emit(state.copyWith(isLocationLoading: true));

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(
          state.copyWith(
            isLocationLoading: false,
            errorMessage: AppStrings.locationServiceDisabled,
          ),
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          emit(
            state.copyWith(
              isLocationLoading: false,
              errorMessage: AppStrings.locationPermissionDenied,
            ),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        emit(
          state.copyWith(
            isLocationLoading: false,
            errorMessage: AppStrings.locationPermissionPermanentlyDenied,
          ),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      emit(
        state.copyWith(
          isLocationLoading: false,
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLocationLoading: false,
          errorMessage: AppStrings.failedToGetLocation,
        ),
      );
    }
  }

  void updateLocation(double lat, double lng) {
    emit(state.copyWith(latitude: lat, longitude: lng));
  }

  Future<void> verifyPayment(String orderNumber) async {
    emit(state.copyWith(status: CheckoutStatus.placeOrderLoading, clearErrors: true));

    final result = await paymentService.verifyOnly(
      orderNumber: orderNumber,
    );

    result.fold(
      (_) {
        emit(state.copyWith(status: CheckoutStatus.paymentPendingVerification));
      },
      (orderData) {
        if (orderData.paymentStatus == OrderPaymentStatus.paid) {
          emit(
            state.copyWith(
              status: CheckoutStatus.placeOrderSuccess,
              orderResponse: orderData,
            ),
          );
        } else {
          emit(state.copyWith(status: CheckoutStatus.paymentPendingVerification));
        }
      },
    );
  }
}
