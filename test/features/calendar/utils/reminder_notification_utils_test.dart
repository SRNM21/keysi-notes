import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/reminder_notification_utils.dart';

void main() {
  group('ReminderNotificationUtils', () {
    test(
      'generates 5 deterministic positive notification IDs per reminder',
      () {
        final List<int> first =
            ReminderNotificationUtils.notificationIdsForReminder('rem-alpha');
        final List<int> second =
            ReminderNotificationUtils.notificationIdsForReminder('rem-alpha');
        final List<int> other =
            ReminderNotificationUtils.notificationIdsForReminder('rem-beta');

        expect(first, hasLength(5));
        expect(first, equals(second));
        expect(first.toSet(), hasLength(5));
        expect(first.every((int id) => id >= 0), isTrue);
        expect(first.first, isNot(equals(other.first)));
      },
    );

    test('maps all-day reminders to 9:00 AM effective start time', () {
      final CalendarReminder allDay = CalendarReminder(
        id: 'all-day-1',
        title: 'Holiday',
        isAllDay: true,
        startDateTime: DateTime(2026, 12, 20),
        endDateTime: DateTime(2026, 12, 20, 23, 59),
      );

      expect(
        ReminderNotificationUtils.effectiveEventStart(allDay),
        DateTime(2026, 12, 20, 9),
      );
    });

    test('returns empty triggers when past or reminder disabled', () {
      final DateTime now = DateTime(2026, 12, 13, 10);
      final CalendarReminder past = CalendarReminder(
        id: 'done-1',
        title: 'Completed Event',
        startDateTime: DateTime(2026, 12, 12, 10),
        endDateTime: DateTime(2026, 12, 12, 11),
      );
      final CalendarReminder muted = CalendarReminder(
        id: 'muted-1',
        title: 'Muted Event',
        startDateTime: DateTime(2026, 12, 14, 10),
        endDateTime: DateTime(2026, 12, 14, 11),
        isReminderEnabled: false,
      );

      expect(ReminderNotificationUtils.buildTriggers(past, now: now), isEmpty);
      expect(ReminderNotificationUtils.buildTriggers(muted, now: now), isEmpty);
    });

    test('builds single trigger respecting alert offset and fallback', () {
      final DateTime now = DateTime(2026, 12, 13, 10);
      final CalendarReminder upcoming = CalendarReminder(
        id: 'once-1',
        title: 'Doctor Visit',
        startDateTime: DateTime(2026, 12, 13, 11),
        endDateTime: DateTime(2026, 12, 13, 12),
        alert: const ReminderAlert(value: 15, unit: ReminderAlertUnit.minutes),
      );

      final List<ScheduledReminderTrigger> upcomingTriggers =
          ReminderNotificationUtils.buildTriggers(upcoming, now: now);
      expect(upcomingTriggers, hasLength(1));
      expect(
        upcomingTriggers.first.triggerTime,
        DateTime(2026, 12, 13, 10, 45),
      );
      expect(upcomingTriggers.first.matchDateTimeComponents, isNull);

      final CalendarReminder lateAlert = CalendarReminder(
        id: 'once-2',
        title: 'Soon Event',
        startDateTime: DateTime(2026, 12, 13, 10, 10),
        endDateTime: DateTime(2026, 12, 13, 11),
        alert: const ReminderAlert(value: 30, unit: ReminderAlertUnit.minutes),
      );
      final List<ScheduledReminderTrigger> fallbackTriggers =
          ReminderNotificationUtils.buildTriggers(lateAlert, now: now);
      expect(fallbackTriggers, hasLength(1));
      expect(
        fallbackTriggers.first.triggerTime,
        DateTime(2026, 12, 13, 10, 10),
      );

      final CalendarReminder past = CalendarReminder(
        id: 'once-3',
        title: 'Past Event',
        startDateTime: DateTime(2026, 12, 12, 9),
        endDateTime: DateTime(2026, 12, 12, 10),
      );
      expect(ReminderNotificationUtils.buildTriggers(past, now: now), isEmpty);
    });

    test(
      'builds recurring triggers for daily, weekdays, weekly, monthly, yearly',
      () {
        final DateTime now = DateTime(2026, 12, 13, 10);

        final List<ScheduledReminderTrigger> daily =
            ReminderNotificationUtils.buildTriggers(
              CalendarReminder(
                id: 'daily-1',
                title: 'Standup',
                startDateTime: DateTime(2026, 12, 1, 9),
                endDateTime: DateTime(2026, 12, 1, 9, 30),
                repeat: ReminderRepeat.daily,
              ),
              now: now,
            );
        expect(daily, hasLength(1));
        expect(daily.first.triggerTime, DateTime(2026, 12, 14, 9));
        expect(daily.first.matchDateTimeComponents, DateTimeComponents.time);

        final List<ScheduledReminderTrigger> weekdays =
            ReminderNotificationUtils.buildTriggers(
              CalendarReminder(
                id: 'weekdays-1',
                title: 'Work Alarm',
                startDateTime: DateTime(2026, 12, 7, 8, 30),
                endDateTime: DateTime(2026, 12, 7, 9),
                repeat: ReminderRepeat.weekdays,
              ),
              now: now,
            );
        expect(weekdays, hasLength(5));
        for (final ScheduledReminderTrigger trigger in weekdays) {
          expect(trigger.triggerTime.isAfter(now), isTrue);
          expect(
            trigger.matchDateTimeComponents,
            DateTimeComponents.dayOfWeekAndTime,
          );
        }

        final List<ScheduledReminderTrigger> monthly =
            ReminderNotificationUtils.buildTriggers(
              CalendarReminder(
                id: 'monthly-1',
                title: 'Rent',
                startDateTime: DateTime(2026, 1, 31, 9),
                endDateTime: DateTime(2026, 1, 31, 10),
                repeat: ReminderRepeat.monthly,
              ),
              now: DateTime(2026, 2, 1, 10),
            );
        expect(monthly, hasLength(1));
        expect(monthly.first.triggerTime, DateTime(2026, 2, 28, 9));
        expect(
          monthly.first.matchDateTimeComponents,
          DateTimeComponents.dayOfMonthAndTime,
        );

        final List<ScheduledReminderTrigger> yearly =
            ReminderNotificationUtils.buildTriggers(
              CalendarReminder(
                id: 'yearly-1',
                title: 'Leap Anniversary',
                startDateTime: DateTime(2024, 2, 29, 9),
                endDateTime: DateTime(2024, 2, 29, 10),
                repeat: ReminderRepeat.yearly,
              ),
              now: DateTime(2025),
            );
        expect(yearly, hasLength(1));
        expect(yearly.first.triggerTime, DateTime(2025, 2, 28, 9));
        expect(
          yearly.first.matchDateTimeComponents,
          DateTimeComponents.dateAndTime,
        );
      },
    );
  });
}
