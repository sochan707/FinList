import '../model/dateOnly.dart';
import '../model/scheduleItem_model.dart';
import '../model/task.dart';
import 'Schedule_service.dart';
import 'dateOnly_service.dart';

class PlannerDay {
  final DateOnly date;
  final List<Task> tasks;
  final List<ScheduleItem> scheduleItems;
  final List<String> plannedTaskIds;
  final List<String> dueTaskIds;
  final int completedCount;

  PlannerDay({ required this.date, required this.tasks, required this.scheduleItems, required this.plannedTaskIds, required this.dueTaskIds, required this.completedCount,});

  int get plannedCount {
    return plannedTaskIds.length + scheduleItems.length;
  }

  int get dueCount {
    return dueTaskIds.length;
  }

  bool isTaskPlanned(Task task) {
    for (final id in plannedTaskIds) {
      if (id == task.id) return true;
    }

    return false;
  }

  bool isTaskDue(Task task) {
    for (final id in dueTaskIds) {
      if (id == task.id) return true;
    }

    return false;
  }

  bool get hasPlanMark {
    return plannedTaskIds.isNotEmpty || scheduleItems.isNotEmpty;
  }

  bool get hasDueMark {
    return dueTaskIds.isNotEmpty;
  }
}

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
    final dueTaskIds = <String>[];
    var completedCount = 0;

    for (final task in tasks) {
      final plannedToday = task.workDay.isSameDay(date);
      var dueToday = false;

      if (task.dueDate != null) {
        dueToday = task.dueDate!.isSameDay(date);
      }

      if (plannedToday || dueToday) {
        dayTasks.add(task);
      }

      if (plannedToday && task.isCompleted) {
        completedCount++;
      }

      if (plannedToday && !task.isCompleted) {
        plannedTaskIds.add(task.id);
      }

      if (dueToday && !task.isCompleted) {
        dueTaskIds.add(task.id);
      }
    }

    final scheduleItems = scheduleService.getSchedulesForDate(date);

    return PlannerDay( date: date,tasks: dayTasks, scheduleItems: scheduleItems, plannedTaskIds: plannedTaskIds,dueTaskIds: dueTaskIds,completedCount: completedCount, );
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

  List<Task> getUpcomingDeadlines({ required DateOnly fromDate, required int daysAhead,})
   {
    if (daysAhead < 0) {
      throw ArgumentError('daysAhead cannot be negative');
    }

    final endDate = dateService.addDays(fromDate, daysAhead);
    final result = <Task>[];

    for (final task in tasks) {
      if (task.isCompleted || task.dueDate == null) {
        continue;
      }

      final dueDate = task.dueDate!;
      final beforeStart = _isBefore(dueDate, fromDate);
      final afterEnd = _isBefore(endDate, dueDate);

      if (!beforeStart && !afterEnd) {
        result.add(task);
      }
    }

    return result;
  }

  bool _isBefore(DateOnly first, DateOnly second) {
    if (first.year < second.year) return true;
    if (first.year > second.year) return false;

    if (first.month < second.month) return true;
    if (first.month > second.month) return false;

    return first.day < second.day;
  }
}
