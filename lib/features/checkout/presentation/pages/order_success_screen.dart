import 'package:roadik/features/checkout/domain/entities/checkout_entities.dart';
import 'package:roadik/features/checkout/presentation/widgets/order_success_actions.dart';
import 'package:roadik/features/checkout/presentation/widgets/order_success_card.dart';
import 'package:roadik/features/checkout/presentation/widgets/order_success_detail_row.dart';
import 'package:roadik/features/checkout/presentation/widgets/order_success_step.dart';
import 'package:roadik/features/main_screen/pages/main_screen.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';
import 'package:roadik/features/my_orders/presentation/cubit/my_orders_cubit.dart';
import 'package:roadik/features/my_orders/presentation/cubit/my_orders_states.dart';
import 'package:roadik/injection_container.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/utils/app_toast.dart';

class OrderSuccessScreen extends StatelessWidget {
  final PlaceOrderEntity order;

  const OrderSuccessScreen({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<MyOrdersCubit>()..getOrderDetails(orderNumber: order.orderNumber ?? ''),
      child: _OrderSuccessView(order: order),
    );
  }
}

class _OrderSuccessView extends StatefulWidget {
  final PlaceOrderEntity order;

  const _OrderSuccessView({
    required this.order,
  });

  @override
  State<_OrderSuccessView> createState() => _OrderSuccessViewState();
}

class _OrderSuccessViewState extends State<_OrderSuccessView> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
          (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: BlocBuilder<MyOrdersCubit, MyOrdersState>(
            builder: (context, state) {
              if (state is MyOrderDetailsLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final fullDetails = state is MyOrderDetailsLoaded ? state.orderDetails : null;

              return SingleChildScrollView(
                padding: EdgeInsets.all(20.r),
                child: Column(
                  children: [
                    SizedBox(height: 20.h),
                    _buildSuccessHeader(context),
                    SizedBox(height: 24.h),
                    _buildOrderNumberCard(context),
                    SizedBox(height: 16.h),
                    if (fullDetails != null) ...[
                      _buildMilestonesCard(context, fullDetails),
                      SizedBox(height: 16.h),
                      _buildItemsCard(context, fullDetails),
                      SizedBox(height: 16.h),
                      _buildDeliveryPaymentCard(context, fullDetails),
                    ],
                    SizedBox(height: 30.h),
                    const OrderSuccessActions(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            width: 80.r,
            height: 80.r,
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle, color: Colors.green, size: 50.r),
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          AppStrings.orderSuccessTitle.tr(context),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 18.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          AppStrings.orderSuccessSubtitle.tr(context),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
        ),
      ],
    );
  }

  Widget _buildOrderNumberCard(BuildContext context) {
    final theme = Theme.of(context);

    return OrderSuccessCard(
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.orderIDLabel.tr(context),
                style: TextStyle(fontSize: 11.sp, color: theme.hintColor),
              ),
              Text(
                widget.order.orderNumber ?? '-',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: widget.order.orderNumber ?? ''));
              AppToast.showSuccess(context, AppStrings.orderNumberCopied.tr(context));
            },
            icon: Icon(Icons.copy, size: 14.r),
            label: Text(
              AppStrings.copy.tr(context),
              style: TextStyle(fontSize: 12.sp),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: AppColors.primary.withValues(alpha: 0.05),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestonesCard(BuildContext context, InvoiceData fullDetails) {
    return OrderSuccessCard(
      title: AppStrings.trackOrderTitle.tr(context),
      child: Column(
        children: fullDetails.milestones.asMap().entries.map((entry) {
          final i = entry.key;
          final milestone = entry.value;
          return OrderSuccessStep(
            title: milestone.labelKey.tr(context),
            subtitle: milestone.isActive
                ? AppStrings.processingNow.tr(context)
                : (milestone.done ? AppStrings.completed.tr(context) : AppStrings.upcoming.tr(context)),
            isCompleted: milestone.done,
            isActive: milestone.isActive,
            isLast: i == fullDetails.milestones.length - 1,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildItemsCard(BuildContext context, InvoiceData fullDetails) {
    final theme = Theme.of(context);

    return OrderSuccessCard(
      title: '${AppStrings.productsTitle.tr(context)} (${fullDetails.items.length})',
      child: Column(
        children: fullDetails.items
            .map(
              (item) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.network(
                        item.image ?? '',
                        width: 40.r,
                        height: 40.r,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: theme.dividerColor,
                          width: 40.r,
                          height: 40.r,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${item.quantity} x ${item.price} ${fullDetails.breakdown.currency}',
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: theme.hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildDeliveryPaymentCard(BuildContext context, InvoiceData fullDetails) {
    return OrderSuccessCard(
      title: AppStrings.deliveryAndPaymentDetails.tr(context),
      child: Column(
        children: [
          OrderSuccessDetailRow(
            icon: Icons.location_on_outlined,
            title: AppStrings.location.tr(context),
            value: fullDetails.address.fullAddress,
          ),
          Divider(height: 24.h, thickness: 0.5),
          OrderSuccessDetailRow(
            icon: Icons.payments_outlined,
            title: AppStrings.paymentMethod.tr(context),
            value: fullDetails.paymentMethod,
          ),
          Divider(height: 24.h, thickness: 0.5),
          OrderSuccessDetailRow(
            icon: Icons.receipt_long_outlined,
            title: AppStrings.total.tr(context),
            value: '${fullDetails.breakdown.total} ${fullDetails.breakdown.currency}',
            isBold: true,
          ),
        ],
      ),
    );
  }
}
