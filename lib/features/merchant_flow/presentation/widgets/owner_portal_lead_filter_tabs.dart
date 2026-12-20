import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'owner_portal_advanced_lead_filters.dart';

class OwnerPortalLeadFilterTabs extends StatelessWidget {
  const OwnerPortalLeadFilterTabs({
    super.key,
    required this.isArabic,
    required this.resultCount,
    required this.status,
    required this.source,
    required this.channel,
    required this.showAdvanced,
    required this.onStatusChanged,
    required this.onSourceChanged,
    required this.onChannelChanged,
    required this.onAdvancedChanged,
    required this.onResetAdvanced,
  });

  final bool isArabic;
  final int resultCount;
  final String status;
  final String source;
  final String channel;
  final bool showAdvanced;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String> onSourceChanged;
  final ValueChanged<String> onChannelChanged;
  final ValueChanged<bool> onAdvancedChanged;
  final VoidCallback onResetAdvanced;

  @override
  Widget build(BuildContext context) {
    final allLabel = isArabic
        ? (resultCount > 0 ? 'الكل $resultCount' : 'الكل')
        : (resultCount > 0 ? 'All $resultCount' : 'All');
    final filters = [
      ('all', allLabel),
      ('new', isArabic ? 'قيد الانتظار' : 'Pending'),
      ('contacted', isArabic ? 'تم الرد' : 'Replied'),
      ('negotiating', isArabic ? 'قيد النقاش' : 'Negotiating'),
      ('won', isArabic ? 'تمت الصفقة' : 'Deal Won'),
      ('lost', isArabic ? 'لم تتم الصفقة' : 'Lost'),
      ('spam', isArabic ? 'بريد مزعج' : 'Spam'),
    ];
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    final activeFg = c.isDark ? Colors.black : Colors.white;
    final hasAdvancedFilters = source != 'all' || channel != 'all';
    final advancedActive = showAdvanced || hasAdvancedFilters;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (id, label) in filters)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: status == id,
                    selectedColor: activeCol,
                    backgroundColor: c.surface,
                    labelStyle: TextStyle(
                      color: status == id ? activeFg : c.textSecondary,
                      fontSize: 12,
                      fontWeight: status == id
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: status == id ? activeCol : c.border,
                      ),
                    ),
                    showCheckmark: false,
                    onSelected: (selected) {
                      if (selected && status != id) onStatusChanged(id);
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ActionChip(
                  avatar: Icon(
                    showAdvanced
                        ? Icons.tune_rounded
                        : Icons.filter_list_rounded,
                    size: 14,
                    color: advancedActive ? activeFg : activeCol,
                  ),
                  label: Text(
                    isArabic ? 'مزيد من الفلاتر' : 'More Filters',
                    style: TextStyle(
                      color: advancedActive ? activeFg : c.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: advancedActive ? activeCol : c.surface,
                  side: BorderSide(
                    color: advancedActive ? activeCol : c.border,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onPressed: () => onAdvancedChanged(!showAdvanced),
                ),
              ),
            ],
          ),
        ),
        if (showAdvanced)
          OwnerPortalAdvancedLeadFilters(
            isArabic: isArabic,
            source: source,
            channel: channel,
            onSourceChanged: onSourceChanged,
            onChannelChanged: onChannelChanged,
            onReset: onResetAdvanced,
          ),
      ],
    );
  }
}
