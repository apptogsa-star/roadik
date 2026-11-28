import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';

class OwnerPortalTrendChartCard extends StatelessWidget {
  const OwnerPortalTrendChartCard({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<(String, double)> rows;

  @override
  Widget build(BuildContext context) {
    final maxValue = rows
        .map((r) => r.$2)
        .fold<double>(0, (a, b) => a > b ? a : b);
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
                Icons.show_chart_rounded,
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
              const Spacer(),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.roadikYellow,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    'المشاهدات',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final row in rows) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (row.$2 > 0)
                            Text(
                              row.$2.toInt().toString(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 9.5,
                              ),
                            )
                          else
                            const SizedBox(height: 12),
                          const SizedBox(height: 4),
                          Container(
                            width: 14,
                            height: maxValue == 0
                                ? 4
                                : (row.$2 / maxValue * 70).clamp(4.0, 70.0),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: row.$2 > 0
                                    ? [
                                        AppColors.roadikYellow,
                                        AppColors.roadikYellow.withValues(
                                          alpha: 0.4,
                                        ),
                                      ]
                                    : [
                                        const Color(0xFF262C3A),
                                        const Color(0xFF262C3A),
                                      ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 24,
                            child: Text(
                              row.$1.length > 5
                                  ? row.$1.substring(row.$1.length - 2)
                                  : row.$1,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 9.5,
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
