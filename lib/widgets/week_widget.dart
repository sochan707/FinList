import 'package:flutter/material.dart';
import '../models/Subtask.dart';
import '../models/Task.dart';
import '../theme/app_theme.dart';

class WeekWidget extends StatelessWidget {
  final DateTime weekStart;
  final DateTime selectedDate;
  final List<Task> tasks;
  final Function(DateTime) onSelectDate;
  final VoidCallback onJumpToday;

  const WeekWidget({
    super.key,
    required this.weekStart,
    required this.selectedDate,
    required this.tasks,
    required this.onSelectDate,
    required this.onJumpToday,
  });

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool hasDeadlineOn(DateTime day) {
    for (Task task in tasks) {
      if (task.deadline != null && isSameDay(task.deadline!, day)) {
        return true;
      }
      for (Subtask sub in task.subtasks) {
        if (sub.deadline != null && isSameDay(sub.deadline!, day)) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    List<String> dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    DateTime today = DateTime.now();

    return Column(
      children: [
        // Mon - Sun header bar
        Container(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          decoration: BoxDecoration(
            color: AppTheme.taskCardColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              for (String name in dayNames)
                Expanded(
                  child: Center(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.titleColor,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 7 clickable day numbers + deadline highlight dot
        Row(
          children: [
            for (int i = 0; i < 7; i++)
              Expanded(
                child: _buildDayItem(
                  weekStart.add(Duration(days: i)),
                  today,
                ),
              ),
          ],
        ),

        const SizedBox(height: 10),

        // Bottom legend + "Today" button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.circle, size: 8, color: AppTheme.buttonColor),
                SizedBox(width: 6),
                Text(
                  'Deadline',
                  style: TextStyle(fontSize: 12, color: AppTheme.textColor),
                ),
              ],
            ),
            TextButton(
              onPressed: onJumpToday,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                overlayColor: Colors.transparent,
              ),
              child: const Text(
                'Today',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.titleColor,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDayItem(DateTime day, DateTime today) {
    bool isSelected = isSameDay(day, selectedDate);
    bool isToday = isSameDay(day, today);
    bool hasDeadline = hasDeadlineOn(day);

    return TextButton(
      onPressed: () => onSelectDate(day),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        overlayColor: Colors.transparent,
      ),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.buttonColor : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 14,
                fontWeight:
                    (isSelected || isToday) ? FontWeight.bold : FontWeight.normal,
                color: AppTheme.titleColor,
                decoration: isToday ? TextDecoration.underline : null,
              ),
            ),
          ),

          const SizedBox(height: 4),

          Icon(
            Icons.circle,
            size: 7,
            color: hasDeadline ? AppTheme.buttonColor : Colors.transparent,
          ),
        ],
      ),
    );
  }
}
