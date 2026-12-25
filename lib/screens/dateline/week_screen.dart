import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/Subtask.dart';
import '../../models/Task.dart';
import '../../theme/app_theme.dart';

class WeekScreen extends StatelessWidget {
  final DateTime selectedDay;
  final DateTime focusedDay;
  final DateTime firstDay;
  final DateTime lastDay;

  final List<Task> Function(DateTime) getTasks;
  final List<Subtask> Function(DateTime) getSubtasks;

  final void Function(DateTime, DateTime) onDaySelected;
  final void Function(DateTime) onPageChanged;

  const WeekScreen({
    super.key,
    required this.selectedDay,
    required this.focusedDay,
    required this.firstDay,
    required this.lastDay,
    required this.getTasks,
    required this.getSubtasks,
    required this.onDaySelected,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TableCalendar<Object>(
      firstDay: firstDay,
      lastDay: lastDay,
      focusedDay: focusedDay,
      calendarFormat: CalendarFormat.week,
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
      selectedDayPredicate: (day) => isSameDay(selectedDay, day),
      onDaySelected: onDaySelected,
      onPageChanged: onPageChanged,
      eventLoader: (day) => [...getTasks(day), ...getSubtasks(day)],
      headerVisible: false,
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
