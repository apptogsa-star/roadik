import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/home/data/models/home_coupon.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/features/home/presentation/utils/home_navigation.dart';

class HomeSectionBrandCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool fullWidth;

  const HomeSectionBrandCard({
    super.key,
    required this.item,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final action = HomeSectionItem.fromJson(item);
        if (action.actionType.isNotEmpty && action.actionValue.isNotEmpty) {
          handleHomeAction(
            context,
            actionType: action.actionType,
            actionValue: action.actionValue,
          );
          return;
        }
        final slug = item['slug']?.toString();
        if (slug != null && slug.isNotEmpty) {
          handleHomeAction(context, actionType: 'brand', actionValue: slug);
        }
      },
      child: Container(
        width: fullWidth ? double.infinity : 100.w,
        margin: fullWidth ? EdgeInsets.only(bottom: 12.h) : null,
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52.r,
              height: 52.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item['logo'] == null
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : Colors.grey.shade50,
                border: Border.all(color: Colors.grey.shade100, width: 1),
                image: item['logo'] != null
                    ? DecorationImage(
                        image: NetworkImage(item['logo'].toString()),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: item['logo'] == null
                  ? Center(
                      child: Text(
                        (item['name']?.toString() ?? ' ')
                            .substring(0, 1)
                            .toUpperCase(),
                        style: context.text.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : null,
            ),
            AppSizes.h(8),
            Text(
              item['name']?.toString() ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeSectionCouponCard extends StatefulWidget {
  final HomeCoupon coupon;
  final bool fullWidth;

  const HomeSectionCouponCard({
    super.key,
    required this.coupon,
    required this.fullWidth,
  });

  @override
  State<HomeSectionCouponCard> createState() => _HomeSectionCouponCardState();
}

class _HomeSectionCouponCardState extends State<HomeSectionCouponCard> {
  bool _isCopied = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coupon = widget.coupon;
    if (coupon.code.isEmpty) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () async {
        final copiedMessage = AppStringsCatalog06.couponCopied.tr(context);
        await Clipboard.setData(ClipboardData(text: coupon.code));
        if (!mounted) return;
        AppToast.showSuccess(this.context, copiedMessage);
        setState(() => _isCopied = true);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => _isCopied = false);
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: widget.fullWidth ? double.infinity : 130.w,
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: _isCopied
                ? Colors.green.withValues(alpha: 0.5)
                : theme.dividerColor.withValues(alpha: 0.08),
            width: _isCopied ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isCopied
                  ? Colors.green.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(2.r),
                  decoration: BoxDecoration(
                    color: (_isCopied ? Colors.green : AppColors.primary)
                        .withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isCopied ? Icons.check_circle : Icons.local_offer_outlined,
                    color: _isCopied ? Colors.green : AppColors.primary,
                    size: 16.r,
                  ),
                ),
                AppSizes.w(6),
                Flexible(
                  child: Text(
                    coupon.discountLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: _isCopied ? Colors.green : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            AppSizes.h(8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                coupon.code,
                maxLines: 1,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _isCopied ? Colors.green : theme.hintColor,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            AppSizes.h(8),
            Text(
              _isCopied
                  ? AppStringsCatalog06.couponCopied.tr(context)
                  : AppStringsCatalog06.copy.tr(context),
              style: context.text.labelSmall?.copyWith(
                color: _isCopied ? Colors.green : AppColors.primary,
                fontWeight: FontWeight.bold,
                decoration: _isCopied ? null : TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
