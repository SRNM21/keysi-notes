import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';

class CalendarDateUtils {
  const CalendarDateUtils._();

  static const List<String> sundayFirstWeekdays =
      AppStrings.sundayFirstWeekdays;
  static const List<String> sundayFirstWeekdayTooltips =
      AppStrings.sundayFirstWeekdayTooltips;
  static const List<String> monthNames = AppStrings.monthNames;

  static DateTime normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime normalizeMonth(DateTime date) =>
      DateTime(date.year, date.month);

  static int monthToPage(DateTime month) =>
      (month.year * AppDimensions.calendarMonthsPerYear) + (month.month - 1);

  static DateTime pageToMonth(int page) => DateTime(
    page ~/ AppDimensions.calendarMonthsPerYear,
    (page % AppDimensions.calendarMonthsPerYear) + 1,
  );

  static int yearToPage(int year) => year - AppDimensions.calendarYearBase;

  static int pageToYear(int page) => AppDimensions.calendarYearBase + page;

  static int getSundayFirstOffset(DateTime date) =>
      date.weekday % AppDimensions.calendarDaysPerWeek;

  static int getDaysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  static int getMonthRowCount(int year, int month) {
    final int leadingOffset = getSundayFirstOffset(DateTime(year, month));
    final int daysInMonth = getDaysInMonth(year, month);
    return ((leadingOffset + daysInMonth) / AppDimensions.calendarDaysPerWeek)
        .ceil();
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static String getRelativeDateString(DateTime targetDate) {
    final DateTime now = DateTime.now();
    final DateTime todayUtc = DateTime.utc(now.year, now.month, now.day);
    final DateTime targetUtc = DateTime.utc(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );
    final int differenceInDays = targetUtc.difference(todayUtc).inDays;

    if (differenceInDays == 0) {
      return AppStrings.todayLabel;
    }
    if (differenceInDays == 1) {
      return AppStrings.inOneDayLabel;
    }
    if (differenceInDays > 1) {
      return AppStrings.inDaysLabel(differenceInDays);
    }
    if (differenceInDays == -1) {
      return AppStrings.oneDayAgoLabel;
    }

    return AppStrings.daysAgoLabel(differenceInDays.abs());
  }
}
