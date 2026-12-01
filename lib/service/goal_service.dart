import '../model/goal.dart';
import '../model/task.dart';

class GoalProgress {
  final int completedTasks;
  final int totalTasks;
  final double percentage;
  final bool isComplete;
  final Task? nextTask;

  GoalProgress({ required this.completedTasks, required this.totalTasks, required this.percentage, required this.isComplete, required this.nextTask, });
}

class GoalDeletionChoices {
  final String goalId;
  List<String> taskIds = [];
  List<String> taskIdsToKeep = [];

  GoalDeletionChoices({ required this.goalId, required List<String> taskIds, required List<String> taskidsToKeep,}) {
    for (final id in taskIds) {
      this.taskIds.add(id);
    }
    for (final id in taskidsToKeep) {
      taskIdsToKeep.add(id);
    }
  }
}

class GoalService {
  final List<Goal> goals = [];
  List<Task> tasks = [];

  // Creates the service and uses the supplied task list when provided.
  GoalService({ List<Task>? tasks,}) {
    if (tasks != null) {
      this.tasks = tasks;
    }
  }

  // Creates a goal with its title and optional description.
  void createGoal({required String id, required String title, String? description }) {
    if (_findGoalOrNull(id) != null) {
      throw Exception('Goal $id already exists');
    }

    final newGoals = _copyGoals(goals);
    newGoals.add(Goal(id: id, title: title.trim(), description: description), );

    _save(newGoals, _copyTasks(tasks));
  }

  // Updates an existing goal title and description.
  void editGoal({required String id, required String title, String? description,}) {
    final index = _findGoalIndex(id);

    if (index == -1) {
      throw Exception('Goal $id not found');
    }
    goals[index] = Goal(id: id, title: title.trim(), description: description,);
  }

  // Finds goals whose title or description matches the search text.
  List<Goal> searchGoals(String query) {
    final searchText = query.trim().toLowerCase();
    final result = <Goal>[];

    for (final goal in goals) {
      final description = (goal.description ?? '').toLowerCase();

      final title = goal.title.toLowerCase();

      if (searchText.isEmpty ||
          title.contains(searchText) || description.contains(searchText)) {
        result.add(goal);
      }
    }
    return result;
  }

  // Deletes a goal when it has no linked tasks.
  bool deleteGoal(String id) {
    if (_findGoalOrNull(id) == null) {
      throw Exception('Goal $id not found');
    }

    final linkedTasks = _tasksForGoal(id, tasks);

    if (linkedTasks.isNotEmpty) {
      return false;
    }
    final newGoals = <Goal>[];

    for (final goal in goals) {
      if (goal.id != id) {
        newGoals.add(goal);
      }
    }
    _save(newGoals, _copyTasks(tasks));
    return true;
  }

  // Links a task to a goal and sets its order.
  void linkTask({required String taskId, required String goalId}) {
    if (_findGoalOrNull(goalId) == null) {
      throw Exception('Goal $goalId not found');
    }
    final taskIndex = _findTaskIndex(tasks, taskId);

    if (taskIndex == -1) {
      throw Exception('Task $taskId not found');
    }

    final task = tasks[taskIndex];
    if (task.goalId == goalId) return;

    final newTasks = _copyTasks(tasks);
    final newOrder = _tasksForGoal(goalId, newTasks).length;

    newTasks[taskIndex] = _copyTask(task, goalId: goalId, goalOrder: newOrder);

    final oldGoalId = task.goalId;
    if (oldGoalId != null) {
      _renumberGoal(newTasks, oldGoalId);
    }
    _save(_copyGoals(goals), newTasks);
  }

  // Removes a task link from its goal.
  void unlinkTask({required String taskId}) {
    final taskIndex = _findTaskIndex(tasks, taskId);

    if (taskIndex == -1) {
      throw Exception('Task $taskId not found');
    }
    final task = tasks[taskIndex];
    final goalId = task.goalId;

    if (goalId == null) return;
    final newTasks = _copyTasks(tasks);

    newTasks[taskIndex] = _copyTask(task, goalId: null, goalOrder: null, );

    _renumberGoal(newTasks, goalId);
    _save(_copyGoals(goals), newTasks);
  }

  // Returns the tasks linked to a goal in their saved order.
  List<Task> getTasksForGoal(String goalId) {
    final result = _tasksForGoal(goalId, tasks);
    _sortByGoalOrder(result);
    return result;
  }

  // Moves a task to a different position within its goal.
  void changeTaskOrder({ required String taskId,required int newOrder, }) {
    final taskIndex = _findTaskIndex(tasks, taskId);

    if (taskIndex == -1) {
      throw Exception('Task $taskId not found');
    }

    final task = tasks[taskIndex];
    final goalId = task.goalId;

    if (goalId == null) {
      throw Exception('Task is not linked to a goal');
    }

    final goalTasks = getTasksForGoal(goalId);

    if (newOrder < 0 || newOrder >= goalTasks.length) {
      throw Exception('Invalid task order');
    }

    int oldOrder = -1;
    for (int i = 0; i < goalTasks.length; i++) {
      if (goalTasks[i].id == taskId) {
        oldOrder = i;
      }
    }

    if (oldOrder == -1) {
      throw Exception('Task $taskId not found in this goal');
    }
    final movingTask = goalTasks[oldOrder];

    goalTasks.removeAt(oldOrder);
    goalTasks.insert(newOrder, movingTask);

    for (int order = 0; order < goalTasks.length; order++) {
      final index = _findTaskIndex(tasks, goalTasks[order].id);

      tasks[index] = _copyTask(goalTasks[order], goalId: goalId, goalOrder: order);
    }
  }

