import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../../../../core/widgets/main_appbar.dart';
import '../cubit/my_orders_cubit.dart';
import '../cubit/my_orders_states.dart';
import '../../../../core/utils/file_helper.dart';

import 'order_details/widgets/order_details_header.dart';
import 'order_details/widgets/invoice_stepper.dart';
import 'order_details/widgets/invoice_activity_timeline.dart';
import 'order_details/widgets/invoice_address_card.dart';
import 'order_details/widgets/invoice_items_list.dart';
import 'order_details/widgets/invoice_breakdown_card.dart';
import 'order_details/widgets/invoice_summary_card.dart';

class OrderDetailsView extends StatefulWidget {
  final String orderNumber;
  const OrderDetailsView({super.key, required this.orderNumber});

  @override
  State<OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<OrderDetailsView> {
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    context.read<MyOrdersCubit>().getOrderDetails(orderNumber: widget.orderNumber);
  }

  Future<void> _downloadInvoice(String? url) async {
    if (url == null) return;
    
    await FileHelper.downloadAndOpenFile(
      url: url,
      fileName: 'invoice_${widget.orderNumber}.pdf',
      onLoading: (loading) {
        setState(() {
          _isDownloading = loading;
        });
      },
      onError: (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStrings.trackOrderTitle.tr(context),
        backBtn: true,
      ),
      body: BlocBuilder<MyOrdersCubit, MyOrdersState>(
        builder: (context, state) {
          if (state is MyOrderDetailsLoading) {
            return Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is MyOrderDetailsError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64.r, color: Colors.grey),
                    SizedBox(height: 16.h),
                    Text(state.message, textAlign: TextAlign.center),
                    SizedBox(height: 24.h),
                    ElevatedButton(
                      onPressed: () => context.read<MyOrdersCubit>().getOrderDetails(orderNumber: widget.orderNumber),
                      child: Text(AppStrings.retry.tr(context)),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is MyOrderDetailsLoaded) {
            final order = state.orderDetails;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OrderDetailsHeader(order: order),
                  AppSizes.h(16),
                  InvoiceStepper(milestones: order.milestones),
                  AppSizes.h(16),
                  InvoiceActivityTimeline(order: order),
                  AppSizes.h(16),
                  InvoiceAddressCard(order: order),
                  AppSizes.h(16),
                  InvoiceItemsList(items: order.items, currency: order.breakdown.currency),
                  AppSizes.h(16),
                  InvoiceBreakdownCard(breakdown: order.breakdown),
                  AppSizes.h(16),
                  InvoiceSummaryCard(order: order),
                  AppSizes.h(24),
                  if (order.invoiceUrl != null)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isDownloading ? null : () => _downloadInvoice(order.invoiceUrl),
                        icon: _isDownloading
                            ? SizedBox(
                                width: 20.r,
                                height: 20.r,
                                child: const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.download, color: Colors.white),
                        label: Text(
                          _isDownloading ? AppStrings.downloading.tr(context) : AppStrings.downloadInvoice.tr(context),
                          style: const TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        ),
                      ),
                    ),
                  AppSizes.h(32),
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
