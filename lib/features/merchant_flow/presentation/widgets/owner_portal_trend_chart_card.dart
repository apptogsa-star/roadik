import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';

class OwnerPortalTrendChartCard extends StatelessWidget {
  const OwnerPortalTrendChartCard({
    super.key,
    required this.title,
    required this.rows,
    this.leadsRows = const [],
  });

  final String title;
  final List<(String, double)> rows;
  final List<(String, double)> leadsRows;

  static const Color _leadsColor = Color(0xFF38BDF8);

  String _shortDateLabel(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      final month = parts[1].length > 3 ? parts[1].substring(0, 3) : parts[1];
      return '${parts[0]} $month';
    }
    if (trimmed.length >= 10 && trimmed.contains('-')) {
      return trimmed.substring(5);
    }
    return trimmed.length > 6 ? trimmed.substring(0, 6) : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    final hasLeads = leadsRows.length == rows.length && leadsRows.isNotEmpty;

    double maxValue = 0;
    for (final r in rows) {
      if (r.$2 > maxValue) maxValue = r.$2;
    }
    if (hasLeads) {
      for (final r in leadsRows) {
        if (r.$2 > maxValue) maxValue = r.$2;
      }
    }
    final maxY = maxValue <= 0 ? 4.0 : (maxValue * 1.25).ceilToDouble();
    final yInterval = math.max(1.0, (maxY / 4).ceilToDouble());
    final xStep = rows.length <= 6
        ? 1
        : math.max(1, ((rows.length - 1) / 4).round());

    final viewsSpots = <FlSpot>[
      for (var i = 0; i < rows.length; i++) FlSpot(i.toDouble(), rows[i].$2),
    ];
    final leadsSpots = hasLeads
        ? <FlSpot>[
            for (var i = 0; i < leadsRows.length; i++)
              FlSpot(i.toDouble(), leadsRows[i].$2),
          ]
        : const <FlSpot>[];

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
              Icon(Icons.show_chart_rounded, color: activeCol, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _LegendDot(
                color: activeCol,
                label: isAr ? 'المشاهدات' : 'Views',
                textColor: c.textSecondary,
              ),
              if (hasLeads) ...[
                const SizedBox(width: 10),
                _LegendDot(
                  color: _leadsColor,
                  label: isAr ? 'العملاء' : 'Leads',
                  textColor: c.textSecondary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 175,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: math.max(0, rows.length - 1).toDouble(),
                  minY: 0,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: yInterval,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: c.border.withValues(alpha: 0.7),
                      strokeWidth: 0.8,
                      dashArray: const [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: yInterval,
                        getTitlesWidget: (value, meta) {
                          if (value > maxY) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              value.toInt().toString(),
                              style: TextStyle(
                                color: c.textMuted,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final idx = value.round();
                          if (idx < 0 || idx >= rows.length) {
                            return const SizedBox.shrink();
                          }
                          final isFirstOrLast =
                              idx == 0 || idx == rows.length - 1;
                          final isStep = idx % xStep == 0;
                          if (!isFirstOrLast && !isStep) {
                            return const SizedBox.shrink();
                          }
                          if (idx != rows.length - 1 &&
                              rows.length - 1 - idx < (xStep / 2)) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              _shortDateLabel(rows[idx].$1),
                              style: TextStyle(
                                color: c.textMuted,
                                fontSize: 9.5,
                              ),
                              maxLines: 1,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    handleBuiltInTouches: true,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => c.isDark
                          ? const Color(0xFF1F2430)
                          : const Color(0xFF111827),
                      tooltipBorderRadius: BorderRadius.circular(8),
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final idx = spot.x.round().clamp(0, rows.length - 1);
                          final isViews = spot.barIndex == 0;
                          final label = isViews
                              ? (isAr ? 'المشاهدات' : 'Views')
                              : (isAr ? 'العملاء' : 'Leads');
                          final header = spot.barIndex == 0
                              ? '${rows[idx].$1}\n'
                              : '';
                          return LineTooltipItem(
                            '$header$label: ${spot.y.toInt()}',
                            TextStyle(
                              color: isViews ? activeCol : _leadsColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: viewsSpots,
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: activeCol,
                      barWidth: 2.5,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, _) =>
                            spot.y > 0 || rows.length <= 7,
                        getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                          radius: spot.y > 0 ? 3.2 : 2,
                          color: activeCol,
                          strokeWidth: 1.5,
                          strokeColor: c.surface,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            activeCol.withValues(alpha: 0.28),
                            activeCol.withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    if (hasLeads)
                      LineChartBarData(
                        spots: leadsSpots,
                        isCurved: true,
                        preventCurveOverShooting: true,
                        color: _leadsColor,
                        barWidth: 2.2,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          checkToShowDot: (spot, _) => spot.y > 0,
                          getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                            radius: 3.2,
                            color: _leadsColor,
                            strokeWidth: 1.5,
                            strokeColor: c.surface,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              _leadsColor.withValues(alpha: 0.18),
                              _leadsColor.withValues(alpha: 0.0),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    required this.textColor,
  });

  final Color color;
  final String label;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: textColor, fontSize: 10.5)),
      ],
    );
  }
}
