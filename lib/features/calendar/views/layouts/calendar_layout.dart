import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/bloc/calendar_bloc.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/domain/types/reminder_detail_result.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_card.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_header.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_detail_dialog.dart';
import 'package:keysi_notes/features/calendar/views/components/reminders_section.dart';
import 'package:keysi_notes/features/calendar/views/pages/add_reminder_page.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/layouts/app_sidebar_drawer.dart';

class CalendarLayout extends StatefulWidget {
  final CalendarLoaded state;

  const CalendarLayout({super.key, required this.state});

  @override
  State<CalendarLayout> createState() => _CalendarLayoutState();
}

class _CalendarLayoutState extends State<CalendarLayout> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant CalendarLayout oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.state.isYearView &&
        widget.state.isYearView &&
        _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openAddReminder(
    BuildContext context, {
    DateTime? initialDate,
  }) async {
    final CalendarBloc bloc = context.read<CalendarBloc>();
    final DateTime targetDate = initialDate ?? widget.state.selectedDate;

    final CalendarReminder? created =
        await NavigationUtils.pushOrMaterial<CalendarReminder>(
          context,
          route: AppRoutes.newCalendarReminder(targetDate),
          fallbackBuilder: (_) => AddReminderPage(initialDate: targetDate),
        );

    if (created != null && !bloc.isClosed) {
      bloc.add(AddCalendarReminder(created));
    }
  }

  Future<void> _openReminderDetail(
    BuildContext context,
    CalendarReminder reminder,
    DateTime occurrenceDate,
  ) async {
    final CalendarBloc bloc = context.read<CalendarBloc>();
    final ReminderDetailResult? result = await ReminderDetailDialog.show(
      context: context,
      reminder: reminder,
      occurrenceDate: occurrenceDate,
    );

    if (result == null || bloc.isClosed) {
      return;
    }

    switch (result) {
      case ReminderDetailUpdated(:final CalendarReminder reminder):
        bloc.add(UpdateCalendarReminder(reminder));
      case ReminderDetailDeleted(:final String id):
        bloc.add(DeleteCalendarReminder(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final CalendarBloc calendarBloc = context.read<CalendarBloc>();
    final CalendarLoaded state = widget.state;

    return Scaffold(
      backgroundColor: context.colors.surface,
      onDrawerChanged: (bool isOpened) {
        if (isOpened) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      drawer: AppSidebarDrawer(
        onFolderSelected: (String? folderId) {
          context.go(AppRoutes.homeWithFolder(folderId));
        },
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const CalendarHeader(),
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  return SingleChildScrollView(
                    controller: _scrollController,
                    physics: state.isYearView
                        ? const NeverScrollableScrollPhysics()
                        : const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: <Widget>[
                        CalendarCard(
                          selectedDate: state.selectedDate,
                          focusedMonth: state.focusedMonth,
                          isYearView: state.isYearView,
                          displayedYear: state.activeYear,
                          availableHeight: constraints.maxHeight,
                          onSelectDate: (DateTime date) =>
                              calendarBloc.add(SelectCalendarDate(date)),
                          onChangeMonth: (DateTime month) =>
                              calendarBloc.add(ChangeFocusedMonth(month)),
                          onToggleViewMode: () =>
                              calendarBloc.add(const ToggleCalendarViewMode()),
                          onChangeDisplayedYear: (int year) =>
                              calendarBloc.add(ChangeDisplayedYear(year)),
                          onSelectMonthFromYearView: (int year, int month) =>
                              calendarBloc.add(
                                SelectCalendarMonthFromYearView(
                                  year: year,
                                  month: month,
                                ),
                              ),
                          onJumpToToday: () =>
                              calendarBloc.add(const JumpToToday()),
                          hasReminders: state.hasRemindersOnDate,
                          reminderCountForDate: state.reminderCountForDate,
                        ),
                        if (!state.isYearView) ...<Widget>[
                          const SizedBox(height: AppStyle.s2),
                          RemindersSection(
                            selectedDate: state.selectedDate,
                            reminders: state.remindersForDate(
                              state.selectedDate,
                            ),
                            onAddReminder: () => _openAddReminder(
                              context,
                              initialDate: state.selectedDate,
                            ),
                            onReminderTap: (CalendarReminder reminder) =>
                                _openReminderDetail(
                                  context,
                                  reminder,
                                  state.selectedDate,
                                ),
                          ),
                          const SizedBox(height: AppStyle.s8),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
