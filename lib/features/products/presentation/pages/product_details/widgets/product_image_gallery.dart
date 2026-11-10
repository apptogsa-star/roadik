import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import '../../../../../../core/widgets/custom_network_image.dart';

class ProductImageGallery extends StatelessWidget {
  final List<String> imageUrls;
  final int selectedImageIndex;
  final Function(int) onImageSelected;

  const ProductImageGallery({
    super.key,
    required this.imageUrls,
    required this.selectedImageIndex,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Thumbnails Column
        Expanded(
          flex: 1,
          child: SizedBox(
            height: 380.h,
            child: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: imageUrls.length > 4 ? 4 : imageUrls.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => onImageSelected(index),
                  child: Container(
                    height: 84.h,
                    margin: EdgeInsets.only(bottom: 14.h),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: selectedImageIndex == index ? theme.primaryColor : Colors.transparent,
                        width: 2.r,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18.r),
                      child: CustomNetworkImage(
                        imageUrl: imageUrls[index],
                        fit: BoxFit.cover,
                        height: 84.h,
                        width: double.infinity,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        AppSizes.w(12),
        // Main Image Container
        Expanded(
          flex: 4,
          child: Container(
            height: 380.h,
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24.r),
                  child: CustomNetworkImage(
                    imageUrl: imageUrls[selectedImageIndex],
                    fit: BoxFit.contain,
                    height: 380.h,
                    width: double.infinity,
                  ),
                ),
                // Dots Indicator
                Positioned(
                  bottom: 12.h,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      imageUrls.length,
                      (index) => Container(
                        margin: EdgeInsets.symmetric(horizontal: 4.w),
                        width: selectedImageIndex == index ? 22.w : 8.w,
                        height: 8.h,
                        decoration: BoxDecoration(
                          color: selectedImageIndex == index ? theme.primaryColor : theme.hintColor.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
