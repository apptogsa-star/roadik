import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/widgets/custom_avatar.dart';
import '../../../../config/routes/app_routes.dart';
import 'package:roadik/features/categories/domain/entities/category.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';

class HomeCategoryChip extends StatelessWidget {
  final List<Category> category;

  const HomeCategoryChip({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 90.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: category.length,
                itemBuilder: (context, index) {
                  final item = category[index];

                  return InkWell(
                    onTap: () {
                      context.read<HomeCubit>().selectCategory(index + 1);
                      Navigator.pushNamed(
                        context,
                        AppRoutes.categoryScreen,
                        arguments: {
                          'category_slug': item.slug.isNotEmpty
                              ? item.slug
                              : item.id,
                          'category': item.name,
                          'initialExploreFocus': 'businesses',
                        },
                      );
                    },
                    child: SizedBox(
                      width: 80.w,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleImageWithBorder(
                            isBorder: false,
                            height: 45.r,
                            width: 45.r,
                            imageUrl: category[index].image,
                          ),
                          AppSizes.h(4),
                          Text(
                            item.name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall!.copyWith(
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
