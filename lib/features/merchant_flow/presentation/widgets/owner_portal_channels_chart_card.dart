import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';

class OwnerPortalChannelsChartCard extends StatelessWidget {
  const OwnerPortalChannelsChartCard({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<(String, double)> rows;

  @override
  Widget build(BuildContext context) {
    final total = rows.fold<double>(0, (a, b) => a + b.$2);
    final channelColors = {
      'chat': const Color(0xFF38BDF8),
      'phone': AppColors.roadikYellow,
      'whatsapp': const Color(0xFF10B981),
    };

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
                Icons.pie_chart_outline_rounded,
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
          // Segmented Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  for (final row in rows)
                    if (row.$2 > 0)
                      Expanded(
                        flex: ((row.$2 / (total == 0 ? 1 : total)) * 100)
                            .toInt()
                            .clamp(1, 100),
                        child: Container(
                          color:
                              channelColors[row.$1.toLowerCase()] ??
                              AppColors.roadikYellow,
                        ),
                      ),
                  if (total == 0)
                    Expanded(child: Container(color: const Color(0xFF262C3A))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Channel Legend & Breakdown
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final row in rows)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            channelColors[row.$1.toLowerCase()] ??
                            Colors.white70,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_channelLabel(row.$1)}: ${row.$2.toInt()} (${total > 0 ? ((row.$2 / total) * 100).toInt() : 0}%)',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _channelLabel(String channel) => switch (channel.toLowerCase()) {
    'chat' => 'المحادثات',
    'phone' => 'اتصال الهاتف',
    'whatsapp' => 'واتساب',
    _ => channel,
  };
}
