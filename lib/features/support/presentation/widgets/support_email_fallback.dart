import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SupportEmailFallback extends StatelessWidget {
  const SupportEmailFallback({super.key, required this.onTap});

  final VoidCallback onTap;

  static const String email = 'support@goroadik.com';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: Text.rich(
            TextSpan(
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Icon(
                    Icons.email_outlined,
                    size: 16.sp,
                    color: Colors.grey,
                  ),
                ),
                const WidgetSpan(child: SizedBox(width: 6)),
                TextSpan(
                  text: 'أو راسلنا عبر الإيميل: $email',
                  style: TextStyle(fontSize: 11.5.sp, color: Colors.grey),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
