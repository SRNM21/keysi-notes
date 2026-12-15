import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/contracts/time_zone_service.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';
import 'package:keysi_notes/core/utils/logger.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/reminder_notification_utils.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class LocalReminderNotificationService implements ReminderNotificationService {
  final FlutterLocalNotificationsPlugin _plugin;
  final TimeZoneService? _timeZoneService;
  bool _initialized = false;

  LocalReminderNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    TimeZoneService? timeZoneService,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _timeZoneService = timeZoneService;

  bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> initialize() async {
    if (_initialized || !_isMobilePlatform) {
      return;
    }

    try {
      if (_timeZoneService != null) {
        await _timeZoneService.initialize();
      } else {
        tz_data.initializeTimeZones();
        await _configureLocalTimeZone();
      }

      const InitializationSettings settings = InitializationSettings(
        android: AndroidInitializationSettings(
          AppStrings.reminderNotificationAndroidIcon,
        ),
        iOS: DarwinInitializationSettings(),
      );

      await _plugin.initialize(settings: settings);
      await _createAndroidAlarmChannel();
      _initialized = true;
    } catch (e, st) {
      Logger.log(
        'Failed to initialize reminder notifications: $e',
        error: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<bool> requestPermissions() async {
    if (!_isMobilePlatform) {
      return false;
    }

    if (!_initialized) {
      await initialize();
    }

    try {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (androidPlugin != null) {
        final bool notificationsGranted =
            await androidPlugin.requestNotificationsPermission() ?? true;
        final bool canScheduleExact =
            await androidPlugin.canScheduleExactNotifications() ?? false;

        if (!canScheduleExact) {
          await androidPlugin.requestExactAlarmsPermission();
        }

        return notificationsGranted;
      }

      final IOSFlutterLocalNotificationsPlugin? iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (iosPlugin != null) {
        return await iosPlugin.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }

      return false;
    } catch (e, st) {
      Logger.log(
        'Failed to request notification permissions: $e',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }

  @override
  Future<void> scheduleReminder(CalendarReminder reminder) {
    return _scheduleReminderInternal(reminder);
  }

  Future<void> _scheduleReminderInternal(
    CalendarReminder reminder, {
    AndroidScheduleMode? scheduleMode,
    DateTime? referenceNow,
  }) async {
    if (!_isMobilePlatform) {
      return;
    }

    if (!_initialized) {
      await initialize();
    }

    if (!_initialized) {
      return;
    }

    await cancelReminder(reminder.id);

    final DateTime resolvedNow = referenceNow ?? _currentLocalWallClock();
    final List<ScheduledReminderTrigger> triggers =
        ReminderNotificationUtils.buildTriggers(reminder, now: resolvedNow);
    if (triggers.isEmpty) {
      return;
    }

    try {
      final AndroidScheduleMode resolvedMode =
          scheduleMode ?? await _resolveScheduleMode();
      final NotificationDetails details = _buildNotificationDetails(reminder);
      final String body = ReminderNotificationUtils.buildNotificationBody(
        reminder,
      );

      await Future.wait<void>(
        triggers.map((ScheduledReminderTrigger trigger) {
          final tz.TZDateTime scheduledDate = tz.TZDateTime(
            tz.local,
            trigger.triggerTime.year,
            trigger.triggerTime.month,
            trigger.triggerTime.day,
            trigger.triggerTime.hour,
            trigger.triggerTime.minute,
            trigger.triggerTime.second,
          );

          return _plugin.zonedSchedule(
            id: trigger.id,
            title: reminder.title,
            body: body,
            scheduledDate: scheduledDate,
            notificationDetails: details,
            androidScheduleMode: resolvedMode,
            matchDateTimeComponents: trigger.matchDateTimeComponents,
            payload: reminder.id,
          );
        }),
      );
    } catch (e, st) {
      Logger.log(
        'Failed to schedule reminder notification: $e',
        error: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> cancelReminder(String reminderId) async {
    if (!_isMobilePlatform || !_initialized) {
      return;
    }

    try {
      final List<int> ids =
          ReminderNotificationUtils.notificationIdsForReminder(reminderId);
      await Future.wait<void>(ids.map((int id) => _plugin.cancel(id: id)));
    } catch (e, st) {
      Logger.log(
        'Failed to cancel reminder notification: $e',
        error: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> syncReminders(List<CalendarReminder> reminders) async {
    if (!_isMobilePlatform) {
      return;
    }

    if (!_initialized) {
      await initialize();
    }

    if (!_initialized) {
      return;
    }

    final DateTime referenceNow = _currentLocalWallClock();
    final AndroidScheduleMode scheduleMode = await _resolveScheduleMode();

    for (final CalendarReminder reminder in reminders) {
      if (reminder.isCompletedAt(now: referenceNow) ||
          !reminder.isReminderEnabled) {
        await cancelReminder(reminder.id);
      } else {
        await _scheduleReminderInternal(
          reminder,
          scheduleMode: scheduleMode,
          referenceNow: referenceNow,
        );
      }
    }
  }

  DateTime _currentLocalWallClock() {
    final tz.TZDateTime localNow = tz.TZDateTime.now(tz.local);
    return DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
      localNow.hour,
      localNow.minute,
      localNow.second,
    );
  }

  Future<void> _configureLocalTimeZone() async {
    try {
      final TimezoneInfo timezoneInfo =
          await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<void> _createAndroidAlarmChannel() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin == null) {
      return;
    }

    final AndroidNotificationChannel channel = AndroidNotificationChannel(
      AppStrings.reminderNotificationChannelId,
      AppStrings.reminderNotificationChannelName,
      description: AppStrings.reminderNotificationChannelDescription,
      importance: Importance.max,
      vibrationPattern: Int64List.fromList(AppDimensions.alarmVibrationPattern),
      enableLights: true,
      ledColor: AppColors.sweetBerry,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    await androidPlugin.createNotificationChannel(channel);
  }

  Future<AndroidScheduleMode> _resolveScheduleMode() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin == null) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }

    final bool canScheduleExact =
        await androidPlugin.canScheduleExactNotifications() ?? false;
    return canScheduleExact
        ? AndroidScheduleMode.alarmClock
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  NotificationDetails _buildNotificationDetails(CalendarReminder reminder) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        AppStrings.reminderNotificationChannelId,
        AppStrings.reminderNotificationChannelName,
        channelDescription: AppStrings.reminderNotificationChannelDescription,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        fullScreenIntent: true,
        visibility: NotificationVisibility.public,
        vibrationPattern: Int64List.fromList(
          AppDimensions.alarmVibrationPattern,
        ),
        enableLights: true,
        ledColor: AppColors.sweetBerry,
        ledOnMs: AppDimensions.notificationLedOnMs,
        ledOffMs: AppDimensions.notificationLedOffMs,
        color: AppColors.sweetBerry,
        ticker: reminder.title,
        actions: const <AndroidNotificationAction>[
          AndroidNotificationAction(
            AppStrings.reminderNotificationDismissActionId,
            AppStrings.reminderNotificationDismissLabel,
          ),
        ],
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }
}
