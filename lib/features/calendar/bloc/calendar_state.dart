part of 'calendar_bloc.dart';

sealed class CalendarState extends Equatable {
  const CalendarState();

  @override
  List<Object?> get props => <Object?>[];
}

final class CalendarInitial extends CalendarState {
  const CalendarInitial();
}

final class CalendarLoaded extends CalendarState {
  static final Expando<Map<int, int>> _countCacheByState =
      Expando<Map<int, int>>();
  static final Expando<Map<int, List<CalendarReminder>>>
  _remindersCacheByState = Expando<Map<int, List<CalendarReminder>>>();

  final DateTime selectedDate;
  final DateTime focusedMonth;
  final List<CalendarReminder> reminders;
  final bool isYearView;
  final int? displayedYear;

  const CalendarLoaded({
    required this.selectedDate,
    required this.focusedMonth,
    this.reminders = const <CalendarReminder>[],
    this.isYearView = false,
    this.displayedYear,
  });

  int get activeYear => displayedYear ?? focusedMonth.year;

  CalendarLoaded copyWith({
    DateTime? selectedDate,
    DateTime? focusedMonth,
    List<CalendarReminder>? reminders,
    bool? isYearView,
    int? displayedYear,
  }) {
    return CalendarLoaded(
      selectedDate: selectedDate ?? this.selectedDate,
      focusedMonth: focusedMonth ?? this.focusedMonth,
      reminders: reminders ?? this.reminders,
      isYearView: isYearView ?? this.isYearView,
      displayedYear: displayedYear ?? this.displayedYear,
    );
  }

  static int _dateKey(DateTime date) =>
      (date.year * AppDimensions.calendarDateKeyYearMultiplier) +
      (date.month * AppDimensions.calendarDateKeyMonthMultiplier) +
      date.day;

  List<CalendarReminder> remindersForDate(DateTime date) {
    if (reminders.isEmpty) {
      return const <CalendarReminder>[];
    }

    final Map<int, List<CalendarReminder>> cache =
        _remindersCacheByState[this] ??= <int, List<CalendarReminder>>{};
    final int key = _dateKey(date);
    final List<CalendarReminder>? cached = cache[key];
    if (cached != null) {
      return cached;
    }

    final List<CalendarReminder> matching = reminders
        .where((CalendarReminder r) => r.occursOnDate(date))
        .toList();

    matching.sort((CalendarReminder a, CalendarReminder b) {
      if (a.isAllDay != b.isAllDay) {
        return a.isAllDay ? -1 : 1;
      }
      final int aMinutes =
          (a.startDateTime.hour * AppDimensions.minutesPerHour) +
          a.startDateTime.minute;
      final int bMinutes =
          (b.startDateTime.hour * AppDimensions.minutesPerHour) +
          b.startDateTime.minute;
      return aMinutes.compareTo(bMinutes);
    });

    final List<CalendarReminder> result = List<CalendarReminder>.unmodifiable(
      matching,
    );
    cache[key] = result;
    return result;
  }

  bool hasRemindersOnDate(DateTime date) => reminderCountForDate(date) > 0;

  int reminderCountForDate(DateTime date) {
    if (reminders.isEmpty) {
      return 0;
    }

    final Map<int, int> cache = _countCacheByState[this] ??= <int, int>{};
    final int key = _dateKey(date);
    final int? cached = cache[key];
    if (cached != null) {
      return cached;
    }

    int count = 0;
    for (final CalendarReminder reminder in reminders) {
      if (reminder.occursOnDate(date)) {
        count++;
      }
    }
    cache[key] = count;
    return count;
  }

  @override
  List<Object?> get props => <Object?>[
    selectedDate,
    focusedMonth,
    reminders,
    isYearView,
    displayedYear,
  ];
}
