import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';

class ReminderScheduleUtils {
  const ReminderScheduleUtils._();

  static ({DateTime start, DateTime end}) defaultTimeRange(
    DateTime initialDate,
  ) {
    final DateTime now = DateTime.now();
    final int defaultStartHour = now.hour < AppDimensions.defaultStartHourMax
        ? now.hour + 1
        : AppDimensions.defaultStartHourMax;

    final DateTime start = DateTime(
      initialDate.year,
      initialDate.month,
      initialDate.day,
      defaultStartHour,
    );
    final DateTime end = DateTime(
      initialDate.year,
      initialDate.month,
      initialDate.day,
      defaultStartHour + 1,
    );

    return (start: start, end: end);
  }

  static ({DateTime start, DateTime end}) allDayRange(DateTime date) {
    return (
      start: CalendarDateUtils.normalizeDate(date),
      end: DateTime(
        date.year,
        date.month,
        date.day,
        AppDimensions.allDayEndHour,
        AppDimensions.allDayEndMinute,
      ),
    );
  }

  static String formatSchedule(CalendarReminder reminder) {
    if (reminder.isAllDay) {
      return AppStrings.allDayLabel;
    }

    if (CalendarDateUtils.isSameDay(
      reminder.startDateTime,
      reminder.endDateTime,
    )) {
      return '${GDateFormat.time(reminder.startDateTime)}'
          '${AppStrings.dateRangeSeparator}'
          '${GDateFormat.time(reminder.endDateTime)}';
    }

    return '${GDateFormat.shortMonthDayTime(reminder.startDateTime)}'
        '${AppStrings.dateRangeSeparator}'
        '${GDateFormat.shortMonthDayTime(reminder.endDateTime)}';
  }

  static String formatDetailedSchedule(CalendarReminder reminder) {
    if (reminder.isAllDay) {
      final bool isSameDay = CalendarDateUtils.isSameDay(
        reminder.startDateTime,
        reminder.endDateTime,
      );
      final String startLabel = GDateFormat.fullDate(reminder.startDateTime);
      if (isSameDay) {
        return '${AppStrings.allDayLabel}'
            '${AppStrings.relativeDateSeparator}$startLabel';
      }

      return '$startLabel${AppStrings.dateRangeSeparator}'
          '${GDateFormat.fullDate(reminder.endDateTime)}';
    }

    if (CalendarDateUtils.isSameDay(
      reminder.startDateTime,
      reminder.endDateTime,
    )) {
      return '${GDateFormat.fullDate(reminder.startDateTime)}'
          '${AppStrings.relativeDateSeparator}'
          '${GDateFormat.time(reminder.startDateTime)}'
          '${AppStrings.dateRangeSeparator}'
          '${GDateFormat.time(reminder.endDateTime)}';
    }

    return '${GDateFormat.scheduleDateTime(reminder.startDateTime)}'
        '${AppStrings.dateRangeSeparator}'
        '${GDateFormat.scheduleDateTime(reminder.endDateTime)}';
  }

  static int to12Hour(int hour24) {
    final int remainder = hour24 % AppDimensions.hoursPerHalfDay;
    return remainder == 0 ? AppDimensions.hoursPerHalfDay : remainder;
  }

  static int to24Hour({required int hour12, required bool isPm}) {
    if (isPm) {
      return hour12 == AppDimensions.hoursPerHalfDay
          ? AppDimensions.hoursPerHalfDay
          : hour12 + AppDimensions.hoursPerHalfDay;
    }

    return hour12 == AppDimensions.hoursPerHalfDay ? 0 : hour12;
  }
}
