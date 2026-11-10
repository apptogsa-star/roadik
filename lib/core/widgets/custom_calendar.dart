import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:roadik/core/utils/app_colors.dart';

class CustomCalendar extends StatelessWidget {
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final Function(DateTime, DateTime) onDaySelected;
  final bool Function(DateTime)? enabledDayPredicate;
  final List<dynamic> Function(DateTime)? eventLoader;
  final DateTime? firstDay;
  final DateTime? lastDay;

  const CustomCalendar({
    super.key,
    required this.focusedDay,
    required this.selectedDay,
    required this.onDaySelected,
    this.enabledDayPredicate,
    this.eventLoader,
    this.firstDay,
    this.lastDay,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TableCalendar(
        locale: 'ar',
        firstDay: firstDay ?? DateTime.now(),
        lastDay: lastDay ?? DateTime.now().add(const Duration(days: 365)),
        focusedDay: focusedDay,
        selectedDayPredicate: (day) => isSameDay(selectedDay, day),
        enabledDayPredicate: enabledDayPredicate,
        onDaySelected: onDaySelected,
        eventLoader: eventLoader,
        rowHeight: 36,
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: textTheme.titleSmall!.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 12, // صغرنا من 14 → 12
          ),
          leftChevronIcon: Icon(Icons.chevron_left, color: AppColors.primary, size: 18),
          rightChevronIcon: Icon(Icons.chevron_right, color: AppColors.primary, size: 18),
          headerPadding: const EdgeInsets.symmetric(vertical: 2),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w400,
            fontSize: 9, // صغرنا من 10 → 9
          ),
          weekendStyle: textTheme.bodySmall!.copyWith(
            color: AppColors.grey,
            fontWeight: FontWeight.w400,
            fontSize: 9, // صغرنا من 10 → 9
          ),
        ),
        calendarStyle: CalendarStyle(
          selectedDecoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: 1),
          ),
          todayTextStyle: TextStyle(color: AppColors.primary, fontSize: 11), // 13 → 11
          selectedTextStyle: const TextStyle(color: AppColors.white, fontSize: 11),
          defaultTextStyle: TextStyle(color: theme.colorScheme.onSurface, fontSize: 11),
          weekendTextStyle: const TextStyle(color: AppColors.grey, fontSize: 11),
          outsideDaysVisible: false,
          markerDecoration: const BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
          markersMaxCount: 1,
        ),
      ),
    );
  }
}
