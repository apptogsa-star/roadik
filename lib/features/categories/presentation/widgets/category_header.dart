import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';

import '../../../../core/utils/app_colors.dart';

class CategoryHeader extends StatelessWidget {
  final String title;
  final String imageUrl;

  const CategoryHeader({
    super.key,
    required this.title,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final displayImage =
        (imageUrl.isNotEmpty &&
            !imageUrl.contains('default.png') &&
            !imageUrl.contains('placeholder'))
        ? imageUrl
        : 'https://images.unsplash.com/photo-1574634534894-89d7576c8259?q=80&w=1000&auto=format&fit=crop'; // High-quality Abaya/Fashion image

    return Column(
      children: [
        Stack(
          children: [
            // ─── Background Image ─────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              child: Stack(
                children: [
                  CustomNetworkImage(
                    imageUrl: displayImage,
                    height: 240,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  // Dark Gradient Overlay
                  Container(
                    height: 240,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.5),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── Center Welcome Text ───────────────────
            Positioned(
              top: 60, // Increased to clear status bar
              left: 20,
              right: 20,
              child: Text(
                AppStringsCatalog06.exploreOmaniAbayas.tr(context),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black45,
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),

            // ─── Filter Bar ────────────────────────────
            Positioned(
              bottom: 25,
              left: 20,
              right: 20,
              child: Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, state) {
                    final List<Classification> options = [
                      Classification(title: AppStringsCatalog01.all),
                      Classification(title: AppStringsCatalog01.topRated),
                      Classification(title: AppStringsCatalog01.nearest),
                    ];

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: options.map((item) {
                        final isSelected =
                            state.filters.sort == item.title ||
                            (item.title == AppStringsCatalog01.all &&
                                state.filters.sort.isEmpty);

                        return GestureDetector(
                          onTap: () {
                            context.read<HomeCubit>().updateSortFilter(
                              item.title == AppStringsCatalog01.all
                                  ? ''
                                  : item.title,
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              item.title,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black87,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class Classification {
  final String title;
  const Classification({required this.title});
}
