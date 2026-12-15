import 'package:keysi_notes/core/config/app_strings.dart';

enum ReminderAlertUnit {
  minutes,
  hours,
  days,
  months;

  String labelFor(int value) {
    final bool isSingular = value == 1;
    return switch (this) {
      ReminderAlertUnit.minutes =>
        isSingular ? AppStrings.minuteSingular : AppStrings.minutePlural,
      ReminderAlertUnit.hours =>
        isSingular ? AppStrings.hourSingular : AppStrings.hourPlural,
      ReminderAlertUnit.days =>
        isSingular ? AppStrings.daySingular : AppStrings.dayPlural,
      ReminderAlertUnit.months =>
        isSingular ? AppStrings.monthSingular : AppStrings.monthPlural,
    };
  }

  String get pluralLabel {
    return switch (this) {
      ReminderAlertUnit.minutes => AppStrings.minutesHeading,
      ReminderAlertUnit.hours => AppStrings.hoursHeading,
      ReminderAlertUnit.days => AppStrings.daysHeading,
      ReminderAlertUnit.months => AppStrings.monthsHeading,
    };
  }
}
