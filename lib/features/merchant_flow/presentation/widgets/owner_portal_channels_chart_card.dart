import 'package:fl_chart/fl_chart.dart';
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

  Color _colorForChannel(String raw, int index, Color activeCol) {
    final lower = raw.trim().toLowerCase();
    if (lower.contains('chat') || lower.contains('محادث')) {
      return const Color(0xFF38BDF8);
    }
    if (lower.contains('whatsapp') || lower.contains('واتس')) {
      return const Color(0xFF10B981);
    }
    if (lower.contains('phone') ||
        lower.contains('call') ||
        lower.contains('هاتف') ||
        lower.contains('اتصال')) {
      return activeCol;
    }
    final fallback = [
      const Color(0xFF38BDF8),
      activeCol,
      const Color(0xFF10B981),
      const Color(0xFFA855F7),
    ];
    return fallback[index % fallback.length];
  }

  String _channelLabel(String channel, bool isAr) =>
      switch (channel.trim().toLowerCase()) {
        'chat' => isAr ? 'المحادثة' : 'Chat',
        'phone' => isAr ? 'اتصال الهاتف' : 'Phone',
        'whatsapp' => isAr ? 'واتساب' : 'WhatsApp',
        _ => channel,
      };

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    final total = rows.fold<double>(0, (a, b) => a + b.$2);

    final sections = <PieChartSectionData>[
      if (total <= 0)
        PieChartSectionData(
          value: 1,
          color: c.border,
          radius: 16,
          showTitle: false,
        )
      else
        for (final (i, row) in rows.indexed)
          if (row.$2 > 0)
            PieChartSectionData(
              value: row.$2,
              color: _colorForChannel(row.$1, i, activeCol),
              radius: 18,
              showTitle: false,
            ),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.pie_chart_outline_rounded,
                color: activeCol,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sections: sections,
                        centerSpaceRadius: 34,
                        sectionsSpace: sections.length > 1 ? 2 : 0,
                        startDegreeOffset: -90,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${total.toInt()}',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isAr ? 'الإجمالي' : 'Total',
                          style: TextStyle(color: c.textMuted, fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, row) in rows.indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: _colorForChannel(row.$1, i, activeCol),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _channelLabel(row.$1, isAr),
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${row.$2.toInt()}',
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _colorForChannel(
                                  row.$1,
                                  i,
                                  activeCol,
                                ).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${total > 0 ? ((row.$2 / total) * 100).round() : 0}%',
                                style: TextStyle(
                                  color: _colorForChannel(row.$1, i, activeCol),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
