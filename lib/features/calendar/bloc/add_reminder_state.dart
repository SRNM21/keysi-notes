part of 'add_reminder_bloc.dart';

class AddReminderState extends Equatable {
  final String? editingId;
  final String title;
  final bool isAllDay;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final ReminderRepeat repeat;
  final ReminderAlert alert;
  final bool isReminderEnabled;
  final bool isEditing;
  final String? titleError;
  final String? dateTimeError;
  final CalendarReminder? submittedReminder;

  const AddReminderState({
    this.editingId,
    this.title = '',
    this.isAllDay = false,
    required this.startDateTime,
    required this.endDateTime,
    this.repeat = ReminderRepeat.never,
    this.alert = const ReminderAlert.atStart(),
    this.isReminderEnabled = true,
    this.isEditing = true,
    this.titleError,
    this.dateTimeError,
    this.submittedReminder,
  });

  AddReminderState copyWith({
    String? editingId,
    String? title,
    bool? isAllDay,
    DateTime? startDateTime,
    DateTime? endDateTime,
    ReminderRepeat? repeat,
    ReminderAlert? alert,
    bool? isReminderEnabled,
    bool? isEditing,
    String? titleError,
    bool clearTitleError = false,
    String? dateTimeError,
    bool clearDateTimeError = false,
    CalendarReminder? submittedReminder,
  }) {
    return AddReminderState(
      editingId: editingId ?? this.editingId,
      title: title ?? this.title,
      isAllDay: isAllDay ?? this.isAllDay,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      repeat: repeat ?? this.repeat,
      alert: alert ?? this.alert,
      isReminderEnabled: isReminderEnabled ?? this.isReminderEnabled,
      isEditing: isEditing ?? this.isEditing,
      titleError: clearTitleError ? null : (titleError ?? this.titleError),
      dateTimeError: clearDateTimeError
          ? null
          : (dateTimeError ?? this.dateTimeError),
      submittedReminder: submittedReminder ?? this.submittedReminder,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    editingId,
    title,
    isAllDay,
    startDateTime,
    endDateTime,
    repeat,
    alert,
    isReminderEnabled,
    isEditing,
    titleError,
    dateTimeError,
    submittedReminder,
  ];
}
