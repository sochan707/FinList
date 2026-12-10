import 'package:finlist/models/Task.dart';
import 'package:finlist/services/task_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('addTask saves a new task with a trimmed title', () {
    final taskService = TaskService();

    final task = taskService.addTask(
      title: '  Study Dart  ',
      deadline: DateTime(2027, 1, 15),
    );

    expect(taskService.tasks, [task]);
    expect(task.title, 'Study Dart');
    expect(task.status, Status.TODO);
    expect(task.deadline, DateTime(2027, 1, 15));
    expect(task.subtasks, isEmpty);
  });

  test('addTask rejects a blank title', () {
    final taskService = TaskService();

    expect(() => taskService.addTask(title: '   '), throwsException);
    expect(taskService.tasks, isEmpty);
  });

  test('editTask updates the title, status, and deadline', () {
    final taskService = TaskService();
    final task = taskService.addTask(title: 'Draft notes');

    taskService.editTask(
      taskId: task.id,
      title: '  Review notes  ',
      status: Status.PROGRESS,
      deadline: DateTime(2027, 1, 20),
    );

    expect(task.title, 'Review notes');
    expect(task.status, Status.PROGRESS);
    expect(task.deadline, DateTime(2027, 1, 20));
  });

  test('editing only the status keeps the title and deadline', () {
    final taskService = TaskService();
    final task = taskService.addTask(title: 'Read notes', deadline: DateTime(2027, 1, 15));

    taskService.editTask(taskId: task.id, status: Status.DONE);

    expect(task.status, Status.DONE);
    expect(task.title, 'Read notes');
    expect(task.deadline, DateTime(2027, 1, 15));
  });

  test('deleteTask removes the requested task', () {
    final taskService = TaskService();
    final firstTask = taskService.addTask(title: 'First task');
    final secondTask = taskService.addTask(title: 'Second task');

    taskService.deleteTask(secondTask.id);

    expect(taskService.getTask(secondTask.id), isNull);
    expect(taskService.tasks, [firstTask]);
  });

  test('editing or deleting a missing task throws an exception', () {
    final taskService = TaskService();
    const missingId = 'missing-id';

    expect(
      () => taskService.editTask(taskId: missingId, title: 'New title'),
      throwsException,
    );
    expect(() => taskService.deleteTask(missingId), throwsException);
  });
}
