import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';

class OwnerPortalTopListingsCard extends StatelessWidget {
  const OwnerPortalTopListingsCard({super.key, required this.topListings});

  final List<Map<String, dynamic>> topListings;

  int _readInt(Map<String, dynamic> item, List<String> keys) {
    for (final k in keys) {
      final v = item[k];
      if (v is num) return v.toInt();
      if (v is String) {
        final parsed = num.tryParse(v);
        if (parsed != null) return parsed.toInt();
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    const rankColors = [
      Color(0xFFFFD700),
      Color(0xFFC0C0C0),
      Color(0xFFCD7F32),
    ];

    var maxViews = 0;
    for (final item in topListings) {
      final v = _readInt(item, const ['views_count', 'views']);
      if (v > maxViews) maxViews = v;
    }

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
              Icon(Icons.star_rounded, color: activeCol, size: 18),
              const SizedBox(width: 8),
              Text(
                AppStringsCatalog08.analyticsTopListings.tr(context),
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final (i, item) in topListings.indexed)
            Builder(
              builder: (context) {
                final views = _readInt(item, const ['views_count', 'views']);
                final leads = _readInt(item, const ['leads_count', 'leads']);
                final likes = _readInt(item, const ['likes_count', 'likes']);
                final saves = _readInt(item, const ['saves_count', 'saves']);
                final ratio = maxViews > 0
                    ? (views / maxViews).clamp(0.0, 1.0)
                    : 0.0;
                final title =
                    (item['title'] ??
                            item['name'] ??
                            item['caption'] ??
                            (isAr ? 'إعلان' : 'Listing'))
                        .toString();

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: c.isDark ? const Color(0xFF1B202B) : c.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: (i < 3 ? rankColors[i] : c.textMuted)
                                  .withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '#${i + 1}',
                              style: TextStyle(
                                color: i < 3 ? rankColors[i] : c.textSecondary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 5,
                          backgroundColor: c.border.withValues(alpha: 0.6),
                          valueColor: AlwaysStoppedAnimation<Color>(activeCol),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _MiniStat(
                            icon: Icons.visibility_rounded,
                            value: '$views',
                            color: c.textSecondary,
                            iconColor: c.textMuted,
                          ),
                          const SizedBox(width: 12),
                          _MiniStat(
                            icon: Icons.forum_rounded,
                            value: '$leads',
                            color: activeCol,
                            iconColor: activeCol,
                          ),
                          const SizedBox(width: 12),
                          _MiniStat(
                            icon: Icons.favorite_border_rounded,
                            value: '$likes',
                            color: c.textSecondary,
                            iconColor: const Color(0xFFEF4444),
                          ),
                          const SizedBox(width: 12),
                          _MiniStat(
                            icon: Icons.bookmark_border_rounded,
                            value: '$saves',
                            color: c.textSecondary,
                            iconColor: const Color(0xFF38BDF8),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.value,
    required this.color,
    required this.iconColor,
  });

  final IconData icon;
  final String value;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: iconColor),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
