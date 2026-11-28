import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_state.dart';
import 'package:roadik/features/reels/presentation/widgets/roadik_top_header.dart';
import '../widgets/demo_reel_tile.dart';
import '../widgets/my_reel_auxiliary_widgets.dart';

class MyReelsScreen extends StatefulWidget {
  const MyReelsScreen({super.key});

  @override
  State<MyReelsScreen> createState() => _MyReelsScreenState();
}

class _MyReelsScreenState extends State<MyReelsScreen> {
  DemoReelStatus? _filter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Column(
          children: [
            const RoadikTopHeader(showBack: true),
            Expanded(
              child: BlocBuilder<MerchantDemoCubit, MerchantDemoState>(
                builder: (context, state) {
                  final reels = state.reels
                      .where(
                        (reel) => _filter == null || reel.status == _filter,
                      )
                      .toList();
                  return ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                    children: [
                      Text(
                        AppStringsCatalog02.myReels.tr(context),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      DemoNotice(),
                      SizedBox(height: 14.h),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _filterChip(context, null, AppStringsCatalog02.allReels),
                            _filterChip(
                              context,
                              DemoReelStatus.published,
                              AppStringsCatalog02.publishedReels,
                            ),
                            _filterChip(
                              context,
                              DemoReelStatus.draft,
                              AppStringsCatalog02.draftReels,
                            ),
                            _filterChip(
                              context,
                              DemoReelStatus.sold,
                              AppStringsCatalog02.soldReels,
                            ),
                            _filterChip(
                              context,
                              DemoReelStatus.hidden,
                              AppStringsCatalog02.hiddenReels,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      if (state.isLoading && !state.isLoaded)
                        _buildReelsListShimmer()
                      else if (reels.isEmpty)
                        EmptyReels()
                      else
                        ...reels.map((reel) => DemoReelTile(reel: reel)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReelsListShimmer() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF141720),
      highlightColor: const Color(0xFF262C3A),
      child: Column(
        children: List.generate(
          3,
          (index) => Container(
            height: 120.h,
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip(
    BuildContext context,
    DemoReelStatus? status,
    String label,
  ) {
    final selected = _filter == status;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8.w),
      child: ChoiceChip(
        label: Text(label.tr(context)),
        selected: selected,
        onSelected: (_) => setState(() => _filter = status),
        selectedColor: AppColors.roadikYellow,
        backgroundColor: const Color(0xFF14171E),
        labelStyle: TextStyle(
          color: selected ? Colors.black : Colors.white70,
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: Color(0xFF262C3A)),
        showCheckmark: false,
      ),
    );
  }
}
