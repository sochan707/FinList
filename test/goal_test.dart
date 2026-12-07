import 'package:flutter_test/flutter_test.dart';

import 'package:finlist/service/goal_service.dart';
import 'package:finlist/model/task.dart';
import 'package:finlist/model/dateOnly.dart';
import 'package:finlist/model/subTask.dart';
import 'package:finlist/service/task_service.dart';

void main() {
  test('Create a goal with no space', () {
    final service = GoalService();

    service.createGoal(id: '01', title: 'Project slide ');

    expect(service.goals.length, 1);
    expect(service.goals.first.title, 'Project slide');
    expect(service.goals.first.description, null);
  });

  test('cannot create an existing goal', () {
    final service = GoalService();

    service.createGoal(id: '01', title: 'Project Slide');
    expect(
      () => service.createGoal(id: '01', title: 'Test flutter'),
      throwsException,
    );
  });

  test('Can edit an existing goal', () {
    final service = GoalService();

    service.createGoal(id: '01', title: 'Old project');

    service.editGoal(
      id: '01',
      title: 'Mobile project',
      description: 'Complete milestone 2',
    );

    expect(service.goals.length, 1);
    expect(service.goals.first.title, 'Mobile project');
    expect(service.goals.first.description, 'Complete milestone 2');
  });

  test('Cannot edit a goal that does not exist', () {
    final service = GoalService();

    expect(
      () => service.editGoal(id: '01', title: 'Mobile project'),
      throwsException,
    );
  });

  test('Can search goals by title', () {
    final service = GoalService();

    service.createGoal(id: '01', title: 'Flutter project');
    service.createGoal(id: '02', title: 'Study English');

    final result = service.searchGoals('flutter');

    expect(result.length, 1);
    expect(result.first.id, '01');
  });

  test('Can delete an existing goal', () {
    final service = GoalService();

    service.createGoal(id: '01', title: 'Flutter project');
    final deleted = service.deleteGoal('01');

    expect(deleted, true);
    expect(service.goals.length, 0);
  });

  test('Cannot delete a goal that does not exist', () {
    final service = GoalService();

    expect(() => service.deleteGoal('01'), throwsException);
  });

  test('Can link an existing task to a goal', () {
    final tasks = [
      Task(
        id: 'T01',
        title: 'Finish homework',
        workDay: DateOnly(day: 19, month: 11, year: 2026),
      ),
    ];

    final service = GoalService(tasks: tasks);
    service.createGoal(id: 'G01', title: 'Study');

    service.linkTask(taskId: 'T01', goalId: 'G01');

    expect(tasks.first.goalId, 'G01');
    expect(tasks.first.taskOrderInGoal, 0);
  });

  test('Cannot link task to a missing goal', () {
    final tasks = [
      Task(
        id: 'T01',
        title: 'Finish homework',
        workDay: DateOnly(day: 19, month: 11, year: 2026),
      ),
    ];

    final service = GoalService(tasks: tasks);

    expect(
      () => service.linkTask(taskId: 'T01', goalId: 'G01'),
      throwsException,
    );
  });

  test('Can get tasks for a goal', () {
    final tasks = [
      Task(
        id: 'T01',
        title: 'Task 1',
        workDay: DateOnly(day: 19, month: 11, year: 2026),
        goalId: 'G01',
        taskOrderInGoal: 0,
      ),
      Task(
        id: 'T02',
        title: 'Task 2',
        workDay: DateOnly(day: 19, month: 11, year: 2026),
        goalId: 'G02',
        taskOrderInGoal: 0,
      ),
    ];

    final service = GoalService(tasks: tasks);
    final result = service.getTasksForGoal('G01');

    expect(result.length, 1);
    expect(result.first.id, 'T01');
  });

  test('Can get the next unfinished task', () {
    final tasks = [
      Task(
        id: 'T01',
        title: 'Task 1',
        workDay: DateOnly(day: 19, month: 11, year: 2026),
        isCompleted: true,
        goalId: 'G01',
        taskOrderInGoal: 0,
      ),
      Task(
        id: 'T02',
        title: 'Task 2',
        workDay: DateOnly(day: 19, month: 11, year: 2026),
        goalId: 'G01',
        taskOrderInGoal: 1,
      ),
    ];

    final service = GoalService(tasks: tasks);

    final result = service.getUpNext('G01');

    expect(result?.id, 'T02');
  });

  test('Can calculate goal progress', () {
    final tasks = [
      Task(
        id: 'T01',
        title: 'Task 1',
        workDay: DateOnly(day: 19, month: 11, year: 2026),
        isCompleted: true,
        goalId: 'G01',
        taskOrderInGoal: 0,
      ),
      Task(
        id: 'T02',
        title: 'Task 2',
        workDay: DateOnly(day: 19, month: 11, year: 2026),
        goalId: 'G01',
        taskOrderInGoal: 1,
      ),
    ];

    final service = GoalService(tasks: tasks);

    expect(service.getCompletedTaskCount('G01'), 1);
    expect(service.getTotalTaskCount('G01'), 2);
    expect(service.getCompletionPercentage('G01'), 50);
    expect(service.isGoalComplete('G01'), false);
  });

  test('An empty goal has no percentage and is not complete', () {
    final service = GoalService();

    service.createGoal(id: 'G01', title: 'Study');

    expect(service.getCompletedTaskCount('G01'), 0);
    expect(service.getTotalTaskCount('G01'), 0);
    expect(service.getCompletionPercentage('G01'), null);
    expect(service.isGoalComplete('G01'), false);
    expect(service.getUpNext('G01'), null);
  });

  test('Deleting a goal keeps its tasks and clears their links', () {
    final day = DateOnly(day: 19, month: 11, year: 2026);
    final reminder = DateTime(2026, 11, 19, 9);
    final steps = [SubTask(id: 'S01', title: 'Read', order: 0)];
    final tasks = [
      Task(
        id: 'T01',
        title: 'Task 1',
        workDay: day,
        isCompleted: true,
        isTopPriority: true,
        rewardGranted: true,
        subTasks: steps,
        reminderAt: reminder,
        notes: 'Chapter 1',
        groupId: 'school',
        goalId: 'G01',
        taskOrderInGoal: 0,
        priority: TaskPriority.high,
      ),
      Task(
        id: 'T02',
        title: 'Task 2',
        workDay: day,
        goalId: 'G02',
        taskOrderInGoal: 0,
      ),
    ];
    final service = GoalService(tasks: tasks);
    service.createGoal(id: 'G01', title: 'Study');
    service.createGoal(id: 'G02', title: 'Work');
    final taskService = TaskService(tasks: tasks);

    final deleted = service.deleteGoal('G01');

    expect(deleted, true);
    expect(service.goals.length, 1);
    expect(service.goals.first.id, 'G02');
    expect(tasks.length, 2);
    expect(tasks.first.id, 'T01');
    expect(tasks.first.goalId, null);
    expect(tasks.first.taskOrderInGoal, null);
    expect(tasks.first.title, 'Task 1');
    expect(tasks.first.workDay, day);
    expect(tasks.first.isCompleted, true);
    expect(tasks.first.isTopPriority, true);
    expect(tasks.first.rewardGranted, true);
    expect(tasks.first.subTasks, steps);
    expect(tasks.first.reminderAt, reminder);
    expect(tasks.first.notes, 'Chapter 1');
    expect(tasks.first.groupId, 'school');
    expect(tasks.first.priority, TaskPriority.high);
    expect(taskService.getTask('T01')?.goalId, null);
    expect(tasks.last.goalId, 'G02');
    expect(tasks.last.taskOrderInGoal, 0);
  });

  test('Linking a task to a different goal moves it', () {
    final tasks = [
      Task(
        id: 'T01',
        title: 'Task 1',
        workDay: DateOnly(day: 19, month: 11, year: 2026),
        goalId: 'G01',
        taskOrderInGoal: 0,
      ),
    ];
    final service = GoalService(tasks: tasks);
    service.createGoal(id: 'G01', title: 'Study');
    service.createGoal(id: 'G02', title: 'Work');

    service.linkTask(taskId: 'T01', goalId: 'G02');

    expect(tasks.length, 1);
    expect(tasks.first.goalId, 'G02');
    expect(tasks.first.taskOrderInGoal, 0);
    expect(service.getTasksForGoal('G01').length, 0);
  });

  test('Progress reflects task completion and reopening in TaskService', () {
    final tasks = <Task>[];
    final taskService = TaskService(tasks: tasks);
    final goalService = GoalService(tasks: tasks);
    final day = DateOnly(day: 19, month: 11, year: 2026);

    goalService.createGoal(id: 'G01', title: 'Study');
    goalService.createGoal(id: 'G02', title: 'Work');
    taskService.addTask(id: 'T01', title: 'Read', workDay: day);
    taskService.addTask(id: 'T02', title: 'Write', workDay: day);
    taskService.addTask(id: 'T03', title: 'Other goal', workDay: day);
    goalService.linkTask(taskId: 'T01', goalId: 'G01');
    goalService.linkTask(taskId: 'T02', goalId: 'G01');
    goalService.linkTask(taskId: 'T03', goalId: 'G02');
    taskService.completeTask('T03');

    expect(goalService.getTotalTaskCount('G01'), 2);
    expect(goalService.getCompletedTaskCount('G01'), 0);
    expect(goalService.getCompletionPercentage('G01'), 0);

    taskService.completeTask('T01');
    expect(goalService.getCompletionPercentage('G01'), 50);
    expect(goalService.getUpNext('G01')?.id, 'T02');

    taskService.completeTask('T02');
    expect(goalService.getCompletionPercentage('G01'), 100);
    expect(goalService.isGoalComplete('G01'), true);
    expect(goalService.getUpNext('G01'), null);

    taskService.uncheckTask('T01');
    expect(goalService.getCompletedTaskCount('G01'), 1);
    expect(goalService.getCompletionPercentage('G01'), 50);
    expect(goalService.isGoalComplete('G01'), false);
    expect(goalService.getUpNext('G01')?.id, 'T01');
  });

  test('Unlinking a task keeps it and closes the gap in goal order', () {
    final tasks = <Task>[];
    final taskService = TaskService(tasks: tasks);
    final goalService = GoalService(tasks: tasks);
    final day = DateOnly(day: 19, month: 11, year: 2026);
    goalService.createGoal(id: 'G01', title: 'Study');
    taskService.addTask(id: 'T01', title: 'Read', workDay: day);
    taskService.addTask(id: 'T02', title: 'Write', workDay: day);
    goalService.linkTask(taskId: 'T01', goalId: 'G01');
    goalService.linkTask(taskId: 'T02', goalId: 'G01');

    goalService.unlinkTask(taskId: 'T01');

    expect(tasks.length, 2);
    expect(taskService.getTask('T01')?.goalId, null);
    expect(taskService.getTask('T01')?.taskOrderInGoal, null);
    expect(taskService.getTask('T02')?.taskOrderInGoal, 0);
    expect(goalService.getTotalTaskCount('G01'), 1);
    expect(goalService.getUpNext('G01')?.id, 'T02');
  });

  test('Relinking appends to the new goal and keeps both goals ordered', () {
    final tasks = <Task>[];
    final taskService = TaskService(tasks: tasks);
    final goalService = GoalService(tasks: tasks);
    final day = DateOnly(day: 19, month: 11, year: 2026);
    goalService.createGoal(id: 'G01', title: 'Study');
    goalService.createGoal(id: 'G02', title: 'Work');
    taskService.addTask(id: 'T01', title: 'Read', workDay: day);
    taskService.addTask(id: 'T02', title: 'Write', workDay: day);
    taskService.addTask(id: 'T03', title: 'Existing work', workDay: day);
    goalService.linkTask(taskId: 'T01', goalId: 'G01');
    goalService.linkTask(taskId: 'T02', goalId: 'G01');
    goalService.linkTask(taskId: 'T03', goalId: 'G02');

    goalService.linkTask(taskId: 'T01', goalId: 'G02');
    goalService.linkTask(taskId: 'T01', goalId: 'G02');

    expect(tasks.length, 3);
    expect(taskService.getTask('T02')?.taskOrderInGoal, 0);
    expect(goalService.getTasksForGoal('G02').map((task) => task.id), [
      'T03',
      'T01',
    ]);
    expect(taskService.getTask('T01')?.taskOrderInGoal, 1);
  });

  test('Deleting a task updates goal progress and the next task order', () {
    final tasks = <Task>[];
    final taskService = TaskService(tasks: tasks);
    final goalService = GoalService(tasks: tasks);
    final day = DateOnly(day: 19, month: 11, year: 2026);
    goalService.createGoal(id: 'G01', title: 'Study');
    taskService.addTask(id: 'T01', title: 'Read', workDay: day);
    taskService.addTask(id: 'T02', title: 'Write', workDay: day);
    goalService.linkTask(taskId: 'T01', goalId: 'G01');
    goalService.linkTask(taskId: 'T02', goalId: 'G01');
    taskService.completeTask('T01');

    taskService.deleteTask('T01');

    expect(goalService.goals.length, 1);
    expect(goalService.getTotalTaskCount('G01'), 1);
    expect(goalService.getCompletedTaskCount('G01'), 0);
    expect(goalService.getCompletionPercentage('G01'), 0);
    expect(goalService.getUpNext('G01')?.id, 'T02');
    expect(taskService.getTask('T02')?.taskOrderInGoal, 0);

    taskService.deleteTask('T02');
    expect(goalService.getCompletionPercentage('G01'), null);
    expect(goalService.isGoalComplete('G01'), false);
  });
}
