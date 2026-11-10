import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_decorations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/widgets/rating_stars.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:roadik/core/widgets/custom_container.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/stores/data/models/store_model.dart';

class StoreCard extends StatelessWidget {
  final Store store;
  final VoidCallback? onVisit;

  const StoreCard({
    super.key,
    required this.store,
    this.onVisit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0.h, horizontal: 0.0),
      child: Container(
        decoration: AppDecorations.cardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ─── Image ────────────────────────────────────────────────
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: AppDecorations.cardRadius.copyWith(bottomLeft: Radius.zero, bottomRight: Radius.zero),
                  child: CustomNetworkImage(
                    imageUrl: store.image,
                    height: 150.h,
                    width: double.infinity,
                  ),
                ),
                // Logo badge overlapping image bottom-right
                Positioned(
                  bottom: -22.h,
                  right: 14.w,
                  child: Container(
                    padding: EdgeInsets.all(2.r),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.cardColor,
                      boxShadow: [
                        BoxShadow(
                          color: theme.shadowColor.withValues(alpha: 0.1),
                          blurRadius: 8.r,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: UserAvatar(
                      radius: 23.r,
                      imageUrl: store.image, // Assuming the store has its own logo/image fallback
                    ),
                  ),
                ),
              ],
            ),

            AppSizes.h(24), // space for badge overlap

            // ─── Store details ────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating + Store name
                  Text(
                    store.title,
                    style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                  ),
                  AppSizes.h(4),
                  RatingStars(
                    rating: 4.9,
                    starSize: 11.sp,
                  ),
                  AppSizes.h(6),

                  // Description
                  Text(
                    store.description,
                    style: context.text.bodySmall?.copyWith(
                      color: context.customColors.darkGrey,
                      height: 1.5,
                      fontSize: 11.sp,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                  ),

                  AppSizes.h(8),

                  // Products count chip
                  Align(
                    alignment: Alignment.centerRight,
                    child: CustomContainer(
                      backgroundColor: theme.primaryColor.withValues(alpha: 0.08),
                      borderRadius: 20.r,
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      child: Text(
                        '${store.productsCount} ${AppStrings.productsLabel.tr(context)}',
                        style: context.text.labelSmall?.copyWith(
                          color: theme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                  ),

                  AppSizes.h(10),

                  // Visit store button
                  SizedBox(
                    width: double.infinity,
                    height: 33.h,
                    child: ElevatedButton(
                      onPressed: onVisit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        elevation: 0,
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            AppStrings.visitStore.tr(context),
                            textAlign: TextAlign.center,
                            style: context.text.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          AppSizes.w(8),
                          Container(
                            padding: EdgeInsets.all(4.r),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                              size: 13.r, 
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
}

