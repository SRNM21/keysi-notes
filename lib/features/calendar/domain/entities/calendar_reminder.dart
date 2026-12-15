import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/features/calendar/domain/entities/reminder_alert.dart';
import 'package:keysi_notes/features/calendar/domain/types/calendar_reminder_status.dart';
import 'package:keysi_notes/features/calendar/domain/types/reminder_repeat.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';

export 'package:keysi_notes/features/calendar/domain/entities/reminder_alert.dart';
export 'package:keysi_notes/features/calendar/domain/types/calendar_reminder_status.dart';
export 'package:keysi_notes/features/calendar/domain/types/reminder_alert_unit.dart';
export 'package:keysi_notes/features/calendar/domain/types/reminder_repeat.dart';

class CalendarReminder extends Equatable {
  final String id;
  final String title;
  final bool isAllDay;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final ReminderRepeat repeat;
  final ReminderAlert alert;
  final bool isReminderEnabled;

  const CalendarReminder({
    required this.id,
    required this.title,
    this.isAllDay = false,
    required this.startDateTime,
    required this.endDateTime,
    this.repeat = ReminderRepeat.never,
    this.alert = const ReminderAlert.atStart(),
    this.isReminderEnabled = true,
  });

  DateTime get date => CalendarDateUtils.normalizeDate(startDateTime);

  CalendarReminderStatus statusAt({DateTime? occurrenceDate, DateTime? now}) {
    final DateTime referenceNow = now ?? DateTime.now();

    if (repeat != ReminderRepeat.never && occurrenceDate == null) {
      if (occursOnDate(referenceNow)) {
        final ({DateTime start, DateTime end}) todayWindow = _windowForDate(
          referenceNow,
        );
        if (!referenceNow.isBefore(todayWindow.start) &&
            !referenceNow.isAfter(todayWindow.end)) {
          return CalendarReminderStatus.ongoing;
        }
      }
      return CalendarReminderStatus.upcoming;
    }

    final ({DateTime start, DateTime end}) window =
        repeat == ReminderRepeat.never
        ? _nonRepeatingWindow()
        : _windowForDate(occurrenceDate!);

    if (referenceNow.isAfter(window.end)) {
      return CalendarReminderStatus.completed;
    }

    if (!referenceNow.isBefore(window.start)) {
      return CalendarReminderStatus.ongoing;
    }

    return CalendarReminderStatus.upcoming;
  }

  bool isCompletedAt({DateTime? occurrenceDate, DateTime? now}) =>
      statusAt(occurrenceDate: occurrenceDate, now: now) ==
      CalendarReminderStatus.completed;

  ({DateTime start, DateTime end}) _nonRepeatingWindow() {
    if (isAllDay) {
      return (
        start: CalendarDateUtils.normalizeDate(startDateTime),
        end: _endOfDay(endDateTime),
      );
    }

    return (
      start: startDateTime,
      end: endDateTime.isAfter(startDateTime) ? endDateTime : startDateTime,
    );
  }

  ({DateTime start, DateTime end}) _windowForDate(DateTime date) {
    final DateTime day = CalendarDateUtils.normalizeDate(date);
    if (isAllDay) {
      return (start: day, end: _endOfDay(day));
    }

    final Duration duration = endDateTime.isAfter(startDateTime)
        ? endDateTime.difference(startDateTime)
        : Duration.zero;
    final DateTime start = DateTime(
      day.year,
      day.month,
      day.day,
      startDateTime.hour,
      startDateTime.minute,
      startDateTime.second,
    );

    return (start: start, end: start.add(duration));
  }

  DateTime _endOfDay(DateTime date) => DateTime(
    date.year,
    date.month,
    date.day,
    AppDimensions.allDayEndHour,
    AppDimensions.allDayEndMinute,
    AppDimensions.allDayEndSecond,
    AppDimensions.allDayEndMillisecond,
  );

  bool occursOnDate(DateTime targetDate) {
    final int targetYear = targetDate.year;
    final int targetMonth = targetDate.month;
    final int targetDay = targetDate.day;

    if (targetYear < startDateTime.year ||
        (targetYear == startDateTime.year &&
            (targetMonth < startDateTime.month ||
                (targetMonth == startDateTime.month &&
                    targetDay < startDateTime.day)))) {
      return false;
    }

    return switch (repeat) {
      ReminderRepeat.never =>
        targetYear < endDateTime.year ||
            (targetYear == endDateTime.year &&
                (targetMonth < endDateTime.month ||
                    (targetMonth == endDateTime.month &&
                        targetDay <= endDateTime.day))),
      ReminderRepeat.daily => true,
      ReminderRepeat.weekdays =>
        targetDate.weekday >= DateTime.monday &&
            targetDate.weekday <= DateTime.friday,
      ReminderRepeat.weekly => targetDate.weekday == startDateTime.weekday,
      ReminderRepeat.monthly =>
        targetDay ==
            math.min(
              startDateTime.day,
              CalendarDateUtils.getDaysInMonth(targetYear, targetMonth),
            ),
      ReminderRepeat.yearly =>
        targetMonth == startDateTime.month &&
            targetDay ==
                math.min(
                  startDateTime.day,
                  CalendarDateUtils.getDaysInMonth(targetYear, targetMonth),
                ),
    };
  }

  CalendarReminder copyWith({
    String? id,
    String? title,
    bool? isAllDay,
    DateTime? startDateTime,
    DateTime? endDateTime,
    ReminderRepeat? repeat,
    ReminderAlert? alert,
    bool? isReminderEnabled,
  }) {
    return CalendarReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      isAllDay: isAllDay ?? this.isAllDay,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      repeat: repeat ?? this.repeat,
      alert: alert ?? this.alert,
      isReminderEnabled: isReminderEnabled ?? this.isReminderEnabled,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    isAllDay,
    startDateTime,
    endDateTime,
    repeat,
    alert,
    isReminderEnabled,
  ];
}
