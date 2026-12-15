part of 'calendar_bloc.dart';

sealed class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class LoadCalendar extends CalendarEvent {
  const LoadCalendar();
}

final class SelectCalendarDate extends CalendarEvent {
  final DateTime date;

  const SelectCalendarDate(this.date);

  @override
  List<Object?> get props => <Object?>[date];
}

final class ChangeFocusedMonth extends CalendarEvent {
  final DateTime month;

  const ChangeFocusedMonth(this.month);

  @override
  List<Object?> get props => <Object?>[month];
}

final class ToggleCalendarViewMode extends CalendarEvent {
  const ToggleCalendarViewMode();
}

final class ChangeDisplayedYear extends CalendarEvent {
  final int year;

  const ChangeDisplayedYear(this.year);

  @override
  List<Object?> get props => <Object?>[year];
}

final class SelectCalendarMonthFromYearView extends CalendarEvent {
  final int year;
  final int month;

  const SelectCalendarMonthFromYearView({
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => <Object?>[year, month];
}

final class JumpToToday extends CalendarEvent {
  const JumpToToday();
}

final class AddCalendarReminder extends CalendarEvent {
  final CalendarReminder reminder;

  const AddCalendarReminder(this.reminder);

  @override
  List<Object?> get props => <Object?>[reminder];
}

final class UpdateCalendarReminder extends CalendarEvent {
  final CalendarReminder reminder;

  const UpdateCalendarReminder(this.reminder);

  @override
  List<Object?> get props => <Object?>[reminder];
}

final class DeleteCalendarReminder extends CalendarEvent {
  final String id;

  const DeleteCalendarReminder(this.id);

  @override
  List<Object?> get props => <Object?>[id];
}
