import '../model/goal.dart';
import '../model/task.dart';

class GoalProgress {
  final int completedTasks;
  final int totalTasks;
  final double? percentage;
  final bool isComplete;
  final Task? nextTask;

  GoalProgress({ required this.completedTasks, required this.totalTasks, required this.percentage, required this.isComplete, required this.nextTask, });
}

class GoalService {
  final List<Goal> goals = [];
  List<Task> tasks = [];

  // Creates the service to manage gaol and task connected to them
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

    if (index < 0) {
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

  // Deletes a goal and unlinks its tasks.
  bool deleteGoal(String id) {
    final goalIndex = _findGoalIndex(id);

    if (goalIndex <0) {
      throw Exception('Goal $id not found');
    }

    final newGoals = <Goal>[];

    for (final goal in goals) {
      if (goal.id != id) {
        newGoals.add(goal);
      }
    }

    final newTasks = _copyTasks(tasks);

    for (int i = 0; i < newTasks.length; i++) {
      if (newTasks[i].goalId == id) {
        newTasks[i] = _copyTask(newTasks[i], goalId: null, goalOrder: null);
      }
    }

    _save(newGoals, newTasks);
    return true; // deletion success
  }

  // Links a task to a goal and sets its order.
  void linkTask({required String taskId, required String goalId}) {
    if (_findGoalOrNull(goalId) == null) {
      throw Exception('Goal $goalId not found');
    }
    final taskIndex = _findTaskIndex(tasks, taskId);

    if (taskIndex <0 ) {
      throw Exception('Task $taskId not found');
    }

    final task = tasks[taskIndex];

    if (task.goalId == goalId) return; //advoid dublicate gaol

    final newTasks = _copyTasks(tasks);
    final newOrder = _tasksForGoal(goalId, newTasks).length;

    newTasks[taskIndex] = _copyTask(task, goalId: goalId, goalOrder: newOrder); // new task go to the end

    final oldGoalId = task.goalId;
    if (oldGoalId != null) {
      _renumberGoal(newTasks, oldGoalId);
    }
    _save(_copyGoals(goals), newTasks);
  }

  // Removes a task link from its goal.
  void unlinkTask({required String taskId}) {
    final taskIndex = _findTaskIndex(tasks, taskId);

    if (taskIndex < 0) {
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







