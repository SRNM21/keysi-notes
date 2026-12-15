import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';

void main() {
  group('ReminderAlert', () {
    test(
      'formats display labels cleanly for start and singular/plural units',
      () {
        expect(const ReminderAlert.atStart().displayLabel, 'When event starts');
        expect(
          const ReminderAlert(
            value: 1,
            unit: ReminderAlertUnit.minutes,
          ).displayLabel,
          '1 minute before',
        );
        expect(
          const ReminderAlert(
            value: 15,
            unit: ReminderAlertUnit.minutes,
          ).displayLabel,
          '15 minutes before',
        );
        expect(
          const ReminderAlert(
            value: 1,
            unit: ReminderAlertUnit.days,
          ).displayLabel,
          '1 day before',
        );
        expect(
          const ReminderAlert(
            value: 3,
            unit: ReminderAlertUnit.days,
          ).displayLabel,
          '3 days before',
        );
        expect(
          const ReminderAlert(
            value: 1,
            unit: ReminderAlertUnit.months,
          ).displayLabel,
          '1 month before',
        );
        expect(
          const ReminderAlert(
            value: 2,
            unit: ReminderAlertUnit.months,
            isCustom: true,
          ).displayLabel,
          '2 months before',
        );
      },
    );

    test('computes triggerTimeFor including month-end clamping', () {
      final DateTime start = DateTime(2026, 3, 31, 9, 30);

      expect(const ReminderAlert.atStart().triggerTimeFor(start), start);
      expect(
        const ReminderAlert(
          value: 30,
          unit: ReminderAlertUnit.minutes,
        ).triggerTimeFor(start),
        DateTime(2026, 3, 31, 9),
      );
      expect(
        const ReminderAlert(
          value: 2,
          unit: ReminderAlertUnit.days,
        ).triggerTimeFor(start),
        DateTime(2026, 3, 29, 9, 30),
      );
      expect(
        const ReminderAlert(
          value: 1,
          unit: ReminderAlertUnit.months,
        ).triggerTimeFor(start),
        DateTime(2026, 2, 28, 9, 30),
      );
    });
  });

  group('CalendarReminder.occursOnDate', () {
    test('handles single-day and multi-day non-repeating reminders', () {
      final CalendarReminder multiDay = CalendarReminder(
        id: '1',
        title: 'Conference',
        startDateTime: DateTime(2026, 10, 10, 9),
        endDateTime: DateTime(2026, 10, 12, 17),
      );

      expect(multiDay.occursOnDate(DateTime(2026, 10, 9)), isFalse);
      expect(multiDay.occursOnDate(DateTime(2026, 10, 10)), isTrue);
      expect(multiDay.occursOnDate(DateTime(2026, 10, 11)), isTrue);
      expect(multiDay.occursOnDate(DateTime(2026, 10, 12)), isTrue);
      expect(multiDay.occursOnDate(DateTime(2026, 10, 13)), isFalse);
    });

    test('handles daily repeat', () {
      final CalendarReminder daily = CalendarReminder(
        id: '2',
        title: 'Vitamins',
        startDateTime: DateTime(2026, 10, 10, 8),
        endDateTime: DateTime(2026, 10, 10, 8, 30),
        repeat: ReminderRepeat.daily,
      );

      expect(daily.occursOnDate(DateTime(2026, 10, 9)), isFalse);
      expect(daily.occursOnDate(DateTime(2026, 10, 10)), isTrue);
      expect(daily.occursOnDate(DateTime(2026, 10, 15)), isTrue);
    });

    test('handles Mon to Fri repeat', () {
      final CalendarReminder standup = CalendarReminder(
        id: '3',
        title: 'Standup',
        startDateTime: DateTime(2026, 10, 12, 9),
        endDateTime: DateTime(2026, 10, 12, 9, 30),
        repeat: ReminderRepeat.weekdays,
      );

      expect(standup.occursOnDate(DateTime(2026, 10, 11)), isFalse);
      expect(standup.occursOnDate(DateTime(2026, 10, 12)), isTrue);
      expect(standup.occursOnDate(DateTime(2026, 10, 16)), isTrue);
      expect(standup.occursOnDate(DateTime(2026, 10, 17)), isFalse);
      expect(standup.occursOnDate(DateTime(2026, 10, 18)), isFalse);
      expect(standup.occursOnDate(DateTime(2026, 10, 19)), isTrue);
    });

    test('handles weekly, monthly (with clamping), and yearly repeat', () {
      final CalendarReminder weekly = CalendarReminder(
        id: '4',
        title: 'Weekly Sync',
        startDateTime: DateTime(2026, 10, 12, 10),
        endDateTime: DateTime(2026, 10, 12, 11),
        repeat: ReminderRepeat.weekly,
      );
      expect(weekly.occursOnDate(DateTime(2026, 10, 12)), isTrue);
      expect(weekly.occursOnDate(DateTime(2026, 10, 13)), isFalse);
      expect(weekly.occursOnDate(DateTime(2026, 10, 19)), isTrue);

      final CalendarReminder monthly = CalendarReminder(
        id: '5',
        title: 'Rent',
        isAllDay: true,
        startDateTime: DateTime(2026, 1, 31),
        endDateTime: DateTime(2026, 1, 31, 23, 59),
        repeat: ReminderRepeat.monthly,
      );
      expect(monthly.occursOnDate(DateTime(2026, 1, 31)), isTrue);
      expect(monthly.occursOnDate(DateTime(2026, 2, 28)), isTrue);
      expect(monthly.occursOnDate(DateTime(2026, 3, 31)), isTrue);
      expect(monthly.occursOnDate(DateTime(2026, 4, 30)), isTrue);

      final CalendarReminder yearly = CalendarReminder(
        id: '6',
        title: 'Birthday',
        isAllDay: true,
        startDateTime: DateTime(2024, 2, 29),
        endDateTime: DateTime(2024, 2, 29, 23, 59),
        repeat: ReminderRepeat.yearly,
      );
      expect(yearly.occursOnDate(DateTime(2024, 2, 29)), isTrue);
      expect(yearly.occursOnDate(DateTime(2025, 2, 28)), isTrue);
      expect(yearly.occursOnDate(DateTime(2028, 2, 29)), isTrue);
      expect(yearly.occursOnDate(DateTime(2028, 2, 28)), isFalse);
    });
  });

  group('CalendarReminder.statusAt', () {
    test('derives upcoming, ongoing, and completed from timed event dates', () {
      final CalendarReminder event = CalendarReminder(
        id: 'timed-1',
        title: 'Design Sync',
        startDateTime: DateTime(2026, 10, 15, 10),
        endDateTime: DateTime(2026, 10, 15, 11),
      );

      expect(
        event.statusAt(now: DateTime(2026, 10, 15, 9, 59)),
        CalendarReminderStatus.upcoming,
      );
      expect(
        event.statusAt(now: DateTime(2026, 10, 15, 10, 30)),
        CalendarReminderStatus.ongoing,
      );
      expect(
        event.statusAt(now: DateTime(2026, 10, 15, 11, 1)),
        CalendarReminderStatus.completed,
      );
      expect(event.isCompletedAt(now: DateTime(2026, 10, 15, 11, 1)), isTrue);
    });

    test('derives status for all-day and multi-day events from the date', () {
      final CalendarReminder allDay = CalendarReminder(
        id: 'all-day-1',
        title: 'Holiday',
        isAllDay: true,
        startDateTime: DateTime(2026, 10, 15),
        endDateTime: DateTime(2026, 10, 15, 23, 59),
      );

      expect(
        allDay.statusAt(now: DateTime(2026, 10, 14, 23, 59)),
        CalendarReminderStatus.upcoming,
      );
      expect(
        allDay.statusAt(now: DateTime(2026, 10, 15, 14)),
        CalendarReminderStatus.ongoing,
      );
      expect(
        allDay.statusAt(now: DateTime(2026, 10, 16)),
        CalendarReminderStatus.completed,
      );
    });

    test('derives occurrence status for repeating events by selected date', () {
      final CalendarReminder daily = CalendarReminder(
        id: 'repeat-1',
        title: 'Daily Standup',
        startDateTime: DateTime(2026, 10, 1, 9),
        endDateTime: DateTime(2026, 10, 1, 9, 30),
        repeat: ReminderRepeat.daily,
      );
      final DateTime now = DateTime(2026, 10, 15, 9, 15);

      expect(
        daily.statusAt(occurrenceDate: DateTime(2026, 10, 14), now: now),
        CalendarReminderStatus.completed,
      );
      expect(
        daily.statusAt(occurrenceDate: DateTime(2026, 10, 15), now: now),
        CalendarReminderStatus.ongoing,
      );
      expect(
        daily.statusAt(occurrenceDate: DateTime(2026, 10, 16), now: now),
        CalendarReminderStatus.upcoming,
      );
      expect(daily.isCompletedAt(now: now), isFalse);
    });
  });

  group('CalendarDateUtils.getMonthRowCount', () {
    test('returns exact row count for 4-, 5-, and 6-row months', () {
      expect(CalendarDateUtils.getMonthRowCount(2026, 2), 4);
      expect(CalendarDateUtils.getMonthRowCount(2026, 10), 5);
      expect(CalendarDateUtils.getMonthRowCount(2026, 11), 5);
      expect(CalendarDateUtils.getMonthRowCount(2026, 5), 6);
      expect(CalendarDateUtils.getMonthRowCount(2026, 8), 6);
    });
  });
}
