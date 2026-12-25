import 'package:uuid/uuid.dart';

import 'Subtask.dart';

const Uuid uuid = Uuid();

enum Status { TODO, PROGRESS, DONE }

class Task {
  final String id;
  String title;
  Status status;
  DateTime? deadline;
  List<Subtask> subtasks = [];

  Task({required this.title, this.status = Status.TODO, this.deadline})
    : id = uuid.v4();

  Task.copy(Task task)
    : id = task.id,
      title = task.title,
      status = task.status,
      deadline = task.deadline {
    subtasks = task.subtasks.map((subtask) => Subtask.copy(subtask)).toList();
  }
}
