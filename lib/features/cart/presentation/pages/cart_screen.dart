import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:roadik/features/cart/presentation/cubit/cart_state.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/utils/app_colors.dart';

import '../widgets/cart/empty_cart_view.dart';
import '../widgets/cart/cart_store_section.dart';
import '../../../../core/widgets/custom_button.dart';
import '../widgets/cart/cart_shimmer.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _couponController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<CartCubit>().getCart();
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: MainAppbar(title: AppStrings.cart.tr(context), backBtn: false),
      body: BlocListener<CartCubit, CartState>(
        listenWhen: (prev, curr) => prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppToast.showError(context, state.errorMessage!);
          }
        },
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const CartShimmer();
            }

            if (state.cartGroups.isEmpty) {
              return const EmptyCartView();
            }

            return Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    ...state.cartGroups.map((group) {
                      return SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding, vertical: 4.0.h),
                        sliver: SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 12.0.h),
                            child: CartStoreSection(
                              shopId: group.shop.id,
                              storeName: group.shop.name,
                              storeImage: group.shop.logo,
                              items: group.products,
                            ),
                          ),
                        ),
                      );
                    }),

                    // Removed CartOrderSummary from here to move it to bottomNavigationBar

                    SliverToBoxAdapter(child: AppSizes.h(120)),
                  ],
                ),

              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.cartGroups.isEmpty) return const SizedBox.shrink();
          
          final theme = Theme.of(context);
          return SafeArea(
            child: Container(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildCouponField(context, state),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.totalCostLabel.tr(context),
                        style: context.text.titleSmall?.copyWith(color: theme.hintColor),
                      ),
                      Row(
                        children: [
                          Text(
                            state.total.toStringAsFixed(2),
                            style: context.text.titleLarge?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            ' ${AppStrings.currencyLabel.tr(context)}',
                            style: context.text.titleSmall?.copyWith(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  AppSizes.h(12),
                  CustomButton(

                    text: AppStrings.checkout.tr(context),
                    isLoading: state.isOperationLoading,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.checkout),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCouponField(BuildContext context, CartState state) {
    final theme = Theme.of(context);
    final hasCoupon = state.appliedCoupon != null;

    if (hasCoupon) {
      return Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.local_offer, color: Colors.green, size: 20.r),
                SizedBox(width: 8.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.couponApplied.tr(context),
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                    if (state.appliedCoupon?.code != null)
                      Text(
                        state.appliedCoupon!.code,
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.green),
                      ),
                  ],
                ),
              ],
            ),
            InkWell(
              onTap: () {
                _couponController.clear();
                context.read<CartCubit>().removeCoupon();
              },
              child: Icon(Icons.close, color: Colors.red, size: 20.r),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.haveCoupon.tr(context),
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: theme.hintColor),
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _couponController,
                  decoration: InputDecoration(
                    hintText: AppStrings.enterCoupon.tr(context),
                    hintStyle: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                    prefixIcon: Icon(Icons.local_offer_outlined, size: 20.r, color: theme.hintColor),
                    filled: true,
                    isDense: true,
                    fillColor: theme.dividerColor.withValues(alpha: 0.05),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              ElevatedButton(
                onPressed: state.isOperationLoading
                    ? null
                    : () {
                        final code = _couponController.text.trim();
                        if (code.isNotEmpty) {
                          context.read<CartCubit>().applyCoupon(code);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: state.isOperationLoading
                    ? SizedBox(width: 16.w, height: 16.w, child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(AppStrings.apply.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
