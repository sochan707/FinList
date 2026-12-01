import 'package:flutter/material.dart';
import '../model/dateOnly.dart';
import '../model/subTask.dart';
import '../model/task.dart';

class TaskMoveChoices {
  final String taskId;
  final DateOnly newWorkDay;
  final Set<String> markedTaskIds;

  TaskMoveChoices({required this.taskId, required this.newWorkDay, required this.markedTaskIds});
}

class TaskService {
  static const int maxTopTasksPerDay = 3;

  // Pass the same task list to GoalService.
  List<Task> tasks = [];

  TaskService({List<Task>? tasks}) {
    if (tasks != null) {
      this.tasks = tasks;
    }
  }

  void addTask({required String id, required String title, required DateOnly workDay, DateOnly? dueDate, TimeOfDay? dueTime, TimeOfDay? plannedTime, DateTime? reminderAt, String? notes}) {
    if (id.trim().isEmpty) {
      throw ArgumentError('Task ID cannot be empty');
    }

    if (_findTaskIndex(tasks, id) != -1) {
      throw Exception('Task $id already exists');
    }

    final cleanTitle = _cleanTitle(title);
    _checkDueTime(dueDate, dueTime);
    final newTasks = _copyTasks(tasks);

    newTasks.add(Task(id: id, title: cleanTitle, workDay: workDay, dueDate: dueDate, dueTime: dueTime, plannedTime: plannedTime, reminderAt: reminderAt, notes: notes));

    _saveTasks(newTasks);
  }

  Task? getTask(String id) {
    final index = _findTaskIndex(tasks, id);

    if (index == -1) {
      return null;
    }

    return tasks[index];
  }

  void editTask({required String id, required String title, DateOnly? dueDate, TimeOfDay? dueTime, TimeOfDay? plannedTime, DateTime? reminderAt, String? notes, TaskPriority? priority}) {
    final task = _getTaskOrThrow(id);
    final cleanTitle = _cleanTitle(title);
    _checkDueTime(dueDate, dueTime);

    final updated = _withDetails(task, title: cleanTitle, dueDate: dueDate, dueTime: dueTime, plannedTime: plannedTime, reminderAt: reminderAt, notes: notes, priority: priority);
    _replaceTask(updated);
  }

  void clearDueDate(String id) {
    final task = _getTaskOrThrow(id);
    final updated = _withDetails(task, title: task.title, dueDate: null, dueTime: null, plannedTime: task.plannedTime, reminderAt: task.reminderAt, notes: task.notes, priority: task.priority);
    _replaceTask(updated);
  }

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

  void completeTask(String id) {
    final task = _getTaskOrThrow(id);

    if (task.isCompleted) {
      return;
    }

    _replaceTask(_copyTask(task, isCompleted: true));
  }

  void reopenTask(String id) {
    final task = _getTaskOrThrow(id);

    if (!task.isCompleted) {
      return;
    }
    _replaceTask(_copyTask(task, isCompleted: false));
  }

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