  // Returns the first unfinished task in a goal.
  Task? getUpNext(String goalId) {
    final goalTasks = getTasksForGoal(goalId);

    for (final task in goalTasks) {
      if (!task.isCompleted) return task;
    }
    return null;
  }

  // Calculates a goal completion count and percentage.
  GoalProgress? getGoalProgress(String goalId) {
    final goalTasks = getTasksForGoal(goalId);

    if (goalTasks.isEmpty) return null;

    int completed = 0;
    for (final task in goalTasks) {
      if (task.isCompleted) {
        completed++;
      }
    }
    return GoalProgress( completedTasks: completed, totalTasks: goalTasks.length, percentage: completed / goalTasks.length * 100, isComplete: completed == goalTasks.length,nextTask: getUpNext(goalId), );
  }

  // Makes the task choices for deleting a goal.
  GoalDeletionChoices createDeletionChoices(String goalId) {
    if (_findGoalOrNull(goalId) == null) {
      throw Exception('Goal $goalId not found');
    }

    final taskIds = <String>[];
    for (final task in tasks) {
      if (task.goalId == goalId) {
        taskIds.add(task.id);
      }
    }
    return GoalDeletionChoices( goalId: goalId,taskIds: taskIds,taskidsToKeep: taskIds,);
  }

  // Deletes a goal using the selected task choices.
  bool confirmDeleteGoal(GoalDeletionChoices choices) {
    if (_findGoalOrNull(choices.goalId) == null) {
      throw Exception('Goal ${choices.goalId} not found');
    }

    final currentTaskIds = <String>[];

    for (final task in tasks) {
      if (task.goalId == choices.goalId) {
        currentTaskIds.add(task.id);
      }
    }

    if (!_sameIds(currentTaskIds, choices.taskIds)) {
      return false;
    }
    for (final taskId in choices.taskIdsToKeep) {
      if (!_hasId(choices.taskIds, taskId)) {
        throw ArgumentError('Invalid task selection');
      }
    }

    final newGoals = <Goal>[];
    for (final goal in goals) {
      if (goal.id != choices.goalId) {
        newGoals.add(goal);
      }
    }
    final newTasks = <Task>[];

    for (final task in tasks) {
      if (task.goalId != choices.goalId) {
        newTasks.add(task);
      } else if (_hasId(choices.taskIdsToKeep, task.id)) {
        newTasks.add(
          _copyTask(task, goalId: null, goalOrder: null),
        );
      }
    }
    _save(newGoals, newTasks);
    return true;
  }

  Goal? _findGoalOrNull(String id) {
    for (final goal in goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  int _findGoalIndex(String id) {
    for (int i = 0; i < goals.length; i++) {
      if (goals[i].id == id) return i;
    }
    return -1;
  }

  int _findTaskIndex(List<Task> taskList, String id) {
    for (int i = 0; i < taskList.length; i++) {
      if (taskList[i].id == id) return i;
    }
    return -1;
  }

  List<Task> _tasksForGoal(String goalId, List<Task> taskList) {
    final result = <Task>[];

    for (final task in taskList) {
      if (task.goalId == goalId) {
        result.add(task);
      }
    }
    return result;
  }

  void _sortByGoalOrder(List<Task> goalTasks) {
    goalTasks.sort((first, second) {
      final firstOrder = first.goalOrder ?? 0;
      final secondOrder = second.goalOrder ?? 0;

      return firstOrder - secondOrder;
    });
  }

  void _renumberGoal(List<Task> taskList, String goalId) {
    final goalTasks = _tasksForGoal(goalId, taskList);
    _sortByGoalOrder(goalTasks);

    for (int order = 0; order < goalTasks.length; order++) {
      final index = _findTaskIndex(taskList, goalTasks[order].id);

      taskList[index] = _copyTask( goalTasks[order], goalId: goalId,goalOrder: order);
    }
  }

  bool _sameIds(List<String> first, List<String> second) {
    if (first.length != second.length) return false;

    for (final id in first) {
      if (!_hasId(second, id)) return false;
    }
    return true;
  }

  bool _hasId(Iterable<String> ids, String wantedId) {
    for (final id in ids) {
      if (id == wantedId) return true;
    }
    return false;
  }

  List<Goal> _copyGoals(List<Goal> oldGoals) {
    final newGoals = <Goal>[];

    for (final goal in oldGoals) {
      newGoals.add(goal);
    }
    return newGoals;
  }

  List<Task> _copyTasks(List<Task> oldTasks) {
    final newTasks = <Task>[];

    for (final task in oldTasks) {
      newTasks.add(task);
    }
    return newTasks;
  }

  void _save(List<Goal> newGoals, List<Task> newTasks) {
    for (int i = goals.length - 1; i >= 0; i--) {
      goals.removeAt(i);
    }
    goals.addAll(newGoals);
    for (int i = tasks.length - 1; i >= 0; i--) {
      tasks.removeAt(i);
    }
    tasks.addAll(newTasks);
  }

  Task _copyTask(Task task, { String? goalId, int? goalOrder,}) {
    return Task(id: task.id, title: task.title, workDay: task.workDay, isCompleted: task.isCompleted, isTopPriority: task.isTopPriority, rewardGranted: task.rewardGranted, subTasks: task.subTasks,dueDate: task.dueDate,  dueTime: task.dueTime, plannedTime: task.plannedTime, reminderAt: task.reminderAt, notes: task.notes, groupId: task.groupId, goalId: goalId, goalOrder: goalOrder, priority: task.priority,);
  }
}







