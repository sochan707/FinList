import 'package:uuid/uuid.dart';

const Uuid uuid = Uuid();

enum Priority {HIGH, MEDIUM, LOW}

class Subtask {
  final String id;
  String title;
  String? description;
  DateTime? deadline;
  Priority priority;
  bool isCompleted;

  Subtask({required this.title, this.deadline, this.priority = Priority.MEDIUM, this.isCompleted = false, this.description}) : id = uuid.v4();

}