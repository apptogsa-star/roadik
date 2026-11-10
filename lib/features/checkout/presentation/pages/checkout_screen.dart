import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/custom_button.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:roadik/features/checkout/domain/entities/checkout_entities.dart';
import 'package:roadik/features/checkout/presentation/cubit/checkout_cubit.dart';
import 'package:roadik/features/checkout/presentation/cubit/checkout_state.dart';
import 'package:roadik/features/checkout/presentation/pages/payment_webview_screen.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_customer_info_section.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_delivery_section.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_payment_section.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_pickup_section.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_section_card.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_shimmer.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_summary_section.dart';
import 'package:roadik/features/checkout/data/datasources/checkout_draft_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import '../../../../config/routes/app_routes.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  int? _selectedPaymentMethodId;
  bool _useMapDelivery = false;
  bool _surfaceQuoteErrors = false;
  String? _selectedMapAddress;

  @override
  void initState() {
    super.initState();
    final mapboxSettings = AppBootstrapService.instance.settings.integrations.mapbox;
    if (mapboxSettings.isConfigured) {
      MapboxOptions.setAccessToken(mapboxSettings.publicToken.trim());
    }
    _loadDraftAndInit();
  }

  Future<void> _loadDraftAndInit() async {
    final draft = await CheckoutDraftService.loadDraft();
    if (draft != null && mounted) {
      _firstNameController.text = draft['firstName'] ?? '';
      _lastNameController.text = draft['lastName'] ?? '';
      _phoneController.text = draft['phone'] ?? '';
      _emailController.text = draft['email'] ?? '';
      _addressController.text = draft['address'] ?? '';
      _selectedMapAddress = draft['selectedMapAddress'];
      
      context.read<CheckoutCubit>().initCheckout(
        draftFulfillmentType: draft['fulfillmentType'],
        draftCityId: draft['cityId'],
        draftAreaId: draft['areaId'],
        draftLatitude: draft['latitude'],
        draftLongitude: draft['longitude'],
      );
    } else if (mounted) {
      context.read<CheckoutCubit>().initCheckout();
    }

    _firstNameController.addListener(_saveDraft);
    _lastNameController.addListener(_saveDraft);
    _phoneController.addListener(_saveDraft);
    _emailController.addListener(_saveDraft);
    _addressController.addListener(_saveDraft);
  }

  void _saveDraft() {
    if (!mounted) return;
    final state = context.read<CheckoutCubit>().state;
    CheckoutDraftService.saveDraft({
      'firstName': _firstNameController.text.trim(),
      'lastName': _lastNameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'address': _addressController.text.trim(),
      'fulfillmentType': state.selectedFulfillmentType,
      'cityId': state.selectedCityId,
      'areaId': state.selectedAreaId,
      'latitude': state.latitude,
      'longitude': state.longitude,
      'selectedMapAddress': _selectedMapAddress,
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool _isPhoneValid(String value) => RegExp(r'^[5][0-9]{8}$').hasMatch(value);

  bool _isEmailValid(String value) => RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value);

  bool _isNameValid(String value) => value.trim().length >= 2 && RegExp(r'^[\p{L} ]+$', unicode: true).hasMatch(value.trim());

  bool _isFormValid(CheckoutState state) {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final phone = _phoneController.text.trim();

    if (!_isNameValid(firstName)) return false;
    if (!_isNameValid(lastName)) return false;
    if (!_isPhoneValid(phone)) return false;

    final emailText = _emailController.text.trim();
    if (emailText.isNotEmpty && !_isEmailValid(emailText)) return false;

    if (state.selectedFulfillmentType == null) return false;
    if (_selectedPaymentMethodId == null) return false;

    if (state.selectedFulfillmentType == 'pickup') {
      return state.selectedPickupWarehouseId != null;
    }

    if (!_useMapDelivery) {
      if (state.selectedCityId == null) return false;
      if (state.areas != null && state.areas!.isNotEmpty && state.selectedAreaId == null) return false;
      if (_addressController.text.trim().isEmpty) return false;
    } else {
      if (state.latitude == null || state.longitude == null) return false;
    }

    if (state.selectedFulfillmentType == 'delivery' && state.selectedShippingMethodId == null) {
      return false;
    }

    return true;

  }

  String _resolvedDeliveryAddress(BuildContext context) {
    if (_useMapDelivery) {
      return _selectedMapAddress ?? AppStrings.locationDetermined.tr(context);
    }
    return _addressController.text.trim();
  }

  Map<String, dynamic> _buildQuotePayload(CheckoutState state) {
    return {
      if (state.selectedShippingMethodId != null) 'shipping_method_id': state.selectedShippingMethodId,
      if (state.selectedCityId != null) 'city_id': state.selectedCityId,
      if (!_useMapDelivery && state.selectedAreaId != null) 'area_id': state.selectedAreaId,
      'address': _resolvedDeliveryAddress(context),
      if (state.latitude != null) 'latitude': state.latitude,
      if (state.longitude != null) 'longitude': state.longitude,
    };
  }

  String _formatPlacemark(Placemark? placemark) {
    final parts = <String?>[
      placemark?.subLocality,
      placemark?.street,
      placemark?.locality,
    ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();

    if (parts.isEmpty) {
      return AppStrings.locationDetermined.tr(context);
    }
    return parts.join('، ');
  }

  Future<void> _useCurrentLocation() async {
    await context.read<CheckoutCubit>().getCurrentLocation();
    if (!mounted) return;

    final state = context.read<CheckoutCubit>().state;
    if (state.latitude == null || state.longitude == null) return;

    try {
      final placemarks = await placemarkFromCoordinates(state.latitude!, state.longitude!);
      final resolvedAddress = _formatPlacemark(placemarks.isNotEmpty ? placemarks.first : null);
      if (!mounted) return;

      setState(() {
        _selectedMapAddress = resolvedAddress;
        if (!_useMapDelivery) {
          _addressController.text = resolvedAddress;
        }
      });
      
      _matchCityFromAddress(resolvedAddress, state);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _selectedMapAddress = AppStrings.myLocation.tr(context);
      });
    }
  }

  void _matchCityFromAddress(String? address, CheckoutState state) {
    if (address == null || address.trim().isEmpty) return;
    final cities = state.checkoutContext?.cities;
    if (cities == null || cities.isEmpty) return;

    final addressLower = address.toLowerCase();
    for (final city in cities) {
      final cityName = city.name?.trim().toLowerCase();
      if (cityName != null && cityName.isNotEmpty) {
        if (addressLower.contains(cityName)) {
          context.read<CheckoutCubit>().onCityChanged(city.id!);
          return;
        }
      }
    }
  }

  Future<void> _openLocationPicker(CheckoutState state) async {
    final mapboxSettings = AppBootstrapService.instance.settings.integrations.mapbox;
    if (!mapboxSettings.isConfigured) {
      AppToast.showError(context, AppStrings.locationNotAvailable.tr(context));
      return;
    }

    final result = await Navigator.pushNamed(
      context,
      AppRoutes.locationPicker,
      arguments: {
        'lat': state.latitude ?? mapboxSettings.defaultCenter?.latitude,
        'lng': state.longitude ?? mapboxSettings.defaultCenter?.longitude,
      },
    );

    if (!mounted || result is! Map<String, dynamic>) return;

    final latValue = result['lat'];
    final lngValue = result['lng'];
    if (latValue is! num || lngValue is! num) return;

    context.read<CheckoutCubit>().updateLocation(latValue.toDouble(), lngValue.toDouble());
    final addressString = result['address']?.toString().trim();
    setState(() {
      _selectedMapAddress = addressString?.isNotEmpty == true
          ? addressString
          : AppStrings.locationDetermined.tr(context);
    });
    
    if (addressString != null && addressString.isNotEmpty) {
      _matchCityFromAddress(addressString, state);
    }
  }

  Future<void> _submitOrder(CheckoutState state) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (state.selectedFulfillmentType == 'delivery' &&
        !_useMapDelivery &&
        state.areas != null &&
        state.areas!.isNotEmpty &&
        state.selectedAreaId == null) {
      AppToast.showError(context, AppStrings.fillRequiredFields.tr(context));
      return;
    }

    if (state.selectedFulfillmentType == 'delivery' && state.quote == null) {
      _surfaceQuoteErrors = true;
      final quoteOk = await context.read<CheckoutCubit>().fetchQuoteForSubmission(
            _buildQuotePayload(state),
          );

      if (!mounted || !quoteOk) return;
    }
    
    // Clear draft before submitting so the next order starts fresh
    CheckoutDraftService.clearDraft();

    final payload = <String, dynamic>{
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'fulfillment_type': state.selectedFulfillmentType,
      'shipping_method_id': state.selectedShippingMethodId,
      'notes': _notesController.text.trim(),
      'payment_method_id': _selectedPaymentMethodId,
      if (state.selectedFulfillmentType == 'delivery') ...{
        if (state.selectedCityId != null) 'city_id': state.selectedCityId,
        if (!_useMapDelivery && state.selectedAreaId != null) 'area_id': state.selectedAreaId,
        'address': _resolvedDeliveryAddress(context),
      },
      if (state.selectedFulfillmentType == 'pickup' && state.selectedPickupWarehouseId != null)
        'pickup_warehouse_id': state.selectedPickupWarehouseId,
      if (state.latitude != null) 'latitude': state.latitude,
      if (state.longitude != null) 'longitude': state.longitude,
    };

    context.read<CheckoutCubit>().submitOrder(payload);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(title: AppStrings.checkout.tr(context), backBtn: true),
      body: BlocConsumer<CheckoutCubit, CheckoutState>(
        listener: (blocContext, state) async {
          final checkoutCubit = blocContext.read<CheckoutCubit>();
          final paymentMethods = state.checkoutContext?.paymentMethods;
          if (_selectedPaymentMethodId == null &&
              paymentMethods != null &&
              paymentMethods.length == 1 &&
              paymentMethods.first.id != null) {
            setState(() {
              _selectedPaymentMethodId = paymentMethods.first.id;
            });
          }

          if (state.status == CheckoutStatus.placeOrderSuccess) {
            blocContext.read<CartCubit>().clearCart();
            final order = state.orderResponse;
            if (order?.redirectUrl != null && order!.redirectUrl!.isNotEmpty) {
              final paymentFinished = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentWebViewScreen(url: order.redirectUrl!),
                ),
              );
              if (!mounted) return;
              if (paymentFinished == true && order.orderNumber != null) {
                checkoutCubit.verifyPayment(order.orderNumber!);
              }
            } else if (mounted && order != null) {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.orderSuccess,
                arguments: order,
              );
            }
            return;
          }

          if (state.validationErrors == null && state.errorMessage != null) {
            if (state.status == CheckoutStatus.quoteError && !_surfaceQuoteErrors) {
              return;
            }
            
            // Save draft on status changes like map selection, city selection
            _saveDraft();

            if (state.status == CheckoutStatus.placeOrderError ||
                state.status == CheckoutStatus.quoteError ||
                state.status == CheckoutStatus.contextError ||
                state.status == CheckoutStatus.areasError) {
              AppToast.showError(context, state.errorMessage!);
            }
          }
        },
        builder: (context, state) {
          if (state.status == CheckoutStatus.initial || state.status == CheckoutStatus.contextLoading) {
            return const CheckoutShimmer();
          }

          if (state.status == CheckoutStatus.paymentPendingVerification) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.hourglass_empty, size: 80.r, color: Colors.orange),
                    SizedBox(height: 24.h),
                    Text(
                      AppStrings.paymentVerificationInProgress.tr(context),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      AppStrings.paymentVerificationDescription.tr(context),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state.checkoutContext == null) {
            return Center(child: Text(AppStrings.noDataAvailable.tr(context)));
          }

          return Stack(
            children: [
              Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: EdgeInsets.all(16.r),
                  children: [
                    CheckoutSectionCard(
                      title: AppStrings.yourDetails.tr(context),
                      icon: Icons.person_outline,
                      child: CheckoutCustomerInfoSection(
                        state: state,
                        firstNameController: _firstNameController,
                        lastNameController: _lastNameController,
                        phoneController: _phoneController,
                        emailController: _emailController,
                        isPhoneValid: _isPhoneValid,
                        isEmailValid: _isEmailValid,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    CheckoutSectionCard(
                      title: AppStrings.fulfillmentMethod.tr(context),
                      icon: Icons.local_shipping_outlined,
                      child: _buildFulfillmentSection(context, state),
                    ),
                    SizedBox(height: 16.h),
                    if (state.selectedFulfillmentType != null) ...[
                      CheckoutSectionCard(
                        title: state.selectedFulfillmentType == 'pickup'
                            ? AppStrings.selectBranch.tr(context)
                            : AppStrings.deliveryAddress.tr(context),
                        icon: Icons.location_on_outlined,
                        child: _buildShippingSection(context, state),
                      ),
                      SizedBox(height: 16.h),
                    ],
                    CheckoutSectionCard(
                      title: AppStrings.paymentMethods.tr(context),
                      icon: Icons.payment_outlined,
                      child: CheckoutPaymentSection(
                        paymentMethods: state.checkoutContext?.paymentMethods ?? const <PaymentMethodEntity>[],
                        selectedPaymentMethodId: _selectedPaymentMethodId,
                        onSelect: (value) {
                          setState(() {
                            _selectedPaymentMethodId = value;
                          });
                        },
                      ),
                    ),
                    SizedBox(height: 16.h),
                    CheckoutSectionCard(
                      title: AppStrings.summary.tr(context),
                      icon: Icons.receipt_long_outlined,
                      child: CheckoutSummarySection(state: state),
                    ),
                    SizedBox(height: 100.h),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: CustomButton(
                      onPressed: (_isFormValid(state) && state.status != CheckoutStatus.placeOrderLoading)
                          ? () => _submitOrder(state)
                          : null,
                      text: AppStrings.confirmOrder.tr(context),
                      isLoading: state.status == CheckoutStatus.placeOrderLoading,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFulfillmentSection(BuildContext context, CheckoutState state) {
    final theme = Theme.of(context);
    final fulfillmentTypes = state.checkoutContext?.fulfillmentTypes ?? const <String>[];

    return Row(
      children: fulfillmentTypes.map((type) {
        final isSelected = state.selectedFulfillmentType == type;
        final isPickup = type == 'pickup';

        return Expanded(
          child: GestureDetector(
            onTap: () {
              _surfaceQuoteErrors = false;
              if (isPickup) {
                setState(() {
                  _useMapDelivery = false;
                });
              }
              context.read<CheckoutCubit>().onAreaOrShippingChanged(fulfillmentType: type);
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              padding: EdgeInsets.symmetric(vertical: 16.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.04)
                    : theme.dividerColor.withValues(alpha: 0.05),
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                children: [
                  Icon(
                    isPickup ? Icons.storefront : Icons.local_shipping,
                    color: isSelected ? AppColors.primary : theme.hintColor,
                    size: 24.r,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    isPickup ? AppStrings.pickupFromBranch.tr(context) : AppStrings.deliveryToHome.tr(context),
                    style: TextStyle(
                      color: isSelected ? AppColors.primary : theme.hintColor,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildShippingSection(BuildContext context, CheckoutState state) {
    if (state.selectedFulfillmentType == 'pickup') {
      return CheckoutPickupSection(
        pickupWarehouses: state.checkoutContext?.pickupWarehouses ?? const <PickupWarehouseEntity>[],
        selectedPickupWarehouseId: state.selectedPickupWarehouseId,
        notesController: _notesController,
        onPickupWarehouseChanged: (value) {
          context.read<CheckoutCubit>().onAreaOrShippingChanged(pickupWarehouseId: value);
        },
      );
    }
    return CheckoutDeliverySection(
      state: state,
      useMapDelivery: _useMapDelivery,
      selectedMapAddress: _selectedMapAddress,
      addressController: _addressController,
      notesController: _notesController,
      onSwitchToManual: () {
        _surfaceQuoteErrors = false;
        setState(() {
          _useMapDelivery = false;
        });
      },
      onSwitchToMap: () {
        _surfaceQuoteErrors = false;
        setState(() {
          _useMapDelivery = true;
        });
      },
      onCityChanged: (value) {
        _surfaceQuoteErrors = false;
        context.read<CheckoutCubit>().onCityChanged(value);
      },
      onAreaChanged: (value) {
        _surfaceQuoteErrors = false;
        context.read<CheckoutCubit>().onAreaOrShippingChanged(areaId: value);
      },
      onUseCurrentLocation: _useCurrentLocation,
      onOpenLocationPicker: () => _openLocationPicker(state),
    );
  }


}
