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
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 4),
      padding: const EdgeInsets.all(14),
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
                Icons.tune_rounded,
                size: 16,
                color: AppColors.roadikYellow,
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'تصفية متقدمة للرسائل' : 'Advanced Filters',
                style: const TextStyle(
                  color: Colors.white,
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
            style: const TextStyle(
              color: Colors.white70,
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
            style: const TextStyle(
              color: Colors.white70,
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
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      selected: selected,
      selectedColor: AppColors.roadikYellow,
      backgroundColor: const Color(0xFF1B202B),
      labelStyle: TextStyle(
        color: selected ? Colors.black : Colors.white70,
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
