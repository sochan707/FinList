import '../model/dateOnly.dart';
import '../model/subTask.dart';
import '../model/task.dart';

class TaskService {
  static const int maxTopTasksPerDay = 3;

  // Pass the same task list to GoalService.
  List<Task> tasks = [];

  // Start with the given task list, or an empty list.
  TaskService({List<Task>? tasks}) {
    if (tasks != null) {
      this.tasks = tasks;
    }
  }

  // Create a task and add it to the task list.
  void addTask({required String id, required String title, required DateOnly workDay, DateTime? reminderAt, String? notes}) {
    if (id.trim().isEmpty) {
      throw ArgumentError('Task ID cannot be empty');
    }

    if (_findTaskIndex(tasks, id) != -1 ) {
      throw Exception('Task $id already exists');
    }

    final cleanTitle = validTitle(title);
    final newTasks = _copyTasks(tasks);

    newTasks.add(Task(id: id, title: cleanTitle, workDay: workDay, reminderAt: reminderAt, notes: notes));

    _saveTasks(newTasks);
  }

  // Find a task by its ID.
  Task? getTask(String id) {
    final index = _findTaskIndex(tasks, id);

    if (index == -1) {
      return null;
    }

    return tasks[index];
  }

  // Update the task details.
  void editTask({required String id, String? title, DateTime? reminderAt, String? notes, TaskPriority? priority}) {
    final task = _getTaskOrThrow(id);
    String? cleanTitle;

    if (title != null) {
      cleanTitle = validTitle(title);
    }

    final updated = _copyTask(task, title: cleanTitle, reminderAt: reminderAt, notes: notes, priority: priority);
    _replaceTask(updated);
  }

  // Delete a task and update linked goal order.
  void deleteTask(String id) {
    final task = _getTaskOrThrow(id);
    final newTasks = _copyTasks(tasks);
    final index = _findTaskIndex(newTasks, id);
    newTasks.removeAt(index);

    final goalId = task.goalId;

    if (goalId != null) {
      _renumberGoal(newTasks, goalId);
    }

    _saveTasks(newTasks);
  }

  // Mark a task as completed.
  void completeTask(String id) {
    final task = _getTaskOrThrow(id);

    if (task.isCompleted) {
      return;
    }

    _replaceTask(_copyTask(task, isCompleted: true));
  }

  // Mark a completed task as incomplete.
  void uncheckTask(String id) {
    final task = _getTaskOrThrow(id);

    if (!task.isCompleted) {
      return;
    }
    _replaceTask(_copyTask(task, isCompleted: false));
  }

  // Set or remove the top-priority mark.
  void setTopPriority({required String taskId, required bool isTopPriority}) {
    final task = _getTaskOrThrow(taskId);

    if (task.isTopPriority == isTopPriority) {
      return;
    }

    if (isTopPriority) {
      final markedTasks = _markedTasksOnDay(task.workDay, exceptTaskId: taskId);

      if (markedTasks.length >= maxTopTasksPerDay) {
        throw StateError('This day already has $maxTopTasksPerDay marked tasks');
      }
    }
    _replaceTask(_copyTask(task, isTopPriority: isTopPriority));
  }

  // Move a task to another work day.
  void moveTask({required String taskId, required DateOnly newWorkDay}) {
    final task = _getTaskOrThrow(taskId);

    if (task.isCompleted) {
      throw StateError('A completed task cannot be moved');
    }

    if (task.workDay.isSameDay(newWorkDay)) {
      return;
    }

    if (task.isTopPriority) {
      final markedTasks = _markedTasksOnDay(newWorkDay, exceptTaskId: taskId);

      if (markedTasks.length >= maxTopTasksPerDay) {
        throw StateError('The new day already has the maximum number of marked tasks.');
      }
    }
    _replaceTask(_movedTask(task, newWorkDay));
  }

