import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import 'package:roadik/core/widgets/custom_container.dart';
import 'package:roadik/features/stores/data/models/store_model.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:roadik/core/theme/app_decorations.dart';
import 'package:roadik/core/widgets/rating_stars.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

class StoreGridCard extends StatelessWidget {
  final Store store;
  final double? cardHeight;
  final double? imageHeight;

  const StoreGridCard({
    super.key,
    required this.store,
    this.cardHeight,
    this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveImageHeight = imageHeight ?? 140.h;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.0.h, horizontal: 4.0.w),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.storeDetails,
              arguments: store.slug,
            ),
            child: Container(
              decoration: AppDecorations.cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Image ───────────────────────────────────────────
                  ClipRRect(
                    borderRadius: AppDecorations.cardRadius.copyWith(bottomLeft: Radius.zero, bottomRight: Radius.zero),
                    child: Hero(
                      tag: 'store_image_${store.id}',
                      child: CustomNetworkImage(
                        imageUrl: store.image,
                        height: effectiveImageHeight,
                        width: double.infinity,
                      ),
                    ),
                  ),

                  // ─── Details ─────────────────────────────────────────
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppSizes.h(12),
                          // Store name
                          Text(
                            store.title,
                            style: context.text.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.start,
                          ),
                          
                          // Rating
                          RatingStars(
                            rating: store.avgRating,
                            starSize: 10,
                          ),
                          
                          AppSizes.h(4),

                          // Description
                          Text(
                            store.description,
                            maxLines: 2,
                            style: context.text.bodySmall?.copyWith(
                              overflow: TextOverflow.ellipsis,
                              color: AppColors.darkGrey,
                              fontSize: 11.sp,
                            ),
                            textAlign: TextAlign.start,
                          ),
                          
                          AppSizes.h(6),

                          // Product count chip
                          CustomContainer(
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

                          AppSizes.h(6),

                          // Visit button
                          SizedBox(
                            width: double.infinity,
                            height: 32.h,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.storeDetails,
                                arguments: store.slug,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24.r),
                                ),
                                padding: EdgeInsets.zero,
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppStrings.visitStore.tr(context),
                                    style: context.text.bodySmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                  AppSizes.w(6),
                                  Container(
                                    padding: EdgeInsets.all(3.r),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                                      size: 11.r,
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
                  ),
                ],
              ),
            ),
          ),

          // ─── Logo Badge Overlap ─────────────────────────────────────
          Positioned(
            top: effectiveImageHeight - 20.h,
            right: 12.w,
            child: Container(
              padding: EdgeInsets.all(2.r),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.cardColor,
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withValues(alpha: 0.1),
                    blurRadius: 8.r,
                    offset: Offset(0, 2.h),
                  ),
                ],
              ),
              child: UserAvatar(
                radius: 20.r,
                imageUrl: store.image,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

