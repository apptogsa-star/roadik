import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';

class OwnerPortalTopListingsCard extends StatelessWidget {
  const OwnerPortalTopListingsCard({super.key, required this.topListings});

  final List<Map<String, dynamic>> topListings;

  @override
  Widget build(BuildContext context) {
    const rankColors = [
      Color(0xFFFFD700),
      Color(0xFFC0C0C0),
      Color(0xFFCD7F32),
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
                Icons.star_rounded,
                color: AppColors.roadikYellow,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                AppStringsCatalog08.analyticsTopListings.tr(context),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final (i, item) in topListings.indexed)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1B202B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF262C3A)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: (i < 3 ? rankColors[i] : Colors.white24)
                          .withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '#${i + 1}',
                      style: TextStyle(
                        color: i < 3 ? rankColors[i] : Colors.white70,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      (item['title'] ??
                              item['name'] ??
                              item['caption'] ??
                              'إعلان')
                          .toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.visibility_rounded,
                        size: 12,
                        color: Colors.white38,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${item['views_count'] ?? item['views'] ?? 0}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.forum_rounded,
                        size: 12,
                        color: Colors.white38,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${item['leads_count'] ?? item['leads'] ?? 0}',
                        style: const TextStyle(
                          color: AppColors.roadikYellow,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
