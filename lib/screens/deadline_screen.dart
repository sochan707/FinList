import 'package:flutter/material.dart';
import '../models/Subtask.dart';
import '../models/Task.dart';
import '../services/task_service.dart';
import '../theme/app_theme.dart';
import '../widgets/week_widget.dart';

class DeadlineScreen extends StatefulWidget {
  const DeadlineScreen({super.key});

  @override
  State<DeadlineScreen> createState() => _DeadlineScreenState();
}

class _DeadlineScreenState extends State<DeadlineScreen> {
  final TaskService taskService = shareTaskService;
  late DateTime selectedDate;
  late DateTime weekStart;

  final List<String> shortDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final List<String> shortMonths = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun',
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
  ];

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    weekStart = getMonday(selectedDate);
  }

  DateTime getMonday(DateTime date) {
    return DateTime(date.year, date.month, date.day - (date.weekday - 1));
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<Task> getTasksForDate(DateTime day) {
    List<Task> result = [];
    for (Task task in taskService.tasks) {
      if (task.deadline != null && isSameDay(task.deadline!, day)) {
        result.add(task);
      }
    }
    return result;
  }

  List<Subtask> getSubtasksForDate(DateTime day) {
    List<Subtask> result = [];
    for (Task task in taskService.tasks) {
      for (Subtask sub in task.subtasks) {
        if (sub.deadline != null && isSameDay(sub.deadline!, day)) {
          result.add(sub);
        }
      }
    }
    return result;
  }

  void previousWeek() {
    setState(() {
      weekStart = weekStart.subtract(const Duration(days: 7));
      selectedDate = weekStart;
    });
  }

  void nextWeek() {
    setState(() {
      weekStart = weekStart.add(const Duration(days: 7));
      selectedDate = weekStart;
    });
  }

  void selectDate(DateTime day) {
    setState(() {
      selectedDate = day;
    });
  }

  void jumpToToday() {
    setState(() {
      selectedDate = DateTime.now();
      weekStart = getMonday(selectedDate);
    });
  }

  String formatWeekRange() {
    DateTime weekEnd = weekStart.add(const Duration(days: 6));
    String startMonth = shortMonths[weekStart.month - 1];
    String endMonth = shortMonths[weekEnd.month - 1];
    return '${weekStart.day} $startMonth - ${weekEnd.day} $endMonth';
  }

  String formatSelectedDay() {
    String dayName = shortDays[selectedDate.weekday - 1];
    String monthName = shortMonths[selectedDate.month - 1];
    return '$dayName ${selectedDate.day} $monthName';
  }

  @override
  Widget build(BuildContext context) {
    List<Task> dayTasks = getTasksForDate(selectedDate);
    List<Subtask> daySubtasks = getSubtasksForDate(selectedDate);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            const Text(
              'Deadline',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.titleColor,
              ),
            ),

            const SizedBox(height: 16),

            // Week navigation row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: previousWeek,
                  icon: const Icon(Icons.chevron_left, color: AppTheme.titleColor),
                ),
                Text(
                  formatWeekRange(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.titleColor,
                  ),
                ),
                IconButton(
                  onPressed: nextWeek,
                  icon: const Icon(Icons.chevron_right, color: AppTheme.titleColor),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Main bordered planner card
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.textColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WeekWidget(
                      weekStart: weekStart,
                      selectedDate: selectedDate,
                      tasks: taskService.tasks,
                      onSelectDate: selectDate,
                      onJumpToday: jumpToToday,
                    ),

                    const Divider(height: 24),

                    // Selected date heading
                    Text(
                      formatSelectedDay(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.titleColor,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Read-only list of tasks + subtasks due on selected day
                    if (dayTasks.isEmpty && daySubtasks.isEmpty)
                      const Text(
                        'No deadline on this day',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppTheme.textColor,
                        ),
                      )
                    else
                      Expanded(
                        child: ListView(
                          children: [
                            for (Task task in dayTasks)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    Icon(
                                      task.status == Status.DONE
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: AppTheme.titleColor,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      task.title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: AppTheme.titleColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            for (Subtask sub in daySubtasks)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    Icon(
                                      sub.isCompleted
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: AppTheme.textColor,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      sub.title,
                                      style: const TextStyle(
                                        fontSize: 16,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
