import 'package:flutter/material.dart';

class OwnerPortalReportsShimmer extends StatelessWidget {
  const OwnerPortalReportsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _block(double.infinity, 110, 16),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _block(double.infinity, 90, 14)),
            const SizedBox(width: 12),
            Expanded(child: _block(double.infinity, 90, 14)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _block(double.infinity, 90, 14)),
            const SizedBox(width: 12),
            Expanded(child: _block(double.infinity, 90, 14)),
          ],
        ),
        const SizedBox(height: 14),
        _block(double.infinity, 170, 16),
        const SizedBox(height: 14),
        _block(double.infinity, 56, 12),
        const SizedBox(height: 10),
        _block(double.infinity, 56, 12),
      ],
    );
  }

  Widget _block(double width, double height, double radius) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
