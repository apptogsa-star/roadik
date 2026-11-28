import 'package:flutter/material.dart';

class OwnerPortalReelsShimmer extends StatelessWidget {
  const OwnerPortalReelsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: List.generate(
            4,
            (index) => Expanded(
              child: Container(
                height: 34,
                margin: EdgeInsetsDirectional.only(end: index < 3 ? 8 : 0),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < 3; i++) ...[
          Container(
            height: 130,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 106,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _placeholder(140, 16, 4),
                      const SizedBox(height: 10),
                      _placeholder(90, 12, 4),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _placeholder(50, 22, 6),
                          const SizedBox(width: 8),
                          _placeholder(60, 22, 6),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _placeholder(double width, double height, double radius) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white24,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
