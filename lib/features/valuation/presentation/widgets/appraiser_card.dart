import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../../../core/widgets/custom_network_image.dart';
import '../../data/models/appraiser_model.dart';
import '../pages/appraiser_profile_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/valuation_cubit.dart';

class AppraiserCard extends StatelessWidget {
  final AppraiserModel appraiser;
  final bool isSelected;
  final VoidCallback onSelect;

  const AppraiserCard({
    super.key,
    required this.appraiser,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isSelected ? AppColors.primary : Theme.of(context).dividerColor.withValues(alpha: 0.1),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.04),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(30.r),
                child: CustomNetworkImage(
                  imageUrl: appraiser.profileImage,
                  width: 60.r,
                  height: 60.r,
                  fit: BoxFit.cover,
                ),
              ),
              AppSizes.w(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appraiser.name,
                      style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      appraiser.title,
                      style: context.text.bodySmall?.copyWith(color: Theme.of(context).hintColor),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 16.r),
                        SizedBox(width: 4.w),
                        Text(
                          '${appraiser.rating}',
                          style: context.text.labelMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '(${appraiser.reviewCount} تقييم)',
                          style: context.text.labelSmall?.copyWith(color: Theme.of(context).hintColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (appraiser.isAvailableNow)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, color: Colors.green, size: 8.r),
                      SizedBox(width: 4.w),
                      Text(
                        'متاح الآن',
                        style: context.text.labelSmall?.copyWith(color: Colors.green),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          AppSizes.h(16),
          // Location
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16.r, color: Theme.of(context).hintColor),
              SizedBox(width: 4.w),
              Text(
                appraiser.location,
                style: context.text.bodySmall?.copyWith(color: Theme.of(context).hintColor),
              ),
            ],
          ),
          AppSizes.h(16),
          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final selectedId = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AppraiserProfileScreen(appraiser: appraiser),
                      ),
                    );
                    if (selectedId != null && selectedId is int) {
                      if (context.mounted) {
                        context.read<ValuationCubit>().selectAppraiser(selectedId);
                      }
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    side: BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    'عرض',
                    style: context.text.labelLarge?.copyWith(color: AppColors.primary),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: onSelect,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected ? Colors.white : AppColors.primary,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    side: isSelected ? BorderSide(color: AppColors.primary) : BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isSelected ? 'تم الاختيار' : 'اختيار',
                    style: context.text.labelLarge?.copyWith(
                      color: isSelected ? AppColors.primary : Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
