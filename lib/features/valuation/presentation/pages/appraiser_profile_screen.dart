import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../../../core/widgets/main_appbar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_network_image.dart';
import '../../data/models/appraiser_model.dart';

class AppraiserProfileScreen extends StatelessWidget {
  final AppraiserModel appraiser;

  const AppraiserProfileScreen({super.key, required this.appraiser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppbar(
        title: appraiser.name,
        backBtn: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header Profile Info
            Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(50.r),
                        child: CustomNetworkImage(
                          imageUrl: appraiser.profileImage,
                          width: 100.r,
                          height: 100.r,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(4.r),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.verified, color: AppColors.primary, size: 24.r),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    appraiser.name,
                    style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    appraiser.title,
                    style: context.text.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
                  ),
                ],
              ),
            ),
            AppSizes.h(24),

            // 2. Quick Stats Row
            Row(
              children: [
                _buildStatItem(context, 'التقييم', '${appraiser.rating}', Icons.star, Colors.amber),
                _buildDivider(),
                _buildStatItem(context, 'العمليات', '+${appraiser.completedCount}', Icons.check_circle, Colors.green),
                _buildDivider(),
                _buildStatItem(context, 'الوقت', appraiser.avgTime, Icons.timer, AppColors.primary),
              ],
            ),
            AppSizes.h(24),

            // 3. About
            Text('نبذة تعريفية', style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            AppSizes.h(8),
            Text(
              appraiser.about,
              style: context.text.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.5),
            ),
            AppSizes.h(24),

            // 4. Certifications
            Text('الشهادات والاعتمادات', style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            AppSizes.h(8),
            ...appraiser.certifications.map((cert) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.workspace_premium, color: AppColors.primary, size: 20.r),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          cert,
                          style: context.text.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                )),
            AppSizes.h(24),

            // 5. Coverage Map (Placeholder)
            Text('مناطق التغطية', style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            AppSizes.h(8),
            Container(
              height: 150.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.map_outlined, size: 64.r, color: Theme.of(context).dividerColor),
                  Positioned(
                    bottom: 16.h,
                    child: Text(
                      'خريطة التغطية',
                      style: context.text.labelLarge?.copyWith(color: Theme.of(context).hintColor),
                    ),
                  ),
                  Positioned(
                    child: Icon(Icons.location_on, size: 32.r, color: Colors.red),
                  ),
                ],
              ),
            ),
            AppSizes.h(24),

            // 6. Reviews
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('الآراء والتقييمات', style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                Text(
                  'عرض الكل',
                  style: context.text.labelMedium?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
            AppSizes.h(8),
            if (appraiser.reviews.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Center(
                  child: Text('لا توجد تقييمات بعد', style: context.text.bodyMedium?.copyWith(color: Theme.of(context).hintColor)),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: appraiser.reviews.length,
                itemBuilder: (context, index) {
                  final review = appraiser.reviews[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 12.h),
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(review.reviewerName, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            Row(
                              children: [
                                Icon(Icons.star, color: Colors.amber, size: 14.r),
                                SizedBox(width: 4.w),
                                Text('${review.rating}', style: context.text.labelSmall),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Text(review.date, style: context.text.labelSmall?.copyWith(color: Theme.of(context).hintColor)),
                        SizedBox(height: 8.h),
                        Text(review.comment, style: context.text.bodySmall),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: CustomButton(
            text: 'اختيار هذا المثمن',
            onPressed: () {
              // Note: Make sure the context here can reach the ValuationCubit.
              // Since this screen is pushed, it needs the cubit passed to it if not global.
              // For a simple push, we just pop with the ID.
              Navigator.pop(context, appraiser.id);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.r),
          SizedBox(height: 8.h),
          Text(value, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: 4.h),
          Text(title, style: context.text.labelSmall?.copyWith(color: Theme.of(context).hintColor)),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 40.h,
      width: 1,
      color: Colors.grey.withValues(alpha: 0.2),
    );
  }
}
