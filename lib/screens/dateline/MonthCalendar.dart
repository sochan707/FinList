import 'package:table_calendar/table_calendar.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../models/Task.dart';
import '../../models/Subtask.dart';

class MonthCalendar extends StatelessWidget {
  final DateTime selectedDay;
  final DateTime focusedDay;
  final DateTime firstDay;
  final DateTime lastDay;

  final List<Task> Function(DateTime) getDueTasks;
  final List<Subtask> Function(DateTime) getDueSubtasks;
  final void Function(DateTime, DateTime) onDaySelected;
  final void Function(DateTime) onPageChanged;

  const MonthCalendar({
    super.key,
    required this.selectedDay,
    required this.focusedDay,
    required this.firstDay,
    required this.lastDay,
    required this.getDueTasks,
    required this.getDueSubtasks,
    required this.onDaySelected,
    required this.onPageChanged,
  });

  // ======================================= Build ========================================
  @override
  Widget build(BuildContext context) {
    return TableCalendar<Object>(
      focusedDay: focusedDay,
      firstDay: firstDay,
      lastDay: lastDay,

      eventLoader: (day) {
        return [...getDueTasks(day), ...getDueSubtasks(day)];
      },

      calendarFormat: CalendarFormat.month,
      startingDayOfWeek: StartingDayOfWeek.monday,

      daysOfWeekHeight: 34,
      daysOfWeekStyle: const DaysOfWeekStyle(
        decoration: BoxDecoration(color: AppTheme.calendarHeaderColor),

        weekdayStyle: TextStyle(
          color: AppTheme.textColor,
          fontWeight: FontWeight.bold,
        ),

        weekendStyle: TextStyle(
          color: AppTheme.textColor,
          fontWeight: FontWeight.bold,
        ),
      ),

      headerVisible: false,

      selectedDayPredicate: (day) {
        return isSameDay(selectedDay, day);
      },

      onDaySelected: onDaySelected,
      onPageChanged: onPageChanged,

      calendarStyle: const CalendarStyle(
        selectedDecoration: BoxDecoration(
          color: AppTheme.buttonColor,
          shape: BoxShape.circle,
        ),

        selectedTextStyle: TextStyle(color: AppTheme.textColor),

        todayDecoration: BoxDecoration(),
        todayTextStyle: TextStyle(
          color: AppTheme.titleColor,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.underline,
        ),

        markersMaxCount: 1,
        markerSize: 7,
        markerDecoration: BoxDecoration(
          color: AppTheme.dueColor,
          shape: BoxShape.rectangle,
        ),
      ),
    );
  }
}
