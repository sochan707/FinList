import 'package:uuid/uuid.dart';

const Uuid uuid = Uuid();

enum Priority { HIGH, MEDIUM, LOW }

class Subtask {
  final String id;
  String title;
  String? description;
  DateTime? deadline;
  Priority priority;
  bool isCompleted;

  Subtask({
    required this.title,
    this.deadline,
    this.priority = Priority.MEDIUM,
    this.isCompleted = false,
    this.description,
  }) : id = uuid.v4();

  Subtask.copy(Subtask subtask)
    : id = subtask.id,
      title = subtask.title,
      description = subtask.description,
      deadline = subtask.deadline,
      priority = subtask.priority,
      isCompleted = subtask.isCompleted;
}
