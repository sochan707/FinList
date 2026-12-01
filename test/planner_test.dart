import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/model/dateOnly.dart';
import '../lib/model/scheduleItem_model.dart';
import '../lib/model/task.dart';
import '../lib/service/Schedule_service.dart';
import '../lib/service/planner_service.dart';

void main() {
  test('counts completed tasks on their planned day', () {
    final date = DateOnly(day: 16, month: 11, year: 2026);
    final tasks = [
      Task(
        id: 'T1',
        title: 'Homework',
        workDay: date,
        isCompleted: true,
      ),
    ];

    final planner = PlannerService(
      tasks: tasks,
      scheduleService: ScheduleService(),
    );

    final result = planner.getDay(date);

    expect(result.completedCount, 1);
  });

  test('shows a task once when it is planned and due on the same day', () {
    final date = DateOnly(day: 16, month: 11, year: 2026);
    final task = Task(
      id: 'T1',
      title: 'Homework',
      workDay: date,
      dueDate: date,
    );

    final planner = PlannerService(
      tasks: [task],
      scheduleService: ScheduleService(),
    );

    final result = planner.getDay(date);

    expect(result.tasks.length, 1);
    expect(result.tasks.first.id, 'T1');
    expect(result.isTaskPlanned(task), true);
    expect(result.isTaskDue(task), true);
  });

  test('completed tasks stay visible without Plan or Due marks', () {
    final date = DateOnly(day: 16, month: 11, year: 2026);
    final task = Task(
      id: 'T1',
      title: 'Finished homework',
      workDay: date,
      dueDate: date,
      isCompleted: true,
    );

    final planner = PlannerService(
      tasks: [task],
      scheduleService: ScheduleService(),
    );

    final result = planner.getDay(date);

    expect(result.tasks.length, 1);
    expect(result.isTaskPlanned(task), false);
    expect(result.isTaskDue(task), false);
    expect(result.plannedCount, 0);
    expect(result.dueCount, 0);
    expect(result.completedCount, 1);
  });

  test('includes schedule activities in the Plan count', () {
    final date = DateOnly(day: 16, month: 11, year: 2026);
    final schedules = ScheduleService();

    schedules.addSchedule(
      ScheduleItem(
        id: 'C1',
        title: 'Math',
        scheduleType: ScheduleType.classSession,
        startDate: date,
        endDate: date,
        startTime: const TimeOfDay(hour: 9, minute: 0),
        endTime: const TimeOfDay(hour: 10, minute: 0),
      ),
    );

    final planner = PlannerService(
      tasks: [],
      scheduleService: schedules,
    );

    final result = planner.getDay(date);

    expect(result.scheduleItems.length, 1);
    expect(result.scheduleItems.first.id, 'C1');
    expect(result.plannedCount, 1);
    expect(result.hasPlanMark, true);
  });

  test('reads every day in the selected date range', () {
    final planner = PlannerService(
      tasks: [],
      scheduleService: ScheduleService(),
    );

    final days = planner.getDays(
      DateOnly(day: 16, month: 11, year: 2026),
      DateOnly(day: 18, month: 11, year: 2026),
    );

    expect(days.length, 3);
    expect(days.first.date.day, 16);
    expect(days.last.date.day, 18);
  });

  test('returns incomplete tasks due within the selected range', () {
    final tasks = [
      Task(
        id: 'T1',
        title: 'Due soon',
        workDay: DateOnly(day: 16, month: 11, year: 2026),
        dueDate: DateOnly(day: 18, month: 11, year: 2026),
      ),
      Task(
        id: 'T2',
        title: 'Already done',
        workDay: DateOnly(day: 16, month: 11, year: 2026),
        dueDate: DateOnly(day: 17, month: 11, year: 2026),
        isCompleted: true,
      ),
    ];

    final planner = PlannerService(
      tasks: tasks,
      scheduleService: ScheduleService(),
    );

    final result = planner.getUpcomingDeadlines(
      fromDate: DateOnly(day: 16, month: 11, year: 2026),
      daysAhead: 3,
    );

    expect(result.length, 1);
    expect(result.first.id, 'T1');
  });
}