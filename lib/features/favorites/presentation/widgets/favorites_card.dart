import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:roadik/features/favorites/data/models/favorite_store_model.dart';
import '../cubit/favorites_cubit.dart';
import '../../../../config/routes/app_routes.dart';
import 'package:roadik/core/theme/app_decorations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/rating_stars.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FavoritesCard extends StatelessWidget {
  final FavoriteStore store;

  const FavoritesCard({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
      child: Stack(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.storeDetails,
                arguments: store.storeId.toString(),
              );
            },
            child: Container(
              decoration: AppDecorations.cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: AppDecorations.cardRadius.copyWith(bottomLeft: Radius.zero, bottomRight: Radius.zero),
                    child: CustomNetworkImage(
                      imageUrl: store.storeImage,
                      height: 130.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.storeName,
                          style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        AppSizes.h(4),
                        // Add rating if available in the model, or use placeholder as per previous cards
                        const RatingStars(rating: 4.9, starSize: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 8.h,
            left: 8.w,
            child: GestureDetector(
              onTap: () {
                context.read<FavoritesCubit>().removeFromFavorites(store.storeId);
              },
              child: CircleAvatar(
                radius: 16.r,
                backgroundColor: theme.cardColor.withValues(alpha: 0.9),
                child: Icon(
                  CupertinoIcons.heart_solid,
                  color: AppColors.primary,
                  size: 18.r,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

