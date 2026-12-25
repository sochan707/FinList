import '../models/Subtask.dart';
import '../models/Task.dart';
import 'helpers/helper.dart';

class SubtaskService {
  final helper = Helper();

  Subtask? getSubtask({required Task task, required String subtaskId}) {
    for (Subtask subtask in task.subtasks) {
      if (subtask.id == subtaskId) {
        return subtask;
      }
    }

    return null;
  }

  void createSubtask({
    required Task task,
    required String title,
    String? description,
    DateTime? deadline,
    Priority priority = Priority.MEDIUM,
  }) {
    final subtask = Subtask(
      title: helper.cleanTitle(title),
      description: description?.trim(),
      deadline: deadline,
      priority: priority,
    );

    task.subtasks.add(subtask);
  }

  void editSubtask({
    required Task task,
    required String subtaskId,
    String? title,
    String? description,
    DateTime? deadline,
    Priority? priority,
    bool? isCompleted,
  }) {
    Subtask? subtask = getSubtask(task: task, subtaskId: subtaskId);

    if (subtask == null) {
      throw Exception('Subtask not found');
    }

    if (title != null) {
      subtask.title = helper.cleanTitle(title);
    }

    if (description != null) {
      subtask.description = description.trim();
    }

    subtask.deadline = deadline ?? subtask.deadline;
    subtask.priority = priority ?? subtask.priority;
    subtask.isCompleted = isCompleted ?? subtask.isCompleted;
  }

  void deleteSubtask({required Task task, required String subtaskId}) {
    final subtask = getSubtask(task: task, subtaskId: subtaskId);

    if (subtask == null) {
      throw Exception('Subtask not found');
    }

    task.subtasks.remove(subtask);
  }
}
