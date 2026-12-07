import '../model/task.dart';

class GoalProgress {
  final int completedTasks;
  final int totalTasks;
  final double? percentage;
  final bool isComplete;
  final Task? nextTask;

  GoalProgress({ required this.completedTasks, required this.totalTasks, required this.percentage, required this.isComplete, required this.nextTask});
}