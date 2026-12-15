import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/reminder_schedule_utils.dart';
import 'package:uuid/uuid.dart';

part 'add_reminder_event.dart';
part 'add_reminder_state.dart';

class AddReminderBloc extends Bloc<AddReminderEvent, AddReminderState> {
  final CalendarReminder? _initialReminder;

  AddReminderBloc({
    required DateTime initialDate,
    CalendarReminder? initialReminder,
    bool isEditing = true,
  }) : _initialReminder = initialReminder,
       super(
         _createInitialState(
           initialDate: initialDate,
           initialReminder: initialReminder,
           isEditing: isEditing,
         ),
       ) {
    on<ReminderTitleChanged>(_onTitleChanged);
    on<ReminderAllDayToggled>(_onAllDayToggled);
    on<ReminderAllDayDateChanged>(_onAllDayDateChanged);
    on<ReminderStartDateTimeChanged>(_onStartDateTimeChanged);
    on<ReminderEndDateTimeChanged>(_onEndDateTimeChanged);
    on<ReminderRepeatChanged>(_onRepeatChanged);
    on<ReminderAlertChanged>(_onAlertChanged);
    on<ReminderNotificationToggled>(_onNotificationToggled);
    on<ReminderEditModeChanged>(_onEditModeChanged);
    on<ReminderSubmitted>(_onSubmitted);
  }

  static AddReminderState _createInitialState({
    required DateTime initialDate,
    CalendarReminder? initialReminder,
    required bool isEditing,
  }) {
    if (initialReminder != null) {
      return AddReminderState(
        editingId: initialReminder.id,
        title: initialReminder.title,
        isAllDay: initialReminder.isAllDay,
        startDateTime: initialReminder.startDateTime,
        endDateTime: initialReminder.endDateTime,
        repeat: initialReminder.repeat,
        alert: initialReminder.alert,
        isReminderEnabled: initialReminder.isReminderEnabled,
        isEditing: isEditing,
      );
    }

    final ({DateTime start, DateTime end}) range =
        ReminderScheduleUtils.defaultTimeRange(initialDate);

    return AddReminderState(
      startDateTime: range.start,
      endDateTime: range.end,
      isEditing: isEditing,
    );
  }

  void _onTitleChanged(
    ReminderTitleChanged event,
    Emitter<AddReminderState> emit,
  ) {
    emit(
      state.copyWith(
        title: event.title,
        clearTitleError:
            state.titleError != null && event.title.trim().isNotEmpty,
      ),
    );
  }

  void _onAllDayToggled(
    ReminderAllDayToggled event,
    Emitter<AddReminderState> emit,
  ) {
    emit(state.copyWith(isAllDay: event.isAllDay, clearDateTimeError: true));
  }

  void _onAllDayDateChanged(
    ReminderAllDayDateChanged event,
    Emitter<AddReminderState> emit,
  ) {
    final DateTime picked = event.date;

    emit(
      state.copyWith(
        startDateTime: DateTime(
          picked.year,
          picked.month,
          picked.day,
          state.startDateTime.hour,
          state.startDateTime.minute,
        ),
        endDateTime: DateTime(
          picked.year,
          picked.month,
          picked.day,
          state.endDateTime.hour,
          state.endDateTime.minute,
        ),
        clearDateTimeError: true,
      ),
    );
  }

  void _onStartDateTimeChanged(
    ReminderStartDateTimeChanged event,
    Emitter<AddReminderState> emit,
  ) {
    final DateTime picked = event.dateTime;
    final Duration preservedDuration =
        state.endDateTime.isAfter(state.startDateTime)
        ? state.endDateTime.difference(state.startDateTime)
        : AppDimensions.defaultEventDuration;

    final DateTime updatedEnd = state.endDateTime.isBefore(picked)
        ? picked.add(preservedDuration)
        : state.endDateTime;

    emit(
      state.copyWith(
        startDateTime: picked,
        endDateTime: updatedEnd,
        clearDateTimeError: true,
      ),
    );
  }

  void _onEndDateTimeChanged(
    ReminderEndDateTimeChanged event,
    Emitter<AddReminderState> emit,
  ) {
    final DateTime picked = event.dateTime;
    final bool isInvalid = picked.isBefore(state.startDateTime);

    emit(
      state.copyWith(
        endDateTime: picked,
        dateTimeError: isInvalid
            ? AppStrings.reminderEndBeforeStartError
            : null,
        clearDateTimeError: !isInvalid,
      ),
    );
  }

  void _onRepeatChanged(
    ReminderRepeatChanged event,
    Emitter<AddReminderState> emit,
  ) {
    emit(state.copyWith(repeat: event.repeat));
  }

  void _onAlertChanged(
    ReminderAlertChanged event,
    Emitter<AddReminderState> emit,
  ) {
    emit(state.copyWith(alert: event.alert));
  }

  void _onNotificationToggled(
    ReminderNotificationToggled event,
    Emitter<AddReminderState> emit,
  ) {
    emit(state.copyWith(isReminderEnabled: event.isEnabled));
  }

  void _onEditModeChanged(
    ReminderEditModeChanged event,
    Emitter<AddReminderState> emit,
  ) {
    if (!event.isEditing && _initialReminder != null) {
      emit(
        _createInitialState(
          initialDate: _initialReminder.date,
          initialReminder: _initialReminder,
          isEditing: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isEditing: event.isEditing,
        clearTitleError: true,
        clearDateTimeError: true,
      ),
    );
  }

  void _onSubmitted(ReminderSubmitted event, Emitter<AddReminderState> emit) {
    final String trimmedTitle = state.title.trim();
    final String? titleError = trimmedTitle.isEmpty
        ? AppStrings.reminderTitleRequiredError
        : null;
    final String? dateTimeError =
        !state.isAllDay && state.endDateTime.isBefore(state.startDateTime)
        ? AppStrings.reminderEndBeforeStartError
        : null;

    if (titleError != null || dateTimeError != null) {
      emit(
        state.copyWith(
          titleError: titleError,
          clearTitleError: titleError == null,
          dateTimeError: dateTimeError,
          clearDateTimeError: dateTimeError == null,
        ),
      );
      return;
    }

    final ({DateTime start, DateTime end}) range = state.isAllDay
        ? ReminderScheduleUtils.allDayRange(state.startDateTime)
        : (start: state.startDateTime, end: state.endDateTime);

    final CalendarReminder reminder = CalendarReminder(
      id: state.editingId ?? const Uuid().v4(),
      title: trimmedTitle,
      isAllDay: state.isAllDay,
      startDateTime: range.start,
      endDateTime: range.end,
      repeat: state.repeat,
      alert: state.alert,
      isReminderEnabled: state.isReminderEnabled,
    );

    emit(state.copyWith(submittedReminder: reminder));
  }
}
