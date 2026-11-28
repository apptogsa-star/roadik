import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/widgets/custom_button.dart';
import 'package:roadik/core/widgets/custom_text_field.dart';
import 'package:roadik/core/utils/app_toast.dart';

class AddReviewBottomSheet extends StatefulWidget {
  const AddReviewBottomSheet({super.key});

  @override
  State<AddReviewBottomSheet> createState() => _AddReviewBottomSheetState();
}

class _AddReviewBottomSheetState extends State<AddReviewBottomSheet> {
  int _selectedRating = 5;
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20.h,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            AppSizes.h(20),
            Text(
              AppStringsCatalog06.writeReviewBtnLabel.tr(context),
              style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            AppSizes.h(24),
            
            // Star Selection
            Center(
              child: Column(
                children: [
                  Text(
                    AppStringsCatalog05.rateProductLabel.tr(context),
                    style: context.text.titleSmall?.copyWith(color: theme.hintColor),
                  ),
                  AppSizes.h(12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final ratingValue = index + 1;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedRating = ratingValue),
                        child: Icon(
                          Icons.star,
                          size: 40.r,
                          color: ratingValue <= _selectedRating ? Colors.orange : theme.dividerColor,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            
            AppSizes.h(32),
            
            // Comment Field
            CustomTextField(
              controller: _commentController,
              hintText: AppStringsCatalog05.commentPlaceholder.tr(context),
              maxLines: 4,
            ),
            
            AppSizes.h(32),
            
            // Submit Button
            CustomButton(
              text: AppStringsCatalog06.submitReviewBtnLabel.tr(context),
              onPressed: () {
                // Mock submission
                Navigator.pop(context);
                AppToast.showSuccess(context, AppStringsCatalog06.reviewSubmitSuccess.tr(context));
              },
            ),
            AppSizes.h(20),
          ],
        ),
      ),
    );
  }
}
