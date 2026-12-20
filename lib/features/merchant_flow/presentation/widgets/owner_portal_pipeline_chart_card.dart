import 'package:flutter/material.dart';
import '../portal_lead_status.dart';
import 'package:roadik/core/utils/app_colors.dart';

class OwnerPortalPipelineChartCard extends StatelessWidget {
  const OwnerPortalPipelineChartCard({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<(String, double)> rows;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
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
                Icons.alt_route_rounded,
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
          const SizedBox(height: 12),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: portalLeadStatusColor(row.$1),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 90,
                    child: Text(
                      portalLeadStatusText(row.$1),
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: row.$2 > 0 ? (row.$2 / 10).clamp(0.1, 1.0) : 0,
                        minHeight: 6,
                        backgroundColor: c.border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          portalLeadStatusColor(row.$1),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${row.$2.toInt()}',
                    style: TextStyle(
                      color: portalLeadStatusColor(row.$1),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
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
