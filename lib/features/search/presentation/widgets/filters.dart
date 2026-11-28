import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';

class HomeClassifications extends StatelessWidget {
  const HomeClassifications({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final List<Classification> classifications = [
          Classification(icon: Icons.clear_all, title: AppStringsCatalog01.all),
          Classification(icon: Icons.star, title: AppStringsCatalog01.topRated),
          Classification(
            icon: Icons.location_on,
            title: AppStringsCatalog01.nearest,
          ),
          Classification(
            icon: Icons.monetization_on,
            title: AppStringsCatalog01.cheapest,
          ),
        ];

        return Container(
          height: 45,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: classifications.length,
            itemBuilder: (context, index) {
              final item = classifications[index];
              final isSelected =
                  state.filters.sort == item.title ||
                  (index == 0 && state.filters.sort.isEmpty);

              return InkWell(
                onTap: () {
                  context.read<HomeCubit>().updateSortFilter(item.title);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  margin: const EdgeInsets.only(right: 8, bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.grey[300]!,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        color: isSelected ? Colors.white : Colors.grey[600],
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.title,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class Classification {
  final IconData icon;
  final String title;
  const Classification({required this.icon, required this.title});
}
