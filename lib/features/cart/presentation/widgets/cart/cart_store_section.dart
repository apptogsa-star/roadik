import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import '../../../../../../core/theme/app_theme.dart';
import '../../../../../../core/widgets/custom_network_image.dart';
import '../../../data/models/cart_model.dart';
import 'cart_item_widget.dart';

class CartStoreSection extends StatelessWidget {
  final int shopId;
  final String storeName;
  final String? storeImage;
  final List<CartProduct> items;

  const CartStoreSection({
    super.key,
    required this.shopId,
    required this.storeName,
    this.storeImage,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: EdgeInsets.only(bottom: 24.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Store Header
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Row(
              children: [
                if (storeImage != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CustomNetworkImage(
                      imageUrl: storeImage!,
                      width: 32.r,
                      height: 32.r,
                    ),
                  ),
                  AppSizes.w(12),
                ],
                Icon(Icons.storefront, color: theme.primaryColor, size: 20.r),
                AppSizes.w(8),
                Expanded(
                  child: Text(
                    storeName,
                    style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          
          Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.5)),

          // Items
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
            child: Column(
              children: items.map((item) => CartItemWidget(item: item)).toList(),
            ),
          ),

          // Checkout moved to global bottom bar in CartScreen
        ],
      ),
    );
  }
}
