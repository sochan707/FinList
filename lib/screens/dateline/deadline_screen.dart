import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'MonthCalendar.dart';
import 'week_screen.dart';

import 'package:table_calendar/table_calendar.dart';

import '../../models/Task.dart';
import '../../models/Subtask.dart';
import '../../services/task_service.dart';
import '../../widgets/Deadline_task.dart';

class DeadlineScreen extends StatefulWidget {
  final TaskService taskService;

  const DeadlineScreen({super.key, required this.taskService});

  @override
  State<DeadlineScreen> createState() => _DeadlineScreenState();
}

class _DeadlineScreenState extends State<DeadlineScreen> {
  bool isWeek = false;
  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();

  final DateTime firstDay = DateTime(DateTime.now().year - 10);
  final DateTime lastDay = DateTime(DateTime.now().year + 10, 12, 31);

  // ======================================= function =======================================
  void selectWeek() {
    setState(() {
      isWeek = true;
    });
  }

  void selectMonth() {
    setState(() {
      isWeek = false;
    });
  }

  List<Task> getDueTasks(DateTime day) {
    List<Task> dueTasks = [];

    for (Task task in widget.taskService.tasks) {
      if (task.deadline != null && isSameDay(task.deadline, day)) {
        dueTasks.add(task);
      }
    }

    return dueTasks;
  }

  List<Subtask> getDueSubtasks(DateTime day) {
    List<Subtask> dueSubtasks = [];

    for (Task task in widget.taskService.tasks) {
      for (Subtask subtask in task.subtasks) {
        if (subtask.deadline != null && isSameDay(subtask.deadline, day)) {
          dueSubtasks.add(subtask);
        }
      }
    }

    return dueSubtasks;
  }

  void selectDate(DateTime selected, DateTime focused) {
    setState(() {
      selectedDay = selected;
      focusedDay = focused;
    });
  }

  void changeCalendar(int direction) {
    DateTime newDate;

    if (isWeek) {
      // Move forward or backward by seven days.
      newDate = DateTime(
        focusedDay.year,
        focusedDay.month,
        focusedDay.day + (direction * 7),
      );
    } else {
      // Move forward or backward by one month.
      newDate = DateTime(focusedDay.year, focusedDay.month + direction);
    }

    // Stop at the first or last allowed date.
    if (newDate.isBefore(firstDay)) newDate = firstDay;
    if (newDate.isAfter(lastDay)) newDate = lastDay;

    setState(() {
      focusedDay = newDate;
    });
  }

  void changePage(DateTime focused) {
    setState(() {
      focusedDay = focused;
    });
  }

  void goToToday() {
    final today = DateTime.now();
    selectDate(today, today);
  }

  Widget buildTaskList() {
    final tasks = getDueTasks(selectedDay);
    final subtasks = getDueSubtasks(selectedDay);

    if (tasks.isEmpty && subtasks.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          "No deadline on this day",
          style: TextStyle(color: AppTheme.textColor),
        ),
      );
    }

    return Column(
      children: [
        for (Task t in tasks)
          DeadlineTask(
            title: t.title,
            isCompleted: t.status == Status.DONE,
            onChanged: (checked) {
              setState(() {
                if (checked == true) {
                  t.status = Status.DONE;
                } else {
                  t.status = Status.TODO;
                }
              });
            },
          ),

        for (Subtask subtask in subtasks)
          DeadlineTask(
            title: subtask.title,
            isCompleted: subtask.isCompleted,
            onChanged: (checked) {
              setState(() {
                subtask.isCompleted = checked == true;
              });
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            const Text(
              'Today',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.titleColor,
              ),
            ),

            const SizedBox(height: 16),

            // Week | Month toggle bar
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: selectWeek,
                      style: TextButton.styleFrom(
                        backgroundColor: isWeek
                            ? AppTheme.buttonColor
                            : Colors.transparent,
                        padding: const EdgeInsets.only(top: 18, bottom: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        overlayColor: Colors.transparent,
                      ),
                      child: const Text(
                        'Week',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.titleColor,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: selectMonth,
                      style: TextButton.styleFrom(
                        backgroundColor: !isWeek
                            ? AppTheme.buttonColor
                            : Colors.transparent,
                        padding: const EdgeInsets.only(top: 18, bottom: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        overlayColor: Colors.transparent,
                      ),
                      child: const Text(
                        'Month',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.titleColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            changeCalendar(-1);
                          },
                          icon: const Icon(Icons.chevron_left),
                          color: AppTheme.textColor,
                          tooltip: 'Previous',
                        ),
                        Expanded(
                          child: Text(
                            MaterialLocalizations.of(context)
                                .formatMonthYear(focusedDay)
                                .toLowerCase(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.titleColor,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            changeCalendar(1);
                          },
                          icon: const Icon(Icons.chevron_right),
                          color: AppTheme.textColor,
                          tooltip: 'Next',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Material gives the checkbox rows a surface for tap effects.
                    Material(
                      color: AppTheme.background,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: const BorderSide(color: AppTheme.textColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),

                          // Only the calendar changes between Week and Month.
                          if (isWeek)
                            WeekScreen(
                              selectedDay: selectedDay,
                              focusedDay: focusedDay,
                              firstDay: firstDay,
                              lastDay: lastDay,
                              getTasks: getDueTasks,
                              getSubtasks: getDueSubtasks,
                              onDaySelected: selectDate,
                              onPageChanged: changePage,
                            )
                          else
                            MonthCalendar(
                              selectedDay: selectedDay,
                              focusedDay: focusedDay,
                              firstDay: firstDay,
                              lastDay: lastDay,
                              getDueTasks: getDueTasks,
                              getDueSubtasks: getDueSubtasks,
                              onDaySelected: selectDate,
                              onPageChanged: changePage,
                            ),

                          // Shared Due legend and Today button.
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.dueColor,
                                    shape: BoxShape.rectangle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Due',
                                  style: TextStyle(color: AppTheme.textColor),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: goToToday,
                                  child: const Text(
                                    'Today',
                                    style: TextStyle(
                                      color: AppTheme.titleColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(),
                          ),

                          // Shared selected-date heading.
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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

                          // Shared task and subtask list.
                          buildTaskList(),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
