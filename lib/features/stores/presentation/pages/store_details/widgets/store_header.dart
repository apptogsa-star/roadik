import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../core/utils/app_assets.dart';
import '../../../../../../core/utils/image_helper.dart' show ImageHelper;
import '../../../../../../core/widgets/custom_network_image.dart';
import '../../../../../../core/widgets/app_icon_button.dart';
import '../../../../../../core/widgets/custom_avatar.dart';
import 'package:roadik/features/stores/data/models/shop_details_model.dart';

class StoreHeader extends StatelessWidget {
  final ShopDetails store;

  const StoreHeader({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Background Banner
        SizedBox(
          height: 250.h,
          width: double.infinity,
          child: CustomNetworkImage(
            imageUrl: ImageHelper.checkImage(store.image),
            fit: BoxFit.cover,
          ),
        ),
        // Gradient Overlay for readability of top icons
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.5),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.3),
                ],
              ),
            ),
          ),
        ),
        // Top Custom AppBar (Back, Follow, Share)
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 8.0.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppIconButton(
                  onTap: () => Navigator.pop(context),
                  icon: Icons.arrow_back_ios_rounded,
                  iconSize: 16.r,
                ),
                AppIconButton(
                  onTap: () {},
                  svgAsset: AppAssets.shareLogo,
                ),
              ],
            ),
          ),
        ),
        // Bottom Rounded Corner for the transition to content
        Positioned(
          bottom: -1,
          left: 0,
          right: 0,
          child: Container(
            height: 20.h,
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
          ),
        ),
        // Custom Avatar Positioned
        Positioned(
          bottom: -40.h,
          right: 20.w,
          child: CircleImageWithBorder(
            height: 90.r,
            width: 90.r,
            imageUrl: store.image,
            borderWidth: 4.r,
            borderColor: Theme.of(context).cardColor,
          ),
        ),
      ],
    );
  }
}