  TaskMoveChoices? getMoveChoices({required String taskId, required DateOnly newWorkDay}) {
    final task = _getTaskOrThrow(taskId);

    if (!task.isTopPriority) {
      return null;
    }

    if (task.workDay.isSameDay(newWorkDay)) {
      return null;
    }

    final markedTasks = _markedTasksOnDay(newWorkDay, exceptTaskId: taskId);

    if (markedTasks.length < maxTopTasksPerDay) {
      return null;
    }

    final markedTaskIds = <String>[];

    for (final markedTask in markedTasks) {
      markedTaskIds.add(markedTask.id);
    }
    return TaskMoveChoices(taskId: taskId, newWorkDay: newWorkDay, markedTaskIds: markedTaskIds.toSet());
  }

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
        throw StateError('The new day is full. Choose a marked task to replace.');
      }
    }
    _replaceTask(_movedTask(task, newWorkDay));
  }

  void moveTaskWithReplacement({required TaskMoveChoices choices, required String replaceTaskId}) {
    final task = _getTaskOrThrow(choices.taskId);

    if (task.isCompleted) {
      throw StateError('A completed task cannot be moved');
    }

    if (!_hasId(choices.markedTaskIds, replaceTaskId)) {
      throw ArgumentError('Choose one of the marked tasks');
    }

    final currentMarkedTasks = _markedTasksOnDay(choices.newWorkDay, exceptTaskId: task.id);
    final currentIds = <String>[];

    for (final markedTask in currentMarkedTasks) {
      currentIds.add(markedTask.id);
    }

    if (!task.isTopPriority || !_sameIds(currentIds, choices.markedTaskIds)) {
      throw StateError('Marked tasks changed. Refresh the choices.');
    }

    final newTasks = _copyTasks(tasks);
    final taskIndex = _findTaskIndex(newTasks, task.id);
    newTasks[taskIndex] = _movedTask(task, choices.newWorkDay);

    final replacedIndex = _findTaskIndex(newTasks, replaceTaskId);

    if (replacedIndex == -1) {
      throw StateError('The selected task no longer exists.');
    }

    newTasks[replacedIndex] = _copyTask(newTasks[replacedIndex], isTopPriority: false);
    _saveTasks(newTasks);
  }

  void addSubTask({required String taskId, required String subTaskId, required String title}) {
    final task = _getTaskOrThrow(taskId);
    final cleanTitle = _cleanTitle(title);

    for (final subTask in task.subTasks) {
      if (subTask.id == subTaskId) {
        throw Exception('Sub-task $subTaskId already exists');
      }
    }

    final subTasks = _copySubTasks(task.subTasks);
    subTasks.add(SubTask(id: subTaskId, title: cleanTitle, order: subTasks.length));
    _replaceTask(_copyTask(task, subTasks: subTasks));
  }

  void editSubTask({required String taskId, required String subTaskId, required String title}) {
    final task = _getTaskOrThrow(taskId);
    final cleanTitle = _cleanTitle(title);
    final index = _subTaskIndex(task, subTaskId);
    final oldSubTask = task.subTasks[index];
    final subTasks = _copySubTasks(task.subTasks);

    subTasks[index] = SubTask(id: oldSubTask.id, title: cleanTitle, isCompleted: oldSubTask.isCompleted, order: oldSubTask.order);
    _replaceTask(_copyTask(task, subTasks: subTasks));
  }

  void setSubTaskCompleted({required String taskId, required String subTaskId, required bool isCompleted}) {
    final task = _getTaskOrThrow(taskId);
    final index = _subTaskIndex(task, subTaskId);
    final oldSubTask = task.subTasks[index];
    final subTasks = _copySubTasks(task.subTasks);

    subTasks[index] = SubTask(id: oldSubTask.id, title: oldSubTask.title, isCompleted: isCompleted, order: oldSubTask.order);
    _replaceTask(_copyTask(task, subTasks: subTasks));
  }

  void changeSubTaskOrder({required String taskId, required String subTaskId, required int newOrder}) {
    final task = _getTaskOrThrow(taskId);
    final index = _subTaskIndex(task, subTaskId);

    if (newOrder < 0 || newOrder >= task.subTasks.length) {
      throw ArgumentError('Invalid sub-task order');
    }

    final subTasks = _copySubTasks(task.subTasks);
    final movedSubTask = subTasks.removeAt(index);
    subTasks.insert(newOrder, movedSubTask);
    _replaceTask(_copyTask(task, subTasks: _renumberSubTasks(subTasks)));
  }

  void deleteSubTask({required String taskId, required String subTaskId}) {
    final task = _getTaskOrThrow(taskId);
    final index = _subTaskIndex(task, subTaskId);
    final subTasks = _copySubTasks(task.subTasks);
    subTasks.removeAt(index);
    _replaceTask(_copyTask(task, subTasks: _renumberSubTasks(subTasks)));
  }

  String _cleanTitle(String title) {
    final cleanTitle = title.trim();

    if (cleanTitle.isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
    return cleanTitle;
  }

  void _checkDueTime(DateOnly? dueDate, TimeOfDay? dueTime) {
    if (dueTime != null && dueDate == null) {
      throw ArgumentError('A due time needs a due date');
    }
  }

  int _findTaskIndex(List<Task> taskList, String id) {
    for (int i = 0; i < taskList.length; i++) {
      if (taskList[i].id == id) {
        return i;
      }
    }
    return -1;
  }

  Task _getTaskOrThrow(String id) {
    final index = _findTaskIndex(tasks, id);

    if (index == -1) {
      throw Exception('Task $id not found');
    }
    return tasks[index];
  }

  int _subTaskIndex(Task task, String subTaskId) {
    for (int i = 0; i < task.subTasks.length; i++) {
      if (task.subTasks[i].id == subTaskId) {
        return i;
      }
    }
    throw Exception('Sub-task $subTaskId not found');
  }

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

  Task _movedTask(Task task, DateOnly newDay) {
    final days = _daysBetween(task.workDay, newDay);
    DateTime? reminder;

    final savedReminder = task.reminderAt;

    if (savedReminder != null) {
      reminder = _shiftReminder(savedReminder, days);
    }
    return _copyTask(task, workDay: newDay, reminderAt: reminder);
  }

  int _daysBetween(DateOnly from, DateOnly to) {
    final start = DateTime.utc(from.year, from.month, from.day);
    final end = DateTime.utc(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }
  DateTime _shiftReminder(DateTime reminder, int days) {
    return DateTime(reminder.year, reminder.month, reminder.day + days, reminder.hour, reminder.minute, reminder.second);
  }

  List<SubTask> _renumberSubTasks(List<SubTask> subTasks) {
    final result = <SubTask>[];

    for (int i = 0; i < subTasks.length; i++) {
      final subTask = subTasks[i];
      result.add(SubTask(id: subTask.id, title: subTask.title, isCompleted: subTask.isCompleted, order: i));
    }
    return result;
  }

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

  bool _sameIds(Iterable<String> first, Iterable<String> second) {
    int firstLength = 0;
    int secondLength = 0;

    for (final id in first) {
      firstLength++;

      if (!_hasId(second, id)) { return false;}
    }
    for (final id in second) {
      secondLength++;
    }
    return firstLength == secondLength;
  }

  bool _hasId(Iterable<String> ids, String wantedId) {
    for (final id in ids) {
      if (id == wantedId) {
        return true;
      }
    }
    return false;
  }

  List<Task> _copyTasks(List<Task> oldTasks) {
    final newTasks = <Task>[];

    for (final task in oldTasks) {
      newTasks.add(task);
    }
    return newTasks;
  }

  List<SubTask> _copySubTasks(List<SubTask> oldSubTasks) {
    final newSubTasks = <SubTask>[];

    for (final subTask in oldSubTasks) {
      newSubTasks.add(subTask);
    }
    return newSubTasks;
  }

  void _replaceTask(Task updated) {
    final newTasks = _copyTasks(tasks);
    final index = _findTaskIndex(newTasks, updated.id);
    newTasks[index] = updated;
    _saveTasks(newTasks);
  }

  void _saveTasks(List<Task> newTasks) {
    for (int i = tasks.length - 1; i >= 0; i--) {
      tasks.removeAt(i);
    }

    tasks.addAll(newTasks);
  }

  Task _copyTask(Task task, {DateOnly? workDay, bool? isCompleted, bool? isTopPriority, List<SubTask>? subTasks, DateTime? reminderAt, int? goalOrder}) {
    DateOnly newWorkDay = task.workDay;
    bool newIsCompleted = task.isCompleted;
    bool newIsTopPriority = task.isTopPriority;
    List<SubTask> newSubTasks = task.subTasks;
    DateTime? newReminderAt = task.reminderAt;
    int? newGoalOrder = task.goalOrder;

    if (workDay != null) { newWorkDay = workDay;}
    if (isCompleted != null) { newIsCompleted = isCompleted; }
    if (isTopPriority != null) { newIsTopPriority = isTopPriority;}
    if (subTasks != null) {newSubTasks = subTasks;}
    if (reminderAt != null) {newReminderAt = reminderAt;}
    if (goalOrder != null) {newGoalOrder = goalOrder;}

    return Task(id: task.id, title: task.title, workDay: newWorkDay, isCompleted: newIsCompleted, isTopPriority: newIsTopPriority, rewardGranted: task.rewardGranted, subTasks: newSubTasks, dueDate: task.dueDate, dueTime: task.dueTime, plannedTime: task.plannedTime, reminderAt: newReminderAt, notes: task.notes, groupId: task.groupId, goalId: task.goalId, goalOrder: newGoalOrder, priority: task.priority);
  }

  Task _withDetails(Task task, {required String title, required DateOnly? dueDate, required TimeOfDay? dueTime, required TimeOfDay? plannedTime, required DateTime? reminderAt, required String? notes, required TaskPriority? priority}) {
    return Task(id: task.id, title: title, workDay: task.workDay, isCompleted: task.isCompleted, isTopPriority: task.isTopPriority, rewardGranted: task.rewardGranted, subTasks: task.subTasks, dueDate: dueDate, dueTime: dueTime, plannedTime: plannedTime, reminderAt: reminderAt, notes: notes, groupId: task.groupId, goalId: task.goalId, goalOrder: task.goalOrder, priority: priority);
  }
}