import '../theme/app_theme.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';


class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? fontSize;
  final double? height;
  final double? width;
  final FontWeight? fontWeight;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.fontWeight,
    this.fontSize,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.primary;
    final resolvedTextColor = textColor ??
        ((bgColor == AppColors.roadikYellow ||
                bgColor == AppColors.secondary ||
                bgColor.computeLuminance() > 0.5)
            ? Colors.black
            : Colors.white);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: resolvedTextColor,
          padding: EdgeInsets.symmetric(
            vertical: height ?? AppSizes.p16,
            horizontal: width ?? AppSizes.p4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.r16),
            side: bgColor == Colors.white
                ? BorderSide(
              color: AppColors.primary,
              width: 1.5,
            )
                : BorderSide.none,
          ),
          elevation: 0,
        ),
        child: isLoading
            ? CircularProgressIndicator(
          color: resolvedTextColor,
          strokeWidth: 2,
        )
            : Text(
          text,
          style: context.text.bodyLarge?.copyWith(
            color: resolvedTextColor,
            fontSize: fontSize,
            fontWeight: fontWeight,
          ),
        ),
      ),
    );
  }
}
