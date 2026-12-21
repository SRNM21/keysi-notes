import 'package:intl/intl.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';

class GDateFormat {
  const GDateFormat._();

  static final DateFormat _time = DateFormat(AppStrings.timeFormatPattern);
  static final DateFormat _weekday = DateFormat(
    AppStrings.weekdayFormatPattern,
  );
  static final DateFormat _monthDay = DateFormat(
    AppStrings.monthDayFormatPattern,
  );
  static final DateFormat _monthDayYear = DateFormat(
    AppStrings.monthDayYearFormatPattern,
  );
  static final DateFormat _editorTimestamp = DateFormat(
    AppStrings.editorTimestampFormatPattern,
  );
  static final DateFormat _scheduleDateTime = DateFormat(
    AppStrings.scheduleDateTimePattern,
  );
  static final DateFormat _fullDate = DateFormat(AppStrings.fullDatePattern);
  static final DateFormat _fullDateTime = DateFormat(
    AppStrings.fullDateTimePattern,
  );
  static final DateFormat _shortWeekdayDate = DateFormat(
    AppStrings.shortWeekdayDatePattern,
  );
  static final DateFormat _monthYear = DateFormat(AppStrings.monthYearPattern);
  static final DateFormat _shortMonthDayTime = DateFormat(
    AppStrings.shortMonthDayTimePattern,
  );
  static final DateFormat _isoDate = DateFormat(AppStrings.isoDatePattern);
  static final DateFormat _backupTimestamp = DateFormat(
    AppStrings.backupTimestampPattern,
  );

  static String preview(DateTime date) {
    final DateTime now = DateTime.now();
    final Duration difference = now.difference(date);

    if (difference.inSeconds < AppDimensions.secondsPerMinute) {
      return AppStrings.justNowLabel;
    }

    if (difference.inMinutes < AppDimensions.minutesPerHour) {
      return AppStrings.minutesAgoLabel(difference.inMinutes);
    }

    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime target = DateTime(date.year, date.month, date.day);

    if (today == target) {
      return _time.format(date);
    }

    final int dayDiff = today.difference(target).inDays;

    if (dayDiff == 1) {
      return AppStrings.yesterdayLabel;
    }

    if (dayDiff < AppDimensions.daysPerWeek) {
      return '${_weekday.format(date)} ${_time.format(date)}';
    }

    if (now.year == date.year) {
      return _monthDay.format(date);
    }

    return _monthDayYear.format(date);
  }

  static String time(DateTime date) => _time.format(date);

  static String editorTimestamp(DateTime date) => _editorTimestamp.format(date);

  static String scheduleDateTime(DateTime date) =>
      _scheduleDateTime.format(date);

  static String fullDate(DateTime date) => _fullDate.format(date);

  static String fullDateTime(DateTime date) => _fullDateTime.format(date);

  static String shortWeekdayDate(DateTime date) =>
      _shortWeekdayDate.format(date);

  static String monthYear(DateTime date) => _monthYear.format(date);

  static String shortMonthDayTime(DateTime date) =>
      _shortMonthDayTime.format(date);

  static String isoDate(DateTime date) => _isoDate.format(date);

  static String backupTimestamp(DateTime date) => _backupTimestamp.format(date);
}
