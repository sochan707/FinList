import 'dateOnly.dart';
import 'subTask.dart';

enum TaskPriority { low, medium, high }

class Task {
  final String id;
  final String title;
  final DateOnly workDay;

  final bool isCompleted;
  final bool isTopPriority;
  final bool rewardGranted;

  final List<SubTask> subTasks;

  final DateTime? reminderAt;

  final String? notes;
  final String? groupId;

  final String? goalId;
  final int? taskOrderInGoal;

  final TaskPriority? priority;

  Task({
    required this.id,
    required this.title,
    required this.workDay,
    this.isCompleted = false,
    this.isTopPriority = false,
    this.rewardGranted = false,
    this.subTasks = const [],
    this.reminderAt,
    this.notes,
    this.groupId,
    this.goalId,
    this.taskOrderInGoal,
    this.priority,
  });

  Task copyWithGoal({required String? goalId, required int? taskOrderInGoal}) {
    return Task(
      id: id,
      title: title,
      workDay: workDay,
      isCompleted: isCompleted,
      isTopPriority: isTopPriority,
      rewardGranted: rewardGranted,
      subTasks: subTasks,
      reminderAt: reminderAt,
      notes: notes,
      groupId: groupId,
      goalId: goalId,
      taskOrderInGoal: taskOrderInGoal,
      priority: priority,
    );
  }
}
