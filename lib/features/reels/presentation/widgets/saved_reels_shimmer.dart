import 'package:flutter/material.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';

class SavedReelsShimmer extends StatelessWidget {
  const SavedReelsShimmer({super.key});

  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: 5,
    itemBuilder: (_, _) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const CustomShimmer.rectangular(width: 52, height: 68),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const CustomShimmer.rectangular(
                    height: 14,
                    width: 140,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const CustomShimmer.rectangular(height: 10, width: 80),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
