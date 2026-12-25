import 'package:finlist/finlish_screen.dart';
import 'package:finlist/models/Subtask.dart';
import 'package:finlist/models/Task.dart';
import 'package:finlist/screens/dateline/MonthCalendar.dart';
import 'package:finlist/screens/dateline/week_screen.dart';
import 'package:finlist/screens/task-screens/subtask_form.dart';
import 'package:finlist/screens/task-screens/task_detail_form.dart';
import 'package:finlist/screens/task-screens/task_screen.dart';
import 'package:finlist/widgets/task_dateline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> selectToday(WidgetTester tester, Finder form) async {
  await tester.tap(
    find.descendant(of: form, matching: find.byType(TaskDateline)),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('task and subtask deadlines share completion with Home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: FinlishScreen()));

    await tester.tap(find.text('+ Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Study Flutter');
    await selectToday(tester, find.byType(TaskDetailForm));

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    final subtaskForm = find.byType(SubtaskForm);
    await tester.enterText(
      find.descendant(of: subtaskForm, matching: find.byType(TextFormField)),
      'Read widgets',
    );
    await tester.enterText(
      find.descendant(of: subtaskForm, matching: find.byType(TextField)).last,
      'Review state and lifecycle',
    );
    await selectToday(tester, subtaskForm);
    await tester.tap(find.byType(DropdownButton<Priorities>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save subtask'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final service = tester
        .widget<TaskScreen>(find.byType(TaskScreen))
        .taskService!;
    final task = service.tasks.single;
    final subtask = task.subtasks.single;
    expect(task.title, 'Study Flutter');
    expect(task.deadline, DateUtils.dateOnly(DateTime.now()));
    expect(subtask.description, 'Review state and lifecycle');
    expect(subtask.priority, Priority.HIGH);

    await tester.tap(find.text('Deadline'));
    await tester.pumpAndSettle();
    expect(find.byType(MonthCalendar), findsOneWidget);
    expect(find.text(task.title), findsOneWidget);
    expect(find.text(subtask.title), findsOneWidget);

    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(find.byType(WeekScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(CheckboxListTile, subtask.title));
    await tester.pumpAndSettle();
    expect(subtask.isCompleted, isTrue);
    expect(task.status, Status.TODO);
    await tester.tap(find.widgetWithText(CheckboxListTile, task.title));
    await tester.pumpAndSettle();
    expect(task.status, Status.DONE);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('No task'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.task_alt));
    await tester.pumpAndSettle();
    expect(find.text('Completed tasks'), findsOneWidget);
    await tester.tap(find.text(task.title));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TaskDetailForm>(find.byType(TaskDetailForm)).reviewOnly,
      isTrue,
    );
    expect(find.text(subtask.title), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelled task edits do not change calendar subtasks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: FinlishScreen()));
    final service = tester
        .widget<TaskScreen>(find.byType(TaskScreen))
        .taskService!;
    final task = service.addTask(
      title: 'Original task',
      deadline: DateUtils.dateOnly(DateTime.now()),
    );
    final subtask = Subtask(
      title: 'Original subtask',
      description: 'Keep this description',
      deadline: task.deadline,
      priority: Priority.HIGH,
    );
    task.subtasks.add(subtask);

    await tester.tap(find.text('Deadline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(task.title));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Unsaved task');
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Task'));
    await tester.pumpAndSettle();

    expect(task.title, 'Original task');
    expect(task.subtasks.single, same(subtask));
    expect(subtask.isCompleted, isFalse);
    expect(subtask.description, 'Keep this description');
    expect(subtask.priority, Priority.HIGH);
    await tester.tap(find.text('Deadline'));
    await tester.pumpAndSettle();
    expect(find.text('Original task'), findsOneWidget);
    expect(find.text('Original subtask'), findsOneWidget);
    expect(find.text('Unsaved task'), findsNothing);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, subtask.title),
          )
          .value,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });
}
