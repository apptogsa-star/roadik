import 'package:roadik/core/theme/app_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CheckoutTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final Color fillColor;
  final String? errorText;
  final String? hintText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final EdgeInsetsGeometry? contentPadding;

  const CheckoutTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.fillColor,
    this.errorText,
    this.hintText,
    this.keyboardType,
    this.validator,
    this.prefixIcon,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: context.text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        labelStyle: context.text.labelSmall?.copyWith(fontSize: 12),
        hintStyle: context.text.labelSmall?.copyWith(
          fontSize: 12,
          color: Theme.of(context).hintColor,
        ),
        errorText: errorText,
        filled: true,
        fillColor: fillColor,
        prefixIcon: prefixIcon,
        contentPadding: contentPadding,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
