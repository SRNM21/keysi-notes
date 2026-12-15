import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';
import 'package:keysi_notes/features/calendar/views/components/mini_month_grid.dart';

class CalendarYearView extends StatelessWidget {
  final PageController controller;
  final DateTime? focusedMonth;
  final bool Function(DateTime date)? hasReminders;
  final void Function(int year, int month) onSelectMonth;
  final ValueChanged<int> onYearChanged;

  const CalendarYearView({
    super.key,
    required this.controller,
    this.focusedMonth,
    this.hasReminders,
    required this.onSelectMonth,
    required this.onYearChanged,
  });

  static int pageToYear(int page) => CalendarDateUtils.pageToYear(page);

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: controller,
      onPageChanged: (int page) => onYearChanged(pageToYear(page)),
      itemBuilder: (BuildContext context, int page) {
        return _YearMonthsGrid(
          year: pageToYear(page),
          focusedMonth: focusedMonth,
          hasReminders: hasReminders,
          onSelectMonth: onSelectMonth,
        );
      },
    );
  }
}

class _YearMonthsGrid extends StatelessWidget {
  final int year;
  final DateTime? focusedMonth;
  final bool Function(DateTime date)? hasReminders;
  final void Function(int year, int month) onSelectMonth;

  const _YearMonthsGrid({
    required this.year,
    required this.focusedMonth,
    this.hasReminders,
    required this.onSelectMonth,
  });

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppStyle.s2),
      child: Column(
        spacing: AppStyle.s3,
        children: List<Widget>.generate(AppDimensions.calendarYearRows, (
          int rowIndex,
        ) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppStyle.s3,
            children: List<Widget>.generate(AppDimensions.calendarYearColumns, (
              int colIndex,
            ) {
              final int month =
                  (rowIndex * AppDimensions.calendarYearColumns) + colIndex + 1;
              final bool isCurrentMonth =
                  year == now.year && month == now.month;
              final bool isFocusedMonth =
                  focusedMonth != null &&
                  year == focusedMonth!.year &&
                  month == focusedMonth!.month;

              return Expanded(
                child: MiniMonthGrid(
                  year: year,
                  month: month,
                  today: now,
                  isCurrentMonth: isCurrentMonth,
                  isFocusedMonth: isFocusedMonth,
                  hasReminders: hasReminders,
                  onSelectMonth: onSelectMonth,
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}
