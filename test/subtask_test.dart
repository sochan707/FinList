import 'package:finlist/models/Subtask.dart';
import 'package:finlist/models/Task.dart';
import 'package:finlist/services/subtask_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SubtaskService service;
  late Task task;

  setUp(() {
    service = SubtaskService();
    task = Task(title: 'Study Dart');
  });

  test('createSubtask trims the title and adds an unchecked subtask', () {
    service.createSubtask(task: task, title: '  Read about loops  ');

    final subtask = task.subtasks.single;
    expect(subtask.title, 'Read about loops');
    expect(subtask.isCompleted, isFalse);
    expect(subtask.priority, Priority.MEDIUM);
    expect(subtask.deadline, isNull);
  });

  test('createSubtask rejects a blank title', () {
    expect(
      () => service.createSubtask(task: task, title: '   '),
      throwsException,
    );
    expect(task.subtasks, isEmpty);
  });

  test('getSubtask finds the second subtask only under its parent', () {
    final otherTask = Task(title: 'Practice Flutter');
    service.createSubtask(task: task, title: 'Read about loops');
    service.createSubtask(task: task, title: 'Write a loop');

    final second = task.subtasks.last;
    expect(service.getSubtask(task: task, subtaskId: second.id), same(second));
    expect(service.getSubtask(task: otherTask, subtaskId: second.id), isNull);
  });

  test('editSubtask updates the title, deadline, and priority', () {
    service.createSubtask(task: task, title: 'Write a loop');
    final subtask = task.subtasks.single;
    final deadline = DateTime(2027, 1, 20);

    service.editSubtask(
      task: task,
      subtaskId: subtask.id,
      title: '  Write a for loop  ',
      deadline: deadline,
      priority: Priority.HIGH,
    );

    expect(subtask.title, 'Write a for loop');
    expect(subtask.deadline, deadline);
    expect(subtask.priority, Priority.HIGH);
    expect(subtask.isCompleted, isFalse);
  });

  test('checking and unchecking a subtask leaves its parent status alone', () {
    final deadline = DateTime(2027, 1, 15);
    service.createSubtask(
      task: task,
      title: 'Write a loop',
      deadline: deadline,
      priority: Priority.LOW,
    );
    final subtask = task.subtasks.single;

    service.editSubtask(task: task, subtaskId: subtask.id, isCompleted: true);

    expect(subtask.isCompleted, isTrue);
    expect(task.status, Status.TODO);

    service.editSubtask(task: task, subtaskId: subtask.id, isCompleted: false);

    expect(subtask.isCompleted, isFalse);
    expect(task.status, Status.TODO);
    expect(subtask.title, 'Write a loop');
    expect(subtask.deadline, deadline);
    expect(subtask.priority, Priority.LOW);
  });

  test('editSubtask rejects a blank title before changing the subtask', () {
    service.createSubtask(task: task, title: 'Write a loop');
    final subtask = task.subtasks.single;

    expect(
      () => service.editSubtask(
        task: task,
        subtaskId: subtask.id,
        title: '  ',
        isCompleted: true,
      ),
      throwsException,
    );

    expect(subtask.title, 'Write a loop');
    expect(subtask.isCompleted, isFalse);
  });

  test('deleteSubtask removes the requested subtask', () {
    service.createSubtask(task: task, title: 'Read about loops');
    service.createSubtask(task: task, title: 'Write a loop');
    final first = task.subtasks.first;
    final second = task.subtasks.last;

    service.deleteSubtask(task: task, subtaskId: second.id);

    expect(service.getSubtask(task: task, subtaskId: second.id), isNull);
    expect(task.subtasks.single, same(first));
  });

  test('editing or deleting a missing subtask throws an exception', () {
    expect(
      () => service.editSubtask(task: task, subtaskId: 'missing-id'),
      throwsException,
    );
    expect(
      () => service.deleteSubtask(task: task, subtaskId: 'missing-id'),
      throwsException,
    );
  });
}
