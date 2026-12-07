import 'dateOnly.dart';
import 'scheduleItem_model.dart';
import 'task.dart';

class PlannerDay {
  final DateOnly date;
  final List<Task> tasks;
  final List<ScheduleItem> scheduleItems;
  final List<String> plannedTaskIds;
  final int completedCount;

  PlannerDay({ required this.date, required this.tasks, required this.scheduleItems, required this.plannedTaskIds, required this.completedCount,});

  int get plannedCount {
    return plannedTaskIds.length + scheduleItems.length;
  }

  bool isTaskPlanned(Task task) {
    for (final id in plannedTaskIds) {
      if (id == task.id) return true;
    }

    return false;
  }

  bool get hasPlanMark {
    return plannedTaskIds.isNotEmpty || scheduleItems.isNotEmpty;
  }

}
