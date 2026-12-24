import '../models/Task.dart';
import './helpers/helper.dart';

final helper = Helper();

class TaskService {
  final List<Task> tasks = [];

  Task? getTask(String taskId) {
    for (Task task in tasks) {
      if (task.id == taskId) {
        return task;
      }
    }

    return null;
  }

  Task addTask({required String title, DateTime? deadline}) {
    final task = Task(title: helper.cleanTitle(title), deadline: deadline);
    tasks.add(task);
    return task;
  }

  void editTask({required String taskId, String? title, Status? status, DateTime? deadline}) {
    final task = getTask(taskId);

    if (task == null) {
      throw Exception('Task not found');
    }

    if (title != null) {
      task.title = helper.cleanTitle(title);
    }

    task.deadline = deadline ?? task.deadline;
    task.status = status ?? task.status;
  }

  void deleteTask(String taskId) {
    final task = getTask(taskId);
    if (task == null) {
      throw Exception('Task not found');
    }

    tasks.remove(task);
  }
}

final TaskService shareTaskService = TaskService();
