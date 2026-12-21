import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_day_cell.dart';

class CalendarMonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime selectedDate;
  final double cellSize;
  final double cellSpacing;
  final bool Function(DateTime date)? hasReminders;
  final int Function(DateTime date)? reminderCountForDate;
  final ValueChanged<DateTime> onSelectDate;

  const CalendarMonthGrid({
    super.key,
    required this.month,
    required this.selectedDate,
    required this.cellSize,
    required this.cellSpacing,
    required this.onSelectDate,
    this.hasReminders,
    this.reminderCountForDate,
  });

  @override
  Widget build(BuildContext context) {
    final DateTime firstDayOfMonth = DateTime(month.year, month.month);
    final int daysInMonth = CalendarDateUtils.getDaysInMonth(
      month.year,
      month.month,
    );
    final int leadingOffset = CalendarDateUtils.getSundayFirstOffset(
      firstDayOfMonth,
    );
    final int rowCount =
        ((leadingOffset + daysInMonth) / AppDimensions.calendarDaysPerWeek)
            .ceil();
    final DateTime now = DateTime.now();

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: cellSpacing,
      children: List<Widget>.generate(rowCount, (int rowIndex) {
        return Row(
          spacing: cellSpacing,
          children: List<Widget>.generate(AppDimensions.calendarDaysPerWeek, (
            int colIndex,
          ) {
            final int cellIndex =
                (rowIndex * AppDimensions.calendarDaysPerWeek) + colIndex;
            final int dayNumber = cellIndex - leadingOffset + 1;

            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return Expanded(
                child: Center(
                  child: SizedBox(width: cellSize, height: cellSize),
                ),
              );
            }

            final DateTime cellDate = DateTime(
              month.year,
              month.month,
              dayNumber,
            );

            final int count =
                reminderCountForDate?.call(cellDate) ??
                ((hasReminders?.call(cellDate) ?? false) ? 1 : 0);

            return Expanded(
              child: Center(
                child: CalendarDayCell(
                  cellSize: cellSize,
                  dayNumber: dayNumber,
                  isSelected: CalendarDateUtils.isSameDay(
                    cellDate,
                    selectedDate,
                  ),
                  isToday: CalendarDateUtils.isSameDay(cellDate, now),
                  reminderCount: count,
                  onTap: () => onSelectDate(cellDate),
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}
