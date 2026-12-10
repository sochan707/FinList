import 'package:finlist/models/Task.dart';
import 'package:finlist/services/task_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TaskService service;

  setUp(() {
    service = TaskService();
  });

  test('addTask trims the title and stores a new TODO task', () {
    final deadline = DateTime(2027, 1, 15);

    final task = service.addTask(title: '  Study Dart  ', deadline: deadline);

    expect(service.tasks.single, same(task));
    expect(task.title, 'Study Dart');
    expect(task.status, Status.TODO);
    expect(task.deadline, deadline);
    expect(task.subtasks, isEmpty);
  });

  test('addTask rejects a blank title', () {
    expect(() => service.addTask(title: '   '), throwsException);
    expect(service.tasks, isEmpty);
  });

  test('getTask can find a task after the first one', () {
    service.addTask(title: 'First task');
    final second = service.addTask(title: 'Second task');

    expect(service.getTask(second.id), same(second));
    expect(service.getTask('missing-id'), isNull);
  });

  test('editTask updates the title, status, and deadline', () {
    final task = service.addTask(title: 'Draft notes');
    final newDeadline = DateTime(2027, 1, 20);

    service.editTask(
      taskId: task.id,
      title: '  Review notes  ',
      status: Status.PROGRESS,
      deadline: newDeadline,
    );

    expect(task.title, 'Review notes');
    expect(task.status, Status.PROGRESS);
    expect(task.deadline, newDeadline);
  });

  test('editTask keeps any fields that were omitted', () {
    final deadline = DateTime(2027, 1, 15);
    final task = service.addTask(title: 'Read notes', deadline: deadline);

    service.editTask(taskId: task.id, status: Status.DONE);

    expect(task.status, Status.DONE);
    expect(task.title, 'Read notes');
    expect(task.deadline, deadline);
  });

  test('editTask rejects a blank title before changing the task', () {
    final task = service.addTask(title: 'Read notes');

    expect(
      () => service.editTask(taskId: task.id, title: '  ', status: Status.DONE),
      throwsException,
    );

    expect(task.title, 'Read notes');
    expect(task.status, Status.TODO);
  });

  test('deleteTask removes the requested task', () {
    final first = service.addTask(title: 'First task');
    final second = service.addTask(title: 'Second task');

    service.deleteTask(second.id);

    expect(service.getTask(second.id), isNull);
    expect(service.tasks.single, same(first));
  });

  test('editing or deleting a missing task throws an exception', () {
    expect(
      () => service.editTask(taskId: 'missing-id', title: 'New title'),
      throwsException,
    );
    expect(() => service.deleteTask('missing-id'), throwsException);
  });
}
