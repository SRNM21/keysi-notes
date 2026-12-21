import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_card_header.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_month_grid.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_weekdays_row.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_year_view.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';

class CalendarCard extends StatefulWidget {
  final DateTime selectedDate;
  final DateTime focusedMonth;
  final bool isYearView;
  final int displayedYear;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<DateTime> onChangeMonth;
  final VoidCallback onToggleViewMode;
  final ValueChanged<int> onChangeDisplayedYear;
  final void Function(int year, int month) onSelectMonthFromYearView;
  final VoidCallback onJumpToToday;
  final bool Function(DateTime date)? hasReminders;
  final int Function(DateTime date)? reminderCountForDate;
  final double? availableHeight;

  const CalendarCard({
    super.key,
    required this.selectedDate,
    required this.focusedMonth,
    required this.isYearView,
    required this.displayedYear,
    required this.onSelectDate,
    required this.onChangeMonth,
    required this.onToggleViewMode,
    required this.onChangeDisplayedYear,
    required this.onSelectMonthFromYearView,
    required this.onJumpToToday,
    this.hasReminders,
    this.reminderCountForDate,
    this.availableHeight,
  });

  @override
  State<CalendarCard> createState() => _CalendarCardState();
}

class _CalendarCardState extends State<CalendarCard> {
  late PageController _monthPageController;
  late PageController _yearPageController;

  @override
  void initState() {
    super.initState();
    _monthPageController = PageController(
      initialPage: CalendarDateUtils.monthToPage(widget.focusedMonth),
    );
    _yearPageController = PageController(
      initialPage: CalendarDateUtils.yearToPage(widget.displayedYear),
    );
  }

  @override
  void didUpdateWidget(CalendarCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isYearView != widget.isYearView) {
      if (widget.isYearView) {
        _yearPageController.dispose();
        _yearPageController = PageController(
          initialPage: CalendarDateUtils.yearToPage(widget.displayedYear),
        );
      } else {
        _monthPageController.dispose();
        _monthPageController = PageController(
          initialPage: CalendarDateUtils.monthToPage(widget.focusedMonth),
        );
      }
      return;
    }

    if (!CalendarDateUtils.isSameMonth(
      widget.focusedMonth,
      oldWidget.focusedMonth,
    )) {
      final int targetMonthPage = CalendarDateUtils.monthToPage(
        widget.focusedMonth,
      );
      if (_monthPageController.hasClients &&
          _monthPageController.page?.round() != targetMonthPage) {
        _monthPageController.jumpToPage(targetMonthPage);
      }
    }

