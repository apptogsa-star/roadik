import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'splash_car_painter.dart';

class CarHeadlightsWidget extends StatelessWidget {
  final double headlightsIntensity;
  final double speedProgress;

  const CarHeadlightsWidget({
    super.key,
    required this.headlightsIntensity,
    required this.speedProgress,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 162.w,
      height: 72.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: CarFrontSilhouettePainter(
                headlightsIntensity: headlightsIntensity,
                speedProgress: speedProgress,
              ),
            ),
          ),
          // Official Roadik Emblem on Car Front (exact icon from tachometer gauge)
          Positioned(
            top: 40.h,
            child: Image.asset(
              AppAssets.roadikEmblemWhite,
              height: 11.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for the futuristic luxury sports car and dynamic high-beam headlights
