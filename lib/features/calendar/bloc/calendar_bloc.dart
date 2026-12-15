import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';

part 'calendar_event.dart';
part 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  final CalendarReminderRepository? _repository;
  final ReminderNotificationService? _notificationService;

  CalendarBloc({
    CalendarReminderRepository? repository,
    ReminderNotificationService? notificationService,
  }) : _repository = repository,
       _notificationService = notificationService,
       super(const CalendarInitial()) {
    on<LoadCalendar>(_onLoadCalendar);
    on<SelectCalendarDate>(_onSelectDate);
    on<ChangeFocusedMonth>(_onChangeMonth);
    on<ToggleCalendarViewMode>(_onToggleViewMode);
    on<ChangeDisplayedYear>(_onChangeDisplayedYear);
    on<SelectCalendarMonthFromYearView>(_onSelectMonthFromYearView);
    on<JumpToToday>(_onJumpToToday);
    on<AddCalendarReminder>(_onAddReminder);
    on<UpdateCalendarReminder>(_onUpdateReminder);
    on<DeleteCalendarReminder>(_onDeleteReminder);
  }

  Future<void> _onLoadCalendar(
    LoadCalendar event,
    Emitter<CalendarState> emit,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime today = CalendarDateUtils.normalizeDate(now);
    final DateTime currentMonth = CalendarDateUtils.normalizeMonth(now);
    final List<CalendarReminder> reminders = _repository != null
        ? await _repository.getReminders()
        : const <CalendarReminder>[];

    if (isClosed || emit.isDone) return;

    emit(
      CalendarLoaded(
        selectedDate: today,
        focusedMonth: currentMonth,
        reminders: reminders,
      ),
    );

    if (_notificationService != null && reminders.isNotEmpty) {
      await _notificationService.requestPermissions();
      await _notificationService.syncReminders(reminders);
    }
  }

  void _onSelectDate(SelectCalendarDate event, Emitter<CalendarState> emit) {
    if (state is! CalendarLoaded) return;
    final CalendarLoaded current = state as CalendarLoaded;

    emit(
      current.copyWith(
        selectedDate: CalendarDateUtils.normalizeDate(event.date),
        focusedMonth: CalendarDateUtils.normalizeMonth(event.date),
        displayedYear: event.date.year,
      ),
    );
  }

  void _onChangeMonth(ChangeFocusedMonth event, Emitter<CalendarState> emit) {
    if (state is! CalendarLoaded) return;
    final CalendarLoaded current = state as CalendarLoaded;

    emit(
      current.copyWith(
        focusedMonth: CalendarDateUtils.normalizeMonth(event.month),
        displayedYear: event.month.year,
      ),
    );
  }

  void _onToggleViewMode(
    ToggleCalendarViewMode event,
    Emitter<CalendarState> emit,
  ) {
    if (state is! CalendarLoaded) return;
    final CalendarLoaded current = state as CalendarLoaded;
    final bool nextYearView = !current.isYearView;

    emit(
      current.copyWith(
        isYearView: nextYearView,
        displayedYear: nextYearView ? current.focusedMonth.year : null,
      ),
    );
  }

  void _onChangeDisplayedYear(
    ChangeDisplayedYear event,
    Emitter<CalendarState> emit,
  ) {
    if (state is! CalendarLoaded) return;
    final CalendarLoaded current = state as CalendarLoaded;

    emit(current.copyWith(displayedYear: event.year));
  }

  void _onSelectMonthFromYearView(
    SelectCalendarMonthFromYearView event,
    Emitter<CalendarState> emit,
  ) {
    if (state is! CalendarLoaded) return;
    final CalendarLoaded current = state as CalendarLoaded;

    emit(
      current.copyWith(
        focusedMonth: DateTime(event.year, event.month),
        displayedYear: event.year,
        isYearView: false,
      ),
    );
  }

  void _onJumpToToday(JumpToToday event, Emitter<CalendarState> emit) {
    if (state is! CalendarLoaded) return;
    final CalendarLoaded current = state as CalendarLoaded;
    final DateTime now = DateTime.now();

    emit(
      current.copyWith(
        selectedDate: CalendarDateUtils.normalizeDate(now),
        focusedMonth: CalendarDateUtils.normalizeMonth(now),
        displayedYear: now.year,
        isYearView: false,
      ),
    );
  }

  Future<void> _onAddReminder(
    AddCalendarReminder event,
    Emitter<CalendarState> emit,
  ) async {
    if (state is! CalendarLoaded) return;
    final CalendarLoaded current = state as CalendarLoaded;

    emit(
      current.copyWith(
        reminders: <CalendarReminder>[...current.reminders, event.reminder],
      ),
    );

    if (_repository != null) {
      await _repository.addReminder(event.reminder);
    }

    if (_notificationService != null && event.reminder.isReminderEnabled) {
      await _notificationService.requestPermissions();
      await _notificationService.scheduleReminder(event.reminder);
    }
  }

  Future<void> _onUpdateReminder(
    UpdateCalendarReminder event,
    Emitter<CalendarState> emit,
  ) async {
    if (state is! CalendarLoaded) return;
    final CalendarLoaded current = state as CalendarLoaded;
    final List<CalendarReminder> updated = current.reminders
        .map(
          (CalendarReminder r) =>
              r.id == event.reminder.id ? event.reminder : r,
        )
        .toList();

    emit(current.copyWith(reminders: updated));

    if (_repository != null) {
      await _repository.updateReminder(event.reminder);
    }

    if (_notificationService != null &&
        event.reminder.isReminderEnabled &&
        !event.reminder.isCompletedAt()) {
      await _notificationService.requestPermissions();
    }

    await _syncNotificationForReminder(event.reminder);
  }

  Future<void> _onDeleteReminder(
    DeleteCalendarReminder event,
    Emitter<CalendarState> emit,
  ) async {
    if (state is! CalendarLoaded) return;
    final CalendarLoaded current = state as CalendarLoaded;
    final List<CalendarReminder> updated = current.reminders
        .where((CalendarReminder r) => r.id != event.id)
        .toList();

    emit(current.copyWith(reminders: updated));

    if (_repository != null) {
      await _repository.deleteReminder(event.id);
    }

    if (_notificationService != null) {
      await _notificationService.cancelReminder(event.id);
    }
  }

  Future<void> _syncNotificationForReminder(CalendarReminder reminder) async {
    if (_notificationService == null) return;

    if (reminder.isCompletedAt() || !reminder.isReminderEnabled) {
      await _notificationService.cancelReminder(reminder.id);
    } else {
      await _notificationService.scheduleReminder(reminder);
    }
  }
}
