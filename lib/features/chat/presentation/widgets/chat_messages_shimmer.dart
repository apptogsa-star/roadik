import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';

class ChatMessagesShimmer extends StatelessWidget {
  const ChatMessagesShimmer({super.key});

  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
    physics: const NeverScrollableScrollPhysics(),
    itemCount: 8,
    itemBuilder: (context, index) {
      final isRight = index.isEven;
      return Align(
        alignment: isRight ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: EdgeInsets.only(bottom: 12.h),
          child: CustomShimmer.rectangular(
            height: index % 3 == 0 ? 54.h : 38.h,
            width: index % 3 == 0 ? 0.65.sw : 0.45.sw,
            shapeBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
                bottomLeft: Radius.circular(isRight ? 16.r : 4.r),
                bottomRight: Radius.circular(isRight ? 4.r : 16.r),
              ),
            ),
          ),
        ),
      );
    },
  );
}
