import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';

class OwnerPortalFunnelChartCard extends StatelessWidget {
  const OwnerPortalFunnelChartCard({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<(String, double)> rows;

  @override
  Widget build(BuildContext context) {
    final max = rows.isNotEmpty ? rows.first.$2 : 1.0;
    const stageColors = [
      AppColors.roadikYellow,
      Color(0xFFF59E0B),
      Color(0xFF38BDF8),
      Color(0xFF10B981),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.filter_alt_outlined,
                color: AppColors.roadikYellow,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final (i, row) in rows.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        row.$1,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${row.$2.toInt()}',
                        style: TextStyle(
                          color: stageColors[i % stageColors.length],
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: max > 0 ? (row.$2 / max).clamp(0.05, 1.0) : 0.05,
                      minHeight: 8,
                      backgroundColor: const Color(0xFF262C3A),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        stageColors[i % stageColors.length],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
