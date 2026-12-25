import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/Subtask.dart';
import '../../models/Task.dart';
import '../../services/task_service.dart';
import '../../theme/app_theme.dart';

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();
  final TaskService shareTaskService = TaskService();

  List<Task> getTasks(DateTime day) {
    List<Task> list = [];
    for (Task t in shareTaskService.tasks) {
      if (t.deadline != null && isSameDay(t.deadline, day)) {
        list.add(t);
      }
    }
    return list;
  }

  List<Subtask> getSubtasks(DateTime day) {
    List<Subtask> list = [];
    for (Task t in shareTaskService.tasks) {
      for (Subtask s in t.subtasks) {
        if (s.deadline != null && isSameDay(s.deadline, day)) list.add(s);
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final tasks = getTasks(selectedDay);
    final subtasks = getSubtasks(selectedDay);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration( borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.textColor),),
      child: Column(
        children: [
          TableCalendar(
            firstDay: DateTime(2020),
            lastDay: DateTime(2035),
            focusedDay: focusedDay,
            calendarFormat: CalendarFormat.week,
            startingDayOfWeek: StartingDayOfWeek.monday,
            selectedDayPredicate: (day) => isSameDay(selectedDay, day),
            onDaySelected: (selected, focused) => setState(() {
              selectedDay = selected;
              focusedDay = focused;
            }),
            eventLoader: (day) => [...getTasks(day), ...getSubtasks(day)], headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            calendarStyle: const CalendarStyle(
              selectedDecoration: BoxDecoration(color: AppTheme.buttonColor,shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: AppTheme.taskCardColor,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: AppTheme.buttonColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Divider(),
          if (tasks.isEmpty && subtasks.isEmpty)
            const Text(
              'No deadline on this day',
              style: TextStyle(color: AppTheme.textColor),
            )
          else
            Expanded(
              child: ListView(
                children: [
                  for (Task t in tasks)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.taskCardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.circle, size: 8, color: AppTheme.buttonColor),
                          const SizedBox(width: 10),
                          Text(
                            t.title,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppTheme.titleColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (Subtask s in subtasks)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.taskCardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.circle, size: 8, color: AppTheme.textColor),
                          const SizedBox(width: 10),
                          Text(
                            s.title,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppTheme.textColor,
                            ),
                          ),
                        ],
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
