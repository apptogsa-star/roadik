import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/checkout/presentation/cubit/checkout_state.dart';
import 'package:roadik/features/checkout/presentation/widgets/checkout_text_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CheckoutCustomerInfoSection extends StatelessWidget {
  final CheckoutState state;
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final bool Function(String) isPhoneValid;
  final bool Function(String) isEmailValid;

  const CheckoutCustomerInfoSection({
    super.key,
    required this.state,
    required this.firstNameController,
    required this.lastNameController,
    required this.phoneController,
    required this.emailController,
    required this.isPhoneValid,
    required this.isEmailValid,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fillColor = theme.dividerColor.withValues(alpha: 0.05);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CheckoutTextField(
                controller: firstNameController,
                label: AppStrings.firstName.tr(context),
                fillColor: fillColor,
                errorText: state.validationErrors?['first_name']?.first,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppStrings.requiredField.tr(context);
                  }
                  if (value.trim().length < 2) {
                    return AppStrings.fillRequiredFields.tr(context);
                  }
                  return null;
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: CheckoutTextField(
                controller: lastNameController,
                label: AppStrings.lastName.tr(context),
                fillColor: fillColor,
                errorText: state.validationErrors?['last_name']?.first,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppStrings.requiredField.tr(context);
                  }
                  if (value.trim().length < 2) {
                    return AppStrings.fillRequiredFields.tr(context);
                  }
                  if (!RegExp(r'^[\p{L} ]+$', unicode: true).hasMatch(value.trim())) {
                    return 'يجب أن يحتوي الاسم على حروف فقط';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        TextFormField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(9),
          ],
          style: context.text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            labelStyle: context.text.labelSmall?.copyWith(fontSize: 12),
            hintStyle: context.text.labelSmall?.copyWith(fontSize: 12, color: theme.hintColor),
            labelText: AppStrings.phoneNumber.tr(context),
            hintText: '5xxxxxxxx',
            errorText: state.validationErrors?['phone']?.first,
            filled: true,
            fillColor: fillColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.phone_android, size: 18.r),
                  SizedBox(width: 4.w),
                  Text(
                    '+966',
                    style: context.text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(width: 4.w),
                  Container(
                    width: 1,
                    height: 30,
                    color: theme.dividerColor,
                  ),
                ],
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return AppStrings.requiredField.tr(context);
            }
            if (!isPhoneValid(value.trim())) {
              return AppStrings.invalidOmaniPhone.tr(context);
            }
            return null;
          },
        ),
        SizedBox(height: 16.h),
        CheckoutTextField(
          controller: emailController,
          label: '${AppStrings.email.tr(context)} (${AppStrings.optional.tr(context)})',
          fillColor: fillColor,
          keyboardType: TextInputType.emailAddress,
          errorText: state.validationErrors?['email']?.first,
          validator: (value) {
            if (value == null || value.trim().isEmpty) return null;
            if (!isEmailValid(value.trim())) {
              return AppStrings.invalidEmail.tr(context);
            }
            return null;
          },
        ),
      ],
    );
  }
}
