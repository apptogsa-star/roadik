import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';

import 'package:roadik/core/theme/app_decorations.dart';
import 'package:roadik/core/widgets/user_avatar.dart';

class InvoiceStoreCard extends StatelessWidget {
  final InvoiceShop shop;

  const InvoiceStoreCard({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: AppDecorations.cardDecoration(context),
      child: Row(
        children: [
          UserAvatar(
            radius: 25.r,
            imageUrl: shop.logoUrl,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shop.name,
                  style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${shop.city ?? ''} - ${shop.address ?? ''}',
                  style: context.text.bodySmall?.copyWith(color: Theme.of(context).hintColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

