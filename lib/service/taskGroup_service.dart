import '../model/taskGroup.dart';
import '../model/task.dart';

class TaskGroupService {
  List<TaskGroup> groups = [];
  List<Task> tasks = [];

  TaskGroupService({List<TaskGroup>? groups, List<Task>? tasks}) {
    if (groups != null) {
      this.groups = groups;
    }

    if (tasks != null) {
      this.tasks = tasks;
    }
  }

  void createGroup({required String id, required String name}) {
    if (_findGroupIndex(id) != -1) {
      throw Exception('Group $id already exists');
    }

    final newGroups = <TaskGroup>[];

    for (final group in groups) {
      newGroups.add(group);
    }

    newGroups.add(
      TaskGroup(id: id, name: name.trim()),
    );

    final newTasks = _copyTasks(tasks);
    _save(newGroups, newTasks);
  }

  void renameGroup({required String id, required String name}) {
    final index = _findGroupIndex(id);

    if (index == -1) {
      throw Exception('Group $id not found');
    }

    final newGroups = <TaskGroup>[];

    for (final group in groups) {
      newGroups.add(group);
    }

    newGroups[index] = TaskGroup(
      id: id,
      name: name.trim(),
    );

    final newTasks = _copyTasks(tasks);
    _save(newGroups, newTasks);
  }

  void assignTaskToGroup({required String taskId, String? groupId}) {
    final taskIndex = _findTaskIndex(taskId);

    if (taskIndex == -1) {
      throw Exception('Task $taskId not found');
    }

    if (groupId != null && _findGroupIndex(groupId) == -1) {
      throw Exception('Group $groupId not found');
    }

    final newGroups = <TaskGroup>[];

    for (final group in groups) {
      newGroups.add(group);
    }

    final newTasks = <Task>[];

    for (final task in tasks) {
      if (task.id == taskId) {
        newTasks.add(_copyTask(task, groupId));
      } else {
        newTasks.add(task);
      }
    }

    _save(newGroups, newTasks);
  }

  void deleteGroup(String id) {
    final groupIndex = _findGroupIndex(id);

    if (groupIndex == -1) {
      throw Exception('Group $id not found');
    }

    final newGroups = <TaskGroup>[];

    for (int i = 0; i < groups.length; i++) {
      if (i != groupIndex) {
        newGroups.add(groups[i]);
      }
    }

    final newTasks = <Task>[];

    for (final task in tasks) {
      if (task.groupId == id) {
        newTasks.add(_copyTask(task, null));
      } else {
        newTasks.add(task);
      }
    }

    _save(newGroups, newTasks);
  }

  int _findGroupIndex(String id) {
    for (int i = 0; i < groups.length; i++) {
      if (groups[i].id == id) return i;
    }

    return -1;
  }

  int _findTaskIndex(String id) {
    for (int i = 0; i < tasks.length; i++) {
      if (tasks[i].id == id) return i;
    }

    return -1;
  }

  List<Task> _copyTasks(List<Task> oldTasks) {
    final newTasks = <Task>[];

    for (final task in oldTasks) {
      newTasks.add(task);
    }

    return newTasks;
  }


  Task _copyTask(Task task, String? groupId) { return Task(id: task.id, title: task.title, workDay: task.workDay, isCompleted: task.isCompleted, isTopPriority: task.isTopPriority, rewardGranted: task.rewardGranted, subTasks: task.subTasks, dueDate: task.dueDate, dueTime: task.dueTime, plannedTime: task.plannedTime, reminderAt: task.reminderAt, notes: task.notes, groupId: groupId, goalId: task.goalId, goalOrder: task.goalOrder, priority: task.priority); }
  void _save(List<TaskGroup> newGroups, List<Task> newTasks) {
    for (int i = groups.length - 1; i >= 0; i--) {
      groups.removeAt(i);
    }
    groups.addAll(newGroups);

    for (int i = tasks.length - 1; i >= 0; i--) {
      tasks.removeAt(i);
    }

    tasks.addAll(newTasks);
  }
}