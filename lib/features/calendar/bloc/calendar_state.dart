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

  List<CalendarReminder> remindersForDate(DateTime date) {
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

    return matching;
  }

  bool hasRemindersOnDate(DateTime date) => reminderCountForDate(date) > 0;

  int reminderCountForDate(DateTime date) {
    if (reminders.isEmpty) {
      return 0;
    }

    final Map<int, int> cache = _countCacheByState[this] ??= <int, int>{};
    final int key =
        (date.year * AppDimensions.calendarDateKeyYearMultiplier) +
        (date.month * AppDimensions.calendarDateKeyMonthMultiplier) +
        date.day;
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
