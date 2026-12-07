import '../model/scheduleItem_model.dart';
import '../model/dateOnly.dart';
import 'dateOnly_service.dart';
import '../model/scheduleException_model.dart';

class ScheduleService {
  final List<ScheduleItem> _schedules = [];
  final List<ScheduleException> _exceptions = [];

  void validateSchedule(ScheduleItem schedule){
    final repeatEndDate = schedule.repeatEndDate;

    final start = DateTime(
      schedule.startDate.year,
      schedule.startDate.month,
      schedule.startDate.day,

      schedule.startTime.hour,
      schedule.startTime.minute,
    );

    final end = DateTime(
      schedule.endDate.year,
      schedule.endDate.month,
      schedule.endDate.day,

      schedule.endTime.hour,
      schedule.endTime.minute,
    );

    // ! Title cannot be empty
    if(schedule.title.trim().isEmpty){
      throw ArgumentError('Title is required');
    }

    // ! End date or time CANNOT BE BEFORE Start date nor time
    if(!(end.isAfter(start))){
      throw ArgumentError('End must be after start');
    }

    // ! Check repeatEndDate
    if(repeatEndDate != null){
      final firstRepeatDate = DateTime(
        schedule.startDate.year,
        schedule.startDate.month,
        schedule.startDate.day,
      );
      
      final lastRepeatDate = DateTime(
        repeatEndDate.year,
        repeatEndDate.month,
        repeatEndDate.day
      );

      // ! Cannot have repeatEndDate without repeatWeekly
      if(schedule.isRepeatsWeekly == false){
        throw ArgumentError('Only weekly items can have a repeat end date');
      }

      // ! Repeat end date CANNOT be before start date
      if (lastRepeatDate.isBefore(firstRepeatDate)) {
        throw ArgumentError('Repeat end date cannot be before start date');
      }
    }
  }

  void addSchedule(ScheduleItem schedule){
    validateSchedule(schedule);
    _schedules.add(schedule);
  }

  void deleteNonRepeatingSchedule(String id) {
    ScheduleItem? schedule = _findSchedule(id);

    if(schedule == null){
      throw Exception("Schedule cannot be found!");
    }

    if (schedule.isRepeatsWeekly) {
      throw Exception('This method only deletes non-repeated schedules');
    }

    _schedules.remove(schedule);
  }

  void updateNonRepeatingSchedule(ScheduleItem updated) {
    ScheduleItem? schedule = _findSchedule(updated.id);

    if (schedule == null) {
      throw Exception('Schedule cannot be found!');
    }

    if (schedule.isRepeatsWeekly || updated.isRepeatsWeekly) {
      throw Exception('This method only edits non-repeated schedules');
    }

    validateSchedule(updated);

    final index = _schedules.indexOf(schedule);
    _schedules[index] = updated;
  }

  void editWeeklyRepeatOnDate(String scheduleItemId, DateOnly originalDate, ScheduleItem replacement) {
    final schedule = _findSchedule(scheduleItemId);

    if (schedule == null || !schedule.isRepeatsWeekly || !_weeklyRepeatOnDate(schedule, originalDate)) {
      throw Exception('No weekly occurrence on this date');
    }

    if (replacement.isRepeatsWeekly) {
      throw ArgumentError('A single-date replacement cannot repeat');
    }

    validateSchedule(replacement);

    final edited = ScheduleException(
      scheduleItemId: scheduleItemId,
      originalDate: originalDate,
      replacement: replacement,
    );

    final existing = _findException(scheduleItemId, originalDate);
    if (existing == null) {
      _exceptions.add(edited);
    } else {
      _exceptions[_exceptions.indexOf(existing)] = edited;
    }
  }

  void cancelWeeklyRepeatOnDate(String scheduleItemId, DateOnly originalDate) {
    ScheduleItem? schedule = _findSchedule(scheduleItemId);
    ScheduleException? exception = _findException(scheduleItemId, originalDate);

    if (schedule == null || !schedule.isRepeatsWeekly || !_weeklyRepeatOnDate(schedule, originalDate)) {
      throw Exception('No weekly occurrence on this date');
    }

    final cancelled = ScheduleException(scheduleItemId: scheduleItemId, originalDate: originalDate, isCancelled: true);

    if (exception == null) {
      _exceptions.add(cancelled);
    } else {
      _exceptions[_exceptions.indexOf(exception)] = cancelled;
    }
  }