    if (widget.displayedYear != oldWidget.displayedYear) {
      final int targetYearPage = CalendarDateUtils.yearToPage(
        widget.displayedYear,
      );
      if (_yearPageController.hasClients &&
          _yearPageController.page?.round() != targetYearPage) {
        _yearPageController.jumpToPage(targetYearPage);
      }
    }
  }

  @override
  void dispose() {
    _monthPageController.dispose();
    _yearPageController.dispose();
    super.dispose();
  }

  void _onPrevious() {
    if (widget.isYearView) {
      if (_yearPageController.hasClients) {
        _yearPageController.previousPage(
          duration: AppDimensions.calendarPageTransitionDuration,
          curve: AppDimensions.calendarPageCurve,
        );
      } else {
        widget.onChangeDisplayedYear(widget.displayedYear - 1);
      }
      return;
    }

    if (_monthPageController.hasClients) {
      _monthPageController.previousPage(
        duration: AppDimensions.calendarPageTransitionDuration,
        curve: AppDimensions.calendarPageCurve,
      );
    } else {
      widget.onChangeMonth(
        DateTime(widget.focusedMonth.year, widget.focusedMonth.month - 1),
      );
    }
  }

  void _onNext() {
    if (widget.isYearView) {
      if (_yearPageController.hasClients) {
        _yearPageController.nextPage(
          duration: AppDimensions.calendarPageTransitionDuration,
          curve: AppDimensions.calendarPageCurve,
        );
      } else {
        widget.onChangeDisplayedYear(widget.displayedYear + 1);
      }
      return;
    }

    if (_monthPageController.hasClients) {
      _monthPageController.nextPage(
        duration: AppDimensions.calendarPageTransitionDuration,
        curve: AppDimensions.calendarPageCurve,
      );
    } else {
      widget.onChangeMonth(
        DateTime(widget.focusedMonth.year, widget.focusedMonth.month + 1),
      );
    }
  }

  double _gridHeightForMonth(
    DateTime month,
    double cellSize,
    double cellSpacing,
  ) {
    final int rowCount = CalendarDateUtils.getMonthRowCount(
      month.year,
      month.month,
    );
    return (cellSize * rowCount) + (cellSpacing * (rowCount - 1));
  }

  double _resolveCurrentGridHeight(double cellSize, double cellSpacing) {
    if (_monthPageController.hasClients &&
        _monthPageController.position.hasContentDimensions) {
      final double currentPage =
          _monthPageController.page ??
          CalendarDateUtils.monthToPage(widget.focusedMonth).toDouble();
      final int lowerPage = currentPage.floor();
      final int upperPage = currentPage.ceil();
      final double fraction = currentPage - lowerPage;
      final double lowerHeight = _gridHeightForMonth(
        CalendarDateUtils.pageToMonth(lowerPage),
        cellSize,
        cellSpacing,
      );
      final double upperHeight = _gridHeightForMonth(
        CalendarDateUtils.pageToMonth(upperPage),
        cellSize,
        cellSpacing,
      );
      return lerpDouble(lowerHeight, upperHeight, fraction)!;
    }

    return _gridHeightForMonth(widget.focusedMonth, cellSize, cellSpacing);
  }

  @override
  Widget build(BuildContext context) {
    final double? yearCardHeight =
        widget.isYearView && widget.availableHeight != null
        ? (widget.availableHeight! - (AppStyle.s2 * 2) - AppStyle.s3).clamp(
            AppDimensions.calendarYearMinHeight,
            double.infinity,
          )
        : null;

    return KeysiCard(
      variant: KeysiCardVariant.elevated,
      height: yearCardHeight,
      margin: const EdgeInsets.symmetric(
        horizontal: AppStyle.s5,
        vertical: AppStyle.s2,
      ),
      padding: EdgeInsets.fromLTRB(
        AppStyle.s5,
        AppStyle.s5,
        AppStyle.s5,
        widget.isYearView ? AppStyle.s4 : AppStyle.s5,
      ),
      child: Column(
        mainAxisSize: yearCardHeight != null
            ? MainAxisSize.max
            : MainAxisSize.min,
        children: <Widget>[
          CalendarCardHeader(
            isYearView: widget.isYearView,
            displayedYear: widget.displayedYear,
            focusedMonth: widget.focusedMonth,
            onToggleViewMode: widget.onToggleViewMode,
            onPrevious: _onPrevious,
            onToday: widget.onJumpToToday,
            onNext: _onNext,
          ),
          if (!widget.isYearView) ...<Widget>[
            const SizedBox(height: AppStyle.s4),
            const CalendarWeekdaysRow(),
            const SizedBox(height: AppStyle.s2),
            _SlidableCalendarDaysContainer(
              controller: _monthPageController,
              selectedDate: widget.selectedDate,
              onChangeMonth: widget.onChangeMonth,
              onSelectDate: widget.onSelectDate,
              hasReminders: widget.hasReminders,
              reminderCountForDate: widget.reminderCountForDate,
              resolveGridHeight: _resolveCurrentGridHeight,
            ),
          ] else ...<Widget>[
            const SizedBox(height: AppStyle.s3),
            const KeysiDivider(alpha: AppDimensions.alphaYearDivider),
            const SizedBox(height: AppStyle.s3),
            if (yearCardHeight != null)
              Expanded(
                child: CalendarYearView(
                  controller: _yearPageController,
                  focusedMonth: widget.focusedMonth,
                  hasReminders: widget.hasReminders,
                  onSelectMonth: widget.onSelectMonthFromYearView,
                  onYearChanged: widget.onChangeDisplayedYear,
                ),
              )
            else
              SizedBox(
                height: AppDimensions.calendarYearGridHeight,
                child: CalendarYearView(
                  controller: _yearPageController,
                  focusedMonth: widget.focusedMonth,
                  hasReminders: widget.hasReminders,
                  onSelectMonth: widget.onSelectMonthFromYearView,
                  onYearChanged: widget.onChangeDisplayedYear,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SlidableCalendarDaysContainer extends StatelessWidget {
  final PageController controller;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onChangeMonth;
  final ValueChanged<DateTime> onSelectDate;
  final bool Function(DateTime date)? hasReminders;
  final int Function(DateTime date)? reminderCountForDate;
  final double Function(double cellSize, double cellSpacing) resolveGridHeight;

  const _SlidableCalendarDaysContainer({
    required this.controller,
    required this.selectedDate,
    required this.onChangeMonth,
    required this.onSelectDate,
    required this.hasReminders,
    required this.reminderCountForDate,
    required this.resolveGridHeight,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double cellSpacing = AppDimensions.calendarDayCellSpacing;
        final double rawCellSize =
            (constraints.maxWidth -
                (cellSpacing * (AppDimensions.calendarDaysPerWeek - 1))) /
            AppDimensions.calendarDaysPerWeek;
        final double cellSize = rawCellSize
            .clamp(0, AppDimensions.calendarMaxDayCellSize)
            .toDouble();

        final Widget pageView = PageView.builder(
          controller: controller,
          onPageChanged: (int page) {
            onChangeMonth(CalendarDateUtils.pageToMonth(page));
          },
          itemBuilder: (BuildContext context, int page) {
            return ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: 0,
                maxHeight: double.infinity,
                child: CalendarMonthGrid(
                  month: CalendarDateUtils.pageToMonth(page),
                  selectedDate: selectedDate,
                  cellSize: cellSize,
                  cellSpacing: cellSpacing,
                  hasReminders: hasReminders,
                  reminderCountForDate: reminderCountForDate,
                  onSelectDate: onSelectDate,
                ),
              ),
            );
          },
        );

        return AnimatedBuilder(
          animation: controller,
          child: pageView,
          builder: (BuildContext context, Widget? child) {
            return SizedBox(
              height: resolveGridHeight(cellSize, cellSpacing),
              child: child,
            );
          },
        );
      },
    );
  }
}