  // Add a subtask to a task.
  void addSubTask({required String taskId, required String subTaskId, required String title}) {
    final task = _getTaskOrThrow(taskId);
    final cleanTitle = validTitle(title);

    for (final subTask in task.subTasks) {
      if (subTask.id == subTaskId) {
        throw Exception('Sub-task $subTaskId already exists');
      }
    }

    final subTasks = _copySubTasks(task.subTasks);
    subTasks.add(SubTask(id: subTaskId, title: cleanTitle, order: subTasks.length));
    _replaceTask(_copyTask(task, subTasks: subTasks));
  }

  // Update a subtask title.
  void editSubTask({required String taskId, required String subTaskId, required String title}) {
    final task = _getTaskOrThrow(taskId);
    final cleanTitle = validTitle(title);
    final index = _subTaskIndex(task, subTaskId);
    final oldSubTask = task.subTasks[index];
    final subTasks = _copySubTasks(task.subTasks);

    subTasks[index] = SubTask(id: oldSubTask.id, title: cleanTitle, isCompleted: oldSubTask.isCompleted, order: oldSubTask.order);
    _replaceTask(_copyTask(task, subTasks: subTasks));
  }

  // Mark a subtask completed or incomplete.
  void setSubTaskCompleted({required String taskId, required String subTaskId, required bool isCompleted}) {
    final task = _getTaskOrThrow(taskId);
    final index = _subTaskIndex(task, subTaskId);
    final oldSubTask = task.subTasks[index];
    final subTasks = _copySubTasks(task.subTasks);

    subTasks[index] = SubTask(id: oldSubTask.id, title: oldSubTask.title, isCompleted: isCompleted, order: oldSubTask.order);
    _replaceTask(_copyTask(task, subTasks: subTasks));
  }


  // Delete a subtask and update the remaining order.
  void deleteSubTask({required String taskId, required String subTaskId}) {
    final task = _getTaskOrThrow(taskId);
    final index = _subTaskIndex(task, subTaskId);
    final subTasks = _copySubTasks(task.subTasks);
    subTasks.removeAt(index);
    _replaceTask(_copyTask(task, subTasks: _renumberSubTasks(subTasks)));
  }

  // Return the trimmed title or reject it when it is empty.
  String validTitle(String title) {
    final cleanTitle = title.trim();

    if (cleanTitle.isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
    return cleanTitle;
  }

  // Find a task position in a list by ID.
  int _findTaskIndex(List<Task> taskList, String id) {
    for (int i = 0; i < taskList.length; i++) {
      if (taskList[i].id == id) {
        return i;
      }
    }
    return -1;
  }

  // Find a task or report that it is missing.
  Task _getTaskOrThrow(String id) {
    final index = _findTaskIndex(tasks, id);

    if (index == -1) {
      throw Exception('Task $id not found');
    }
    return tasks[index];
  }

  // Find a subtask position by ID.
  int _subTaskIndex(Task task, String subTaskId) {
    for (int i = 0; i < task.subTasks.length; i++) {
      if (task.subTasks[i].id == subTaskId) {
        return i;
      }
    }
    throw Exception('Sub-task $subTaskId not found');
  }

  // Get top-priority tasks for a day.
  List<Task> _markedTasksOnDay(DateOnly day, {String? exceptTaskId}) {
    final result = <Task>[];

    for (final task in tasks) {
      if (task.id == exceptTaskId) {
        continue;
      }

      if (task.isTopPriority && task.workDay.isSameDay(day)) {
        result.add(task);
      }
    }
    return result;
  }

  // Copy a task with its new day and shifted reminder.
  Task _movedTask(Task task, DateOnly newDay) {
    final days = _daysBetween(task.workDay, newDay);
    DateTime? reminder;

    final savedReminder = task.reminderAt;

    if (savedReminder != null) {
      reminder = _shiftReminder(savedReminder, days);
    }
    return _copyTask(task, workDay: newDay, reminderAt: reminder);
  }

  // Count the days between two dates.
  int _daysBetween(DateOnly from, DateOnly to) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }
  // Move a reminder forward or backward by days.
  DateTime _shiftReminder(DateTime reminder, int days) {
    return DateTime(reminder.year, reminder.month, reminder.day + days, reminder.hour, reminder.minute, reminder.second);
  }