  ScheduleItem? _findSchedule(String id){
    for(var s in _schedules){
      if(s.id == id){
        return s;
      }
    }
    return null;
  }

  ScheduleException? _findException(String id, DateOnly originalDate){
    for(var e in _exceptions){
      if(e.scheduleItemId == id && e.originalDate.isSameDay(originalDate)){
        return e;
      }
    }
    return null;
  }

  List<ScheduleItem> getNonRepeatingSchedulesForDate(DateOnly date){
    final List<ScheduleItem> results = [];
    final requestedDay = DateTime(date.year, date.month, date.day);

    // ! Find the non-repeated schedule of the requested day
    for(var s in _schedules){
      if (s.isRepeatsWeekly) {
        continue;
      }

      final startDay = DateTime(
        s.startDate.year,
        s.startDate.month,
        s.startDate.day
      );

      final endDay = DateTime(
        s.endDate.year,
        s.endDate.month,
        s.endDate.day
      );

      if(!(requestedDay.isBefore(startDay)) && !(requestedDay.isAfter(endDay))){
        results.add(s);
      }
    }
    return results;
  }
  
  bool _weeklyRepeatOnDate(ScheduleItem schedule, DateOnly date) {
    final requestedDay = DateTime(date.year, date.month, date.day);
    final repeatEndDate = schedule.repeatEndDate;

    if (!(schedule.isRepeatsWeekly)) {
      return false;
    }

    final firstDay = DateTime(
      schedule.startDate.year,
      schedule.startDate.month,
      schedule.startDate.day,
    );

    if (requestedDay.isBefore(firstDay)) {
      return false;
    }
    
    if (repeatEndDate != null) {
      final lastDay = DateTime(
        repeatEndDate.year,
        repeatEndDate.month,
        repeatEndDate.day,
      );

      if (requestedDay.isAfter(lastDay)) {
        return false;
      }
    }

    return requestedDay.weekday == firstDay.weekday;
  }

  List<ScheduleItem> getWeeklySchedulesOnDate(DateOnly date) {
    final List<ScheduleItem> results = [];
    final dateService = DateOnlyService();
    final requestedDay = DateTime(date.year, date.month, date.day);

    for (var s in _schedules) {
      if (!(s.isRepeatsWeekly)) continue;

      DateOnly dayToCheck = date;

      final firstStart = DateTime(
        s.startDate.year,
        s.startDate.month,
        s.startDate.day,
      );

      final firstEnd = DateTime(
        s.endDate.year,
        s.endDate.month,
        s.endDate.day,
      );
      
      final daysCovered = firstEnd.difference(firstStart).inDays;

      for (var i = 0; i <= daysCovered; i++) {
        if (_weeklyRepeatOnDate(s, dayToCheck)) {
          ScheduleException? exception = _findException(s.id, dayToCheck);
          if (exception == null) {
            results.add(s);
          }
          break;
        }

        dayToCheck = dateService.addDays(dayToCheck, -1);
      }
    }

    for (final exception in _exceptions) {
      final replacement = exception.replacement;
      if (replacement == null) continue;

      final startDay = DateTime(
        replacement.startDate.year,
        replacement.startDate.month,
        replacement.startDate.day,
      );
      final endDay = DateTime(
        replacement.endDate.year,
        replacement.endDate.month,
        replacement.endDate.day,
      );

      if (!requestedDay.isBefore(startDay) &&
          !requestedDay.isAfter(endDay)) {
        results.add(replacement);
      }
    }

    return results;
  }

  List<ScheduleItem> getSchedulesForDate(DateOnly date) {
    final results = getNonRepeatingSchedulesForDate(date);

    results.addAll(getWeeklySchedulesOnDate(date));

    return results;
  }
}