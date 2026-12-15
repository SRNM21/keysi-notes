import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/calendar/domain/types/reminder_alert_unit.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';

class ReminderAlert extends Equatable {
  final int value;
  final ReminderAlertUnit unit;
  final bool isCustom;

  const ReminderAlert({
    required this.value,
    required this.unit,
    this.isCustom = false,
  }) : assert(value >= 0, 'Reminder alert offset must be non-negative');

  const ReminderAlert.atStart()
    : value = 0,
      unit = ReminderAlertUnit.minutes,
      isCustom = false;

  bool get isAtStart => value == 0;

  String get displayLabel {
    if (isAtStart) {
      return AppStrings.whenEventStartsLabel;
    }
    return AppStrings.alertBeforeLabel(value, unit.labelFor(value));
  }

  DateTime triggerTimeFor(DateTime eventStart) {
    if (isAtStart) return eventStart;

    return switch (unit) {
      ReminderAlertUnit.minutes => eventStart.subtract(
        Duration(minutes: value),
      ),
      ReminderAlertUnit.hours => eventStart.subtract(Duration(hours: value)),
      ReminderAlertUnit.days => DateTime(
        eventStart.year,
        eventStart.month,
        eventStart.day - value,
        eventStart.hour,
        eventStart.minute,
      ),
      ReminderAlertUnit.months => _subtractMonths(eventStart, value),
    };
  }

  static DateTime _subtractMonths(DateTime date, int months) {
    final int totalMonths =
        (date.year * AppDimensions.calendarMonthsPerYear) +
        (date.month - 1) -
        months;
    final int targetYear = totalMonths ~/ AppDimensions.calendarMonthsPerYear;
    final int targetMonth =
        (totalMonths % AppDimensions.calendarMonthsPerYear) + 1;
    final int maxDay = CalendarDateUtils.getDaysInMonth(
      targetYear,
      targetMonth,
    );
    final int clampedDay = math.min(date.day, maxDay);

    return DateTime(
      targetYear,
      targetMonth,
      clampedDay,
      date.hour,
      date.minute,
    );
  }

  static const List<ReminderAlert> presets = <ReminderAlert>[
    ReminderAlert.atStart(),
    ReminderAlert(value: 5, unit: ReminderAlertUnit.minutes),
    ReminderAlert(value: 10, unit: ReminderAlertUnit.minutes),
    ReminderAlert(value: 15, unit: ReminderAlertUnit.minutes),
    ReminderAlert(value: 30, unit: ReminderAlertUnit.minutes),
    ReminderAlert(value: 1, unit: ReminderAlertUnit.days),
    ReminderAlert(value: 3, unit: ReminderAlertUnit.days),
    ReminderAlert(value: 1, unit: ReminderAlertUnit.months),
  ];

  @override
  List<Object?> get props => <Object?>[value, unit, isCustom];
}
