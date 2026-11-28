import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class ProductAddToCartBar extends StatelessWidget {
  final double quantity;
  final bool isAvailable;
  final double? lineTotal;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback? onAddToCart;
  final VoidCallback? onChat;
  final VoidCallback? onCall;

  const ProductAddToCartBar({
    super.key,
    required this.quantity,
    this.isAvailable = true,
    this.lineTotal,
    required this.onIncrement,
    required this.onDecrement,
    this.onAddToCart,
    this.onChat,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFF0F131A),
        border: Border(
          top: BorderSide(
            color: const Color(0xFF262C3A),
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Phone call button
            if (onCall != null) ...[
              GestureDetector(
                onTap: onCall,
                child: Container(
                  width: 48.w,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E2430),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: const Color(0xFF262C3A),
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.phone_in_talk_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
            ],

            // Main Primary CTA: "مراسلة / اسأل عن هذا" (Roadik Yellow)
            Expanded(
              child: SizedBox(
                height: 48.h,
                child: ElevatedButton.icon(
                  onPressed: isAvailable ? (onChat ?? onAddToCart) : null,
                  icon: FaIcon(
                    FontAwesomeIcons.commentDots,
                    size: 16.sp,
                    color: Colors.black,
                  ),
                  label: Text(
                    AppStringsCatalog10.messageAdvertiser.tr(context),
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.roadikYellow,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
