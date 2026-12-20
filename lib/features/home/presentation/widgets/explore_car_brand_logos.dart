import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BmwLogoEmblem extends StatelessWidget {
  const BmwLogoEmblem({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 38.r,
        height: 38.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black87, width: 2.5.r),
        ),
        child: ClipOval(
          child: Column(
            children: [
              Expanded(
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Expanded(child: Container(color: const Color(0xFF0066B1))),
                    Expanded(child: Container(color: Colors.white)),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Expanded(child: Container(color: Colors.white)),
                    Expanded(child: Container(color: const Color(0xFF0066B1))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MercedesLogoEmblem extends StatelessWidget {
  const MercedesLogoEmblem({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 38.r,
        height: 38.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black87, width: 2.2.r),
        ),
        child: CustomPaint(painter: _MercedesStarPainter()),
      ),
    );
  }
}

class _MercedesStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    canvas.drawLine(center, Offset(center.dx, center.dy - radius), paint);
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.866, center.dy + radius * 0.5),
      paint,
    );
    canvas.drawLine(
      center,
      Offset(center.dx - radius * 0.866, center.dy + radius * 0.5),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
