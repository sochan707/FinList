import 'package:uuid/uuid.dart';

const Uuid uuid = Uuid();

enum Priority {HIGH, MEDIUM, LOW}

class Subtask {
  final String id;
  String title;
  DateTime? deadline;
  Priority priority;
  bool isCompleted;

  Subtask({required this.title, this.deadline, this.priority = Priority.MEDIUM, this.isCompleted = false}) : id = uuid.v4();

}