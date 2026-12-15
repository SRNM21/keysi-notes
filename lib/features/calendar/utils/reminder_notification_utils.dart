import 'dart:math' as math;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';
import 'package:keysi_notes/features/calendar/utils/reminder_schedule_utils.dart';

class ScheduledReminderTrigger {
  final int id;
  final DateTime triggerTime;
  final DateTimeComponents? matchDateTimeComponents;

  const ScheduledReminderTrigger({
    required this.id,
    required this.triggerTime,
    this.matchDateTimeComponents,
  });
}

class ReminderNotificationUtils {
  const ReminderNotificationUtils._();

  static List<int> notificationIdsForReminder(String reminderId) {
    int hash = 0;
    for (final int unit in reminderId.codeUnits) {
      hash =
          ((hash * AppDimensions.notificationIdHashPrime) + unit) &
          AppDimensions.notificationIdMask;
    }

    final int maxBucket =
        AppDimensions.notificationIdMask ~/
        AppDimensions.notificationIdBaseDivisor;
    final int baseId =
        (hash % maxBucket) * AppDimensions.notificationIdBaseDivisor;

    return List<int>.generate(
      AppDimensions.reminderNotificationSlotCount,
      (int slot) => baseId + slot,
    );
  }

  static DateTime effectiveEventStart(CalendarReminder reminder) {
    if (!reminder.isAllDay) {
      return reminder.startDateTime;
    }

    return DateTime(
      reminder.startDateTime.year,
      reminder.startDateTime.month,
      reminder.startDateTime.day,
      AppDimensions.allDayReminderHour,
    );
  }

  static String buildNotificationBody(CalendarReminder reminder) {
    return AppStrings.reminderNotificationBody(
      ReminderScheduleUtils.formatSchedule(reminder),
      reminder.alert.displayLabel,
    );
  }

  static List<ScheduledReminderTrigger> buildTriggers(
    CalendarReminder reminder, {
    DateTime? now,
  }) {
    final DateTime referenceNow = now ?? DateTime.now();
    if (!reminder.isReminderEnabled ||
        reminder.isCompletedAt(now: referenceNow)) {
      return const <ScheduledReminderTrigger>[];
    }

    final DateTime baseStart = effectiveEventStart(reminder);
    final List<int> ids = notificationIdsForReminder(reminder.id);

    return switch (reminder.repeat) {
      ReminderRepeat.never => _buildSingleTrigger(
        id: ids.first,
        baseStart: baseStart,
        alert: reminder.alert,
        now: referenceNow,
      ),
      ReminderRepeat.daily => _buildDailyTrigger(
        id: ids.first,
        baseStart: baseStart,
        alert: reminder.alert,
        now: referenceNow,
      ),
      ReminderRepeat.weekdays => _buildWeekdayTriggers(
        ids: ids,
        baseStart: baseStart,
        alert: reminder.alert,
        now: referenceNow,
      ),
      ReminderRepeat.weekly => _buildWeeklyTrigger(
        id: ids.first,
        baseStart: baseStart,
        alert: reminder.alert,
        now: referenceNow,
      ),
      ReminderRepeat.monthly => _buildMonthlyTrigger(
        id: ids.first,
        baseStart: baseStart,
        alert: reminder.alert,
        now: referenceNow,
      ),
      ReminderRepeat.yearly => _buildYearlyTrigger(
        id: ids.first,
        baseStart: baseStart,
        alert: reminder.alert,
        now: referenceNow,
      ),
    };
  }

  static List<ScheduledReminderTrigger> _buildSingleTrigger({
    required int id,
    required DateTime baseStart,
    required ReminderAlert alert,
    required DateTime now,
  }) {
    final DateTime alertTrigger = alert.triggerTimeFor(baseStart);
    if (alertTrigger.isAfter(now)) {
      return <ScheduledReminderTrigger>[
        ScheduledReminderTrigger(id: id, triggerTime: alertTrigger),
      ];
    }

    if (baseStart.isAfter(now)) {
      return <ScheduledReminderTrigger>[
        ScheduledReminderTrigger(id: id, triggerTime: baseStart),
      ];
    }

    return const <ScheduledReminderTrigger>[];
  }

  static List<ScheduledReminderTrigger> _buildDailyTrigger({
    required int id,
    required DateTime baseStart,
    required ReminderAlert alert,
    required DateTime now,
  }) {
    DateTime occurrence = baseStart;
    if (alert.triggerTimeFor(occurrence).isBefore(now)) {
      final int dayDiff = now.difference(occurrence).inDays;
      if (dayDiff > 1) {
        occurrence = occurrence.add(Duration(days: dayDiff - 1));
      }
      while (!alert.triggerTimeFor(occurrence).isAfter(now)) {
        occurrence = _addDaysPreservingTime(occurrence, 1);
      }
    }

    return <ScheduledReminderTrigger>[
      ScheduledReminderTrigger(
        id: id,
        triggerTime: alert.triggerTimeFor(occurrence),
        matchDateTimeComponents: DateTimeComponents.time,
      ),
    ];
  }

  static List<ScheduledReminderTrigger> _buildWeeklyTrigger({
    required int id,
    required DateTime baseStart,
    required ReminderAlert alert,
    required DateTime now,
  }) {
    DateTime occurrence = baseStart;
    if (!alert.triggerTimeFor(occurrence).isAfter(now)) {
      final int weekDiff =
          now.difference(occurrence).inDays ~/ AppDimensions.daysPerWeek;
      if (weekDiff > 1) {
        occurrence = _addDaysPreservingTime(
          occurrence,
          (weekDiff - 1) * AppDimensions.daysPerWeek,
        );
      }
      while (!alert.triggerTimeFor(occurrence).isAfter(now)) {
        occurrence = _addDaysPreservingTime(
          occurrence,
          AppDimensions.daysPerWeek,
        );
      }
    }

    return <ScheduledReminderTrigger>[
      ScheduledReminderTrigger(
        id: id,
        triggerTime: alert.triggerTimeFor(occurrence),
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      ),
    ];
  }

  static List<ScheduledReminderTrigger> _buildWeekdayTriggers({
    required List<int> ids,
    required DateTime baseStart,
    required ReminderAlert alert,
    required DateTime now,
  }) {
    final List<ScheduledReminderTrigger> triggers =
        <ScheduledReminderTrigger>[];

    for (int slot = 0; slot < ids.length; slot++) {
      final int targetWeekday = DateTime.monday + slot;
      final int daysUntilWeekday =
          (targetWeekday - baseStart.weekday + AppDimensions.daysPerWeek) %
          AppDimensions.daysPerWeek;
      DateTime occurrence = _addDaysPreservingTime(baseStart, daysUntilWeekday);

      if (!alert.triggerTimeFor(occurrence).isAfter(now)) {
        final int weekDiff =
            now.difference(occurrence).inDays ~/ AppDimensions.daysPerWeek;
        if (weekDiff > 1) {
          occurrence = _addDaysPreservingTime(
            occurrence,
            (weekDiff - 1) * AppDimensions.daysPerWeek,
          );
        }
        while (!alert.triggerTimeFor(occurrence).isAfter(now)) {
          occurrence = _addDaysPreservingTime(
            occurrence,
            AppDimensions.daysPerWeek,
          );
        }
      }

      triggers.add(
        ScheduledReminderTrigger(
          id: ids[slot],
          triggerTime: alert.triggerTimeFor(occurrence),
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        ),
      );
    }

    return triggers;
  }

  static List<ScheduledReminderTrigger> _buildMonthlyTrigger({
    required int id,
    required DateTime baseStart,
    required ReminderAlert alert,
    required DateTime now,
  }) {
    int year = baseStart.year;
    int month = baseStart.month;
    DateTime occurrence = baseStart;

    while (!alert.triggerTimeFor(occurrence).isAfter(now)) {
      month++;
      if (month > AppDimensions.calendarMonthsPerYear) {
        month = 1;
        year++;
      }
      final int clampedDay = math.min(
        baseStart.day,
        CalendarDateUtils.getDaysInMonth(year, month),
      );
      occurrence = DateTime(
        year,
        month,
        clampedDay,
        baseStart.hour,
        baseStart.minute,
      );
    }

    return <ScheduledReminderTrigger>[
      ScheduledReminderTrigger(
        id: id,
        triggerTime: alert.triggerTimeFor(occurrence),
        matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
      ),
    ];
  }

  static List<ScheduledReminderTrigger> _buildYearlyTrigger({
    required int id,
    required DateTime baseStart,
    required ReminderAlert alert,
    required DateTime now,
  }) {
    int year = baseStart.year;
    DateTime occurrence = baseStart;

    while (!alert.triggerTimeFor(occurrence).isAfter(now)) {
      year++;
      final int clampedDay = math.min(
        baseStart.day,
        CalendarDateUtils.getDaysInMonth(year, baseStart.month),
      );
      occurrence = DateTime(
        year,
        baseStart.month,
        clampedDay,
        baseStart.hour,
        baseStart.minute,
      );
    }

    return <ScheduledReminderTrigger>[
      ScheduledReminderTrigger(
        id: id,
        triggerTime: alert.triggerTimeFor(occurrence),
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      ),
    ];
  }

  static DateTime _addDaysPreservingTime(DateTime date, int days) {
    return DateTime(
      date.year,
      date.month,
      date.day + days,
      date.hour,
      date.minute,
    );
  }
}
