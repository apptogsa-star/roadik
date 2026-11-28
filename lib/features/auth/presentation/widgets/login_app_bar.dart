import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class LoginAppBar extends StatelessWidget implements PreferredSizeWidget {
  const LoginAppBar({super.key, required this.canPop});

  final bool canPop;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    automaticallyImplyLeading: false,
    leading: canPop
        ? IconButton(
            onPressed: () => Navigator.maybePop(context),
            tooltip: AppStringsCatalog07.back.tr(context),
            padding: EdgeInsets.zero,
            icon: Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: const Color(0xFF141720),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF262C3A)),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 16.r,
              ),
            ),
          )
        : null,
    actions: [
      Padding(
        padding: EdgeInsetsDirectional.only(end: 16.w),
        child: Center(
          child: InkWell(
            onTap: () {
              final currentLang = Localizations.localeOf(context).languageCode;
              context.read<LocalizationCubit>().changeLanguage(
                currentLang == 'ar' ? 'en' : 'ar',
              );
            },
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: const Color(0xFF141720),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: const Color(0xFF262C3A)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.language_rounded,
                    size: 14.r,
                    color: AppColors.roadikYellow,
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? 'English'
                        : 'العربية',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
