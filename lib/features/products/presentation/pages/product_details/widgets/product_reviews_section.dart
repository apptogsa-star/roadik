import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import '../../../../../../core/theme/app_theme.dart';
import '../../../../../../core/utils/app_strings.dart';
import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../core/utils/app_colors.dart';
import '../../../../data/models/product_details_model.dart';
import '../../../widgets/add_review_bottom_sheet.dart';

class ProductReviewsSection extends StatelessWidget {
  final List<ProductReview> reviews;

  const ProductReviewsSection({super.key, required this.reviews});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppStringsCatalog05.reviewsLabel.tr(context), style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: () => _showAddReviewBottomSheet(context),
              icon: Icon(Icons.rate_review_outlined, color: AppColors.primary, size: 20.r),
              label: Text(
                AppStringsCatalog06.writeReviewBtnLabel.tr(context),
                style: context.text.labelLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        AppSizes.h(12),
        if (reviews.isNotEmpty) ...[
          Builder(builder: (context) {
            final avg = reviews.isEmpty
                ? 0.0
                : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
            return Row(
              children: [
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      Icons.star_rounded,
                      color: index < avg.round() ? AppColors.secondary : Colors.grey.shade400,
                      size: 18.r,
                    );
                  }),
                ),
                AppSizes.w(8),
                Text(avg.toStringAsFixed(1), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp)),
                AppSizes.w(8),
                Text(
                  '( ${reviews.length} ${AppStringsCatalog05.reviewCountSuffix.tr(context)} )',
                  style: context.text.labelMedium?.copyWith(color: Theme.of(context).hintColor),
                ),
              ],
            );
          }),
          AppSizes.h(20),
        ],

        // Render reviews
        if (reviews.isEmpty)
          _buildEmptyState(context)
        else
          ...reviews.map((r) => _ReviewItem(
            name: (r.user?.name ?? '').isEmpty
                ? AppStringsCatalog06.anonymousUser.tr(context)
                : r.user!.name,
            date: r.at,
            avatar: r.user?.avatar,
            comment: r.comment,
            rating: r.rating,
          )),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(Icons.reviews_outlined, size: 48.r, color: AppColors.primary.withValues(alpha: 0.4)),
          AppSizes.h(16),
          Text(
            AppStringsCatalog06.noReviewsPlaceholderTitle.tr(context),
            style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          AppSizes.h(8),
          Text(
            AppStringsCatalog06.noReviewsPlaceholderDesc.tr(context),
            style: context.text.bodySmall?.copyWith(color: Theme.of(context).hintColor),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showAddReviewBottomSheet(BuildContext context) {
    // We will implement the Bottom Sheet in the next step
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddReviewBottomSheet(),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final String name;
  final String date;
  final String? avatar;
  final String comment;
  final int rating;

  const _ReviewItem({
    required this.name,
    required this.date,
    this.avatar,
    required this.comment,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.0.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20.r,
            backgroundImage: avatar != null && avatar!.isNotEmpty
                ? NetworkImage(avatar!)
                : null,
            child: avatar == null || avatar!.isEmpty
                ? Icon(Icons.person, size: 24.r, color: Colors.grey)
                : null,
          ),
          AppSizes.w(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name, style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                    Text(date, style: context.text.labelSmall?.copyWith(color: Theme.of(context).hintColor)),
                  ],
                ),
                AppSizes.h(4),
                Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      Icons.star,
                      color: index < rating ? Colors.orange : Theme.of(context).dividerColor,
                      size: 14.r,
                    ),
                  ),
                ),
                AppSizes.h(8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(CupertinoIcons.chat_bubble_text, color: Theme.of(context).primaryColor, size: 18.r),
                    AppSizes.w(8),
                    Expanded(
                      child: Text(
                        '"$comment"',
                        style: context.text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
