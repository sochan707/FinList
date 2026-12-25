import 'package:flutter/widgets.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../models/Task.dart';
import '../services/task_service.dart';

class MonthCalendar extends StatefulWidget {
  const MonthCalendar({super.key});

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();
  final TaskService taskService = TaskService();

  // ===================================== Function ======================================

  List<Task> getDueTasks(DateTime day) {
    List<Task> dueTasks = [];

    for (Task t in taskService.tasks) {
      if (t.deadline != null && isSameDay(t.deadline, day)) {
        dueTasks.add(t);
      }
    }

    return dueTasks;
  }

  // ======================================= Build ========================================
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          TableCalendar<Task>(
            focusedDay: focusedDay,
            firstDay: DateTime(selectedDay.year - 10),
            lastDay: DateTime(selectedDay.year + 10),

            eventLoader: (day) {
              return getDueTasks(day);
            },

            calendarFormat: CalendarFormat.month,
            startingDayOfWeek: StartingDayOfWeek.monday,

            daysOfWeekHeight: 34,
            daysOfWeekStyle: const DaysOfWeekStyle(
              decoration: BoxDecoration(
                color: Color.fromARGB(77, 250, 174, 174),
              ),

              weekdayStyle: TextStyle(
                color: Color.fromARGB(255, 69, 55, 72),
                fontWeight: FontWeight.bold,
              ),

              weekendStyle: TextStyle(
                color: Color.fromARGB(240, 190, 81, 81),
                fontWeight: FontWeight.bold,
              ),
            ),

            headerStyle: const HeaderStyle(
              titleCentered: true,
              formatButtonVisible: false,
            ),

            selectedDayPredicate: (day) {
              return isSameDay(selectedDay, day);
            },

            onDaySelected: (selected, focused) {
              setState(() {
                selectedDay = selected;
                focusedDay = focused;
              });
            },

            onPageChanged: (focused) {
              focusedDay = focused;
            },

            calendarStyle: const CalendarStyle(
              selectedDecoration: BoxDecoration(
                color: AppTheme.buttonColor,
                shape: BoxShape.circle,
              ),

              selectedTextStyle: TextStyle(color: AppTheme.textColor),

              markersMaxCount: 1,
              markerSize: 7,
              markerDecoration: BoxDecoration(
                color: AppTheme.taskCardColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
// ======================================= Due Dot ========================================
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppTheme.taskCardColor,
                    shape: BoxShape.circle,
                  ),
                ),

                const SizedBox(width: 8),
                const Text(
                  'Due',
                  style: TextStyle(
                    color: AppTheme.textColor
                  ),
                ),

// ========================================= Today button ==========================
                const Spacer(),

                TextButton(
                  onPressed: (){
                    setState(() {
                      selectedDay = DateTime.now();
                      focusedDay = selectedDay;
                    });
                  }, 
                  child: const Text(
                    'Today',
                    style:  TextStyle(
                      color: AppTheme.titleColor,
                      fontWeight: FontWeight.bold
                    ),
                  )
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                MaterialLocalizations.of(context)
                    .formatMediumDate(selectedDay),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.titleColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
