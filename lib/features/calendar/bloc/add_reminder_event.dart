part of 'add_reminder_bloc.dart';

sealed class AddReminderEvent extends Equatable {
  const AddReminderEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class ReminderTitleChanged extends AddReminderEvent {
  final String title;

  const ReminderTitleChanged(this.title);

  @override
  List<Object?> get props => <Object?>[title];
}

final class ReminderAllDayToggled extends AddReminderEvent {
  final bool isAllDay;

  const ReminderAllDayToggled(this.isAllDay);

  @override
  List<Object?> get props => <Object?>[isAllDay];
}

final class ReminderAllDayDateChanged extends AddReminderEvent {
  final DateTime date;

  const ReminderAllDayDateChanged(this.date);

  @override
  List<Object?> get props => <Object?>[date];
}

final class ReminderStartDateTimeChanged extends AddReminderEvent {
  final DateTime dateTime;

  const ReminderStartDateTimeChanged(this.dateTime);

  @override
  List<Object?> get props => <Object?>[dateTime];
}

final class ReminderEndDateTimeChanged extends AddReminderEvent {
  final DateTime dateTime;

  const ReminderEndDateTimeChanged(this.dateTime);

  @override
  List<Object?> get props => <Object?>[dateTime];
}

final class ReminderRepeatChanged extends AddReminderEvent {
  final ReminderRepeat repeat;

  const ReminderRepeatChanged(this.repeat);

  @override
  List<Object?> get props => <Object?>[repeat];
}

final class ReminderAlertChanged extends AddReminderEvent {
  final ReminderAlert alert;

  const ReminderAlertChanged(this.alert);

  @override
  List<Object?> get props => <Object?>[alert];
}

final class ReminderNotificationToggled extends AddReminderEvent {
  final bool isEnabled;

  const ReminderNotificationToggled(this.isEnabled);

  @override
  List<Object?> get props => <Object?>[isEnabled];
}

final class ReminderEditModeChanged extends AddReminderEvent {
  final bool isEditing;

  const ReminderEditModeChanged(this.isEditing);

  @override
  List<Object?> get props => <Object?>[isEditing];
}

final class ReminderSubmitted extends AddReminderEvent {
  const ReminderSubmitted();
}