  // Give subtasks consecutive order numbers.
  List<SubTask> _renumberSubTasks(List<SubTask> subTasks) {
    final result = <SubTask>[];

    for (int i = 0; i < subTasks.length; i++) {
      final subTask = subTasks[i];
      result.add(SubTask(id: subTask.id, title: subTask.title, isCompleted: subTask.isCompleted, order: i));
    }
    return result;
  }

  // Give a goal linked tasks consecutive order numbers.
  void _renumberGoal(List<Task> taskList, String goalId) {
    final goalTasks = <Task>[];

    for (final task in taskList) {
      if (task.goalId == goalId) {
        goalTasks.add(task);
      }
    }
    goalTasks.sort((first, second) {
      final firstOrder = first.goalOrder ?? 0;
      final secondOrder = second.goalOrder ?? 0;
      return firstOrder - secondOrder;
    });

    for (int order = 0; order < goalTasks.length; order++) {
      final index = _findTaskIndex(taskList, goalTasks[order].id);
      taskList[index] = _copyTask(goalTasks[order], goalOrder: order);
    }
  }

  // Make a new list containing the same tasks.
  List<Task> _copyTasks(List<Task> oldTasks) {
    final newTasks = <Task>[];

    for (final task in oldTasks) {
      newTasks.add(task);
    }
    return newTasks;
  }

  // Make a new list containing the same subtasks.
  List<SubTask> _copySubTasks(List<SubTask> oldSubTasks) {
    final newSubTasks = <SubTask>[];

    for (final subTask in oldSubTasks) {
      newSubTasks.add(subTask);
    }
    return newSubTasks;
  }

  // Replace a task in the list and save the list.
  void _replaceTask(Task updated) {
    final newTasks = _copyTasks(tasks);
    final index = _findTaskIndex(newTasks, updated.id);
    newTasks[index] = updated;
    _saveTasks(newTasks);
  }

  // Save the new task list into the shared list.
  void _saveTasks(List<Task> newTasks) {
    for (int i = tasks.length - 1; i >= 0; i--) {
      tasks.removeAt(i);
    }

    tasks.addAll(newTasks);
  }

  // Copy a task and apply the provided field changes.
  Task _copyTask(Task task, {String? title, DateOnly? workDay, bool? isCompleted, bool? isTopPriority, List<SubTask>? subTasks, DateTime? reminderAt, String? notes, int? goalOrder, TaskPriority? priority}) {
    String newTitle = task.title;
    DateOnly newWorkDay = task.workDay;
    bool newIsCompleted = task.isCompleted;
    bool newIsTopPriority = task.isTopPriority;
    List<SubTask> newSubTasks = task.subTasks;
    DateTime? newReminderAt = task.reminderAt;
    String? newNotes = task.notes;
    int? newGoalOrder = task.goalOrder;
    TaskPriority? newPriority = task.priority;

    if (title != null) { newTitle = title; }
    if (workDay != null) { newWorkDay = workDay; }
    if (isCompleted != null) { newIsCompleted = isCompleted; }
    if (isTopPriority != null) { newIsTopPriority = isTopPriority; }
    if (subTasks != null) { newSubTasks = subTasks; }
    if (reminderAt != null) { newReminderAt = reminderAt; }
    if (notes != null) { newNotes = notes; }
    if (goalOrder != null) { newGoalOrder = goalOrder; }
    if (priority != null) { newPriority = priority; }

    return Task(id: task.id, title: newTitle, workDay: newWorkDay, isCompleted: newIsCompleted, isTopPriority: newIsTopPriority, rewardGranted: task.rewardGranted, subTasks: newSubTasks, reminderAt: newReminderAt, notes: newNotes, groupId: task.groupId, goalId: task.goalId, goalOrder: newGoalOrder, priority: newPriority);
  }
}