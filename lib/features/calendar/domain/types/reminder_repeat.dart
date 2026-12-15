import 'package:keysi_notes/core/config/app_strings.dart';

enum ReminderRepeat {
  never,
  daily,
  weekdays,
  weekly,
  monthly,
  yearly;

  String get label {
    return switch (this) {
      ReminderRepeat.never => AppStrings.repeatNeverLabel,
      ReminderRepeat.daily => AppStrings.repeatDailyLabel,
      ReminderRepeat.weekdays => AppStrings.repeatWeekdaysLabel,
      ReminderRepeat.weekly => AppStrings.repeatWeeklyLabel,
      ReminderRepeat.monthly => AppStrings.repeatMonthlyLabel,
      ReminderRepeat.yearly => AppStrings.repeatYearlyLabel,
    };
  }
}
