import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AuthBrandLogo extends StatelessWidget {
  final double? size;

  const AuthBrandLogo({super.key, this.size});

  @override
  Widget build(BuildContext context) {
    final double iconDim = size ?? 44.h;

    // Official Roadik Yellow Vector Lockup (identical to goroadik.com header)
    // Crisp, perfectly transparent, zero halos, zero shadows
    return Image.asset(
      'assets/images/branding/roadik_logo_yellow.png',
      height: iconDim,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}
