import '../model/dateOnly.dart';
import '../model/plannerDay.dart';
import '../model/task.dart';
import 'Schedule_service.dart';
import 'dateOnly_service.dart';

class PlannerService {
  // Pass the same list used by TaskService and GoalService.
  final List<Task> tasks;
  final ScheduleService scheduleService;
  final DateOnlyService dateService;

  PlannerService({ required this.tasks, required this.scheduleService, DateOnlyService? dateService,}) 
  : dateService = dateService ?? DateOnlyService();

  PlannerDay getDay(DateOnly date) {
    final dayTasks = <Task>[];
    final plannedTaskIds = <String>[];
    var completedCount = 0;

    for (final task in tasks) {
      final plannedToday = task.workDay.isSameDay(date);
      if (plannedToday) {
        dayTasks.add(task);
      }

      if (plannedToday && task.isCompleted) {
        completedCount++;
      }

      if (plannedToday && !task.isCompleted) {
        plannedTaskIds.add(task.id);
      }

    }

    final scheduleItems = scheduleService.getSchedulesForDate(date);

    return PlannerDay( date: date,tasks: dayTasks, scheduleItems: scheduleItems, plannedTaskIds: plannedTaskIds,completedCount: completedCount, );
  }

  List<PlannerDay> getDays(DateOnly startDate, DateOnly endDate) {
    if (_isBefore(endDate, startDate)) {
      throw ArgumentError('End date cannot be before start date');
    }

    final days = <PlannerDay>[];
    var date = startDate;

    while (!_isBefore(endDate, date)) {
      days.add(getDay(date));
      date = dateService.addDays(date, 1);
    }

    return days;
  }

  bool _isBefore(DateOnly first, DateOnly second) {
    if (first.year < second.year) return true;
    if (first.year > second.year) return false;

    if (first.month < second.month) return true;
    if (first.month > second.month) return false;

    return first.day < second.day;
  }
}
