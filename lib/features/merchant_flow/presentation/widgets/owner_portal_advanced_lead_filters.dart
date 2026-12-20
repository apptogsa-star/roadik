import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';

class OwnerPortalAdvancedLeadFilters extends StatelessWidget {
  const OwnerPortalAdvancedLeadFilters({
    super.key,
    required this.isArabic,
    required this.source,
    required this.channel,
    required this.onSourceChanged,
    required this.onChannelChanged,
    required this.onReset,
  });

  final bool isArabic;
  final String source;
  final String channel;
  final ValueChanged<String> onSourceChanged;
  final ValueChanged<String> onChannelChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 4),
      padding: const EdgeInsets.all(14),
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
                Icons.tune_rounded,
                size: 16,
                color: activeCol,
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'تصفية متقدمة للرسائل' : 'Advanced Filters',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (source != 'all' || channel != 'all')
                GestureDetector(
                  onTap: onReset,
                  child: Text(
                    isArabic ? 'مسح' : 'Reset',
                    style: const TextStyle(
                      color: AppColors.roadikRed,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isArabic ? 'المصدر (من):' : 'Source:',
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final (value, label) in [
                ('all', isArabic ? 'أي مكان' : 'Anywhere'),
                ('reel', 'Reel'),
                ('profile', 'Profile'),
              ])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: _filterChip(
                    c: c,
                    activeCol: activeCol,
                    label: label,
                    selected: source == value,
                    onSelected: () => onSourceChanged(value),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isArabic ? 'طريقة التواصل:' : 'Contact Channel:',
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (value, label) in [
                  ('all', isArabic ? 'أي وسيلة' : 'Any'),
                  ('chat', isArabic ? 'المحادثة' : 'Chat'),
                  ('whatsapp', isArabic ? 'واتساب' : 'WhatsApp'),
                  ('phone', isArabic ? 'اتصال' : 'Phone'),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: _filterChip(
                      c: c,
                      activeCol: activeCol,
                      label: label,
                      selected: channel == value,
                      onSelected: () => onChannelChanged(value),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required RoadikThemeColors c,
    required Color activeCol,
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    final activeFg = c.isDark ? Colors.black : Colors.white;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      selected: selected,
      selectedColor: activeCol,
      backgroundColor: c.isDark ? const Color(0xFF1B202B) : c.chipBg,
      labelStyle: TextStyle(
        color: selected ? activeFg : c.textSecondary,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      showCheckmark: false,
      onSelected: (value) {
        if (value) onSelected();
      },
    );
  }
}
