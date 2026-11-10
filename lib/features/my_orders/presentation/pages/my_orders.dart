import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/my_orders/presentation/pages/my_order_details.dart';
import 'package:roadik/features/my_orders/presentation/widgets/order_card.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/main_appbar.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../cubit/my_orders_cubit.dart';
import '../cubit/my_orders_states.dart';
import '../widgets/order_shimmer_list.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/config/routes/app_routes.dart';

class MyOrdersView extends StatefulWidget {
  const MyOrdersView({super.key});

  @override
  State<MyOrdersView> createState() => _MyOrdersViewState();
}

class _MyOrdersViewState extends State<MyOrdersView> with AutomaticKeepAliveClientMixin {
  
  DateTime? _selectedDate;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchOrders();
    });
  }

  Future<void> _fetchOrders() async {
    await context.read<MyOrdersCubit>().getMyOrders();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: MainAppbar(
        title: AppStrings.myOrders.tr(context),
        backBtn: false,
      ),
      body: AppPreferences().isGuest 
          ? Center(
              child: EmptyStateWidget(
                icon: Icons.login_rounded, 
                title: AppStrings.shoppingAsGuest.tr(context), 
                message: AppStrings.guestOrdersMessage.tr(context), 
                buttonText: AppStrings.loginNow.tr(context),
                buttonWidth: 260.w,
                buttonHeight: 52.h,
                onButtonPressed: () { 
                  Navigator.pushNamed(context, AppRoutes.login); 
                }
              )
            ) 
          : Column(
        children: [
          AppSizes.h(8),
          // Tab bar removed as per user request to show all orders together
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.filterBy.tr(context), style: context.text.titleMedium),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          setState(() {
                            _selectedDate = date;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        _selectedDate != null 
                            ? "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}"
                            : AppStrings.all.tr(context),
                      ),
                    ),
                    if (_selectedDate != null)
                      IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => setState(() => _selectedDate = null),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await _fetchOrders();
              },
              child: BlocBuilder<MyOrdersCubit, MyOrdersState>(
                buildWhen: (previous, current) => 
                    current is MyOrdersLoading || 
                    current is MyOrdersLoaded || 
                    current is MyOrdersError,
                builder: (context, state) {
                  if (state is MyOrdersLoading) {
                    return const OrderShimmerList();
                  }

                  if (state is MyOrdersError) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        height: 0.6.sh,
                        alignment: Alignment.center,
                        child: EmptyStateWidget(
                          icon: Icons.error_outline_rounded,
                          title: AppStrings.error.tr(context),
                          message: state.message,
                          buttonText: AppStrings.retry.tr(context),
                          onButtonPressed: () => _fetchOrders(),
                        ),
                      ),
                    );
                  }

                  if (state is MyOrdersLoaded) {
                    var orders = state.orders;
                    
                    if (_selectedDate != null) {
                      orders = orders.where((o) {
                        try {
                          final oDate = DateTime.parse(o.date);
                          return oDate.year == _selectedDate!.year && 
                                 oDate.month == _selectedDate!.month && 
                                 oDate.day == _selectedDate!.day;
                        } catch(e) {
                          return true;
                        }
                      }).toList();
                    }

                    if (orders.isEmpty) {
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Container(
                          height: 0.6.sh,
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_bag_outlined, size: 64.r, color: Theme.of(context).dividerColor),
                              AppSizes.h(16),
                              Text(
                                AppStrings.noOrdersFoundMessage.tr(context),
                                style: context.text.titleSmall?.copyWith(color: Theme.of(context).hintColor),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding, vertical: 8.h),
                      itemCount: orders.length,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return OrderCard(
                          key: ValueKey('order_${order.id}'),
                          order: order,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OrderDetailsView(
                                  orderNumber: order.orderNumber,
                                ),
                              ),
                            );
                            if (context.mounted) {
                              context.read<MyOrdersCubit>().getMyOrders();
                            }
                          },
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderTab({required String title, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48.h, // Slightly reduced height for 3 tabs
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12.r), // More rectangular for 3 tabs
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: Theme.of(context).shadowColor.withValues(alpha: 0.03),
                blurRadius: 10.r,
                offset: Offset(0, 4.h),
              ),
          ],
        ),
        child: Text(
          title,
          style: context.text.labelMedium?.copyWith(
            color: isSelected ? Colors.white : context.theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12.sp, // Reduced font size for 3 tabs
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
