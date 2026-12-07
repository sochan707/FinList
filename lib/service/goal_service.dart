import '../model/goal.dart';
import '../model/task.dart';

class GoalService {
  final List<Goal> goals = [];
  List<Task> tasks = [];

  // Use the same task list as TaskService so both services see task changes.
  GoalService({List<Task>? tasks}) {
    if (tasks != null) {
      this.tasks = tasks;
    }
  }

  void createGoal({
    required String id,
    required String title,
    String? description,
  }) {
    if (_findGoalIndex(id) != -1) {
      throw Exception('Goal $id already exists');
    }

    goals.add(Goal(id: id, title: title.trim(), description: description));
  }

  void editGoal({
    required String id,
    required String title,
    String? description,
  }) {
    final index = _findGoalIndex(id);
    if (index == -1) {
      throw Exception('Goal $id not found');
    }

    goals[index] = Goal(id: id, title: title.trim(), description: description);
  }

  List<Goal> searchGoals(String query) {
    final searchText = query.trim().toLowerCase();
    final results = <Goal>[];

    for (final goal in goals) {
      final title = goal.title.toLowerCase();
      final description = (goal.description ?? '').toLowerCase();

      if (title.contains(searchText) || description.contains(searchText)) {
        results.add(goal);
      }
    }

    return results;
  }

  // Remove only the goal. Keep its tasks and clear their goal links.
  bool deleteGoal(String id) {
    final goalIndex = _findGoalIndex(id);
    if (goalIndex == -1) {
      throw Exception('Goal $id not found');
    }

    for (int i = 0; i < tasks.length; i++) {
      if (tasks[i].goalId == id) {
        tasks[i] = tasks[i].copyWithGoal(goalId: null, taskOrderInGoal: null);
      }
    }

    goals.removeAt(goalIndex);
    return true;
  }

  // Link an existing task. Newly linked tasks go at the end of the goal.
  void linkTask({required String taskId, required String goalId}) {
    if (_findGoalIndex(goalId) == -1) {
      throw Exception('Goal $goalId not found');
    }

    final taskIndex = _findTaskIndex(taskId);
    if (taskIndex == -1) {
      throw Exception('Task $taskId not found');
    }

    final task = tasks[taskIndex];
    if (task.goalId == goalId) {
      return;
    }

    final oldGoalId = task.goalId;
    final newOrder = getTotalTaskCount(goalId);
    tasks[taskIndex] = task.copyWithGoal(goalId: goalId, taskOrderInGoal: newOrder);

    if (oldGoalId != null) {
      _renumberGoal(oldGoalId);
    }
  }

  // Remove the goal link without deleting the task.
  void unlinkTask({required String taskId}) {
    final taskIndex = _findTaskIndex(taskId);
    if (taskIndex == -1) {
      throw Exception('Task $taskId not found');
    }

    final task = tasks[taskIndex];
    final oldGoalId = task.goalId;
    if (oldGoalId == null) {
      return;
    }

    tasks[taskIndex] = task.copyWithGoal(goalId: null, taskOrderInGoal: null);
    _renumberGoal(oldGoalId);
  }

  List<Task> getTasksForGoal(String goalId) {
    final goalTasks = <Task>[];

    for (final task in tasks) {
      if (task.goalId == goalId) {
        goalTasks.add(task);
      }
    }

    goalTasks.sort((first, second) {
      final firstOrder = first.taskOrderInGoal ?? 0;
      final secondOrder = second.taskOrderInGoal ?? 0;
      return firstOrder - secondOrder;
    });

    return goalTasks;
  }

  int getTotalTaskCount(String goalId) {
    return getTasksForGoal(goalId).length;
  }

  int getCompletedTaskCount(String goalId) {
    int completed = 0;

    for (final task in tasks) {
      if (task.goalId == goalId && task.isCompleted) {
        completed++;
      }
    }

    return completed;
  }

  // Calculate progress from the current tasks instead of saving it on Goal.
  // An empty goal has no percentage.
  double? getCompletionPercentage(String goalId) {
    final total = getTotalTaskCount(goalId);
    if (total == 0) {
      return null;
    }

    final completed = getCompletedTaskCount(goalId);
    return completed / total * 100;
  }

  bool isGoalComplete(String goalId) {
    final total = getTotalTaskCount(goalId);
    if (total == 0) {
      return false;
    }

    return getCompletedTaskCount(goalId) == total;
  }

  Task? getUpNext(String goalId) {
    for (final task in getTasksForGoal(goalId)) {
      if (!task.isCompleted) {
        return task;
      }
    }

    return null;
  }

  int _findGoalIndex(String id) {
    for (int i = 0; i < goals.length; i++) {
      if (goals[i].id == id) {
        return i;
      }
    }

    return -1;
  }

  int _findTaskIndex(String id) {
    for (int i = 0; i < tasks.length; i++) {
      if (tasks[i].id == id) {
        return i;
      }
    }

    return -1;
  }

  // Close any gaps in task order after a task is moved or unlinked.
  void _renumberGoal(String goalId) {
    final goalTasks = getTasksForGoal(goalId);

    for (int order = 0; order < goalTasks.length; order++) {
      final task = goalTasks[order];
      final index = _findTaskIndex(task.id);
      tasks[index] = task.copyWithGoal(goalId: goalId, taskOrderInGoal: order);
    }
  }
}
