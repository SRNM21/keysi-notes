import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/features/calendar/bloc/calendar_bloc.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_card.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_event_dots.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_header.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_year_view.dart';
import 'package:keysi_notes/features/calendar/views/components/date_time_picker_sheet.dart';
import 'package:keysi_notes/features/calendar/views/components/mini_month_grid.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_alert_picker_sheet.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_detail_dialog.dart';
import 'package:keysi_notes/features/calendar/views/components/reminders_section.dart';
import 'package:keysi_notes/features/calendar/views/components/repeat_picker_sheet.dart';
import 'package:keysi_notes/features/calendar/views/pages/add_reminder_page.dart';
import 'package:keysi_notes/features/calendar/views/pages/calendar_page.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/folders/domain/usecases/index.dart';
import 'package:keysi_notes/features/notes/domain/usecases/get_note_count.dart';
import 'package:keysi_notes/features/shared/views/components/header_icon_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  group('CalendarPage Tests', () {
    Widget createWidget({CalendarBloc? bloc, ThemeData? theme}) {
      return MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
        home: bloc != null
            ? BlocProvider<CalendarBloc>.value(
                value: bloc,
                child: const CalendarPage(),
              )
            : const CalendarPage(),
      );
    }

    CalendarBloc createLoadedBloc(CalendarLoaded initialState) {
      final CalendarBloc bloc = CalendarBloc()..emit(initialState);
      addTearDown(bloc.close);
      return bloc;
    }

    testWidgets('renders header, calendar card, and reminders section', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.byType(CalendarHeader), findsOneWidget);
      expect(find.text(AppStrings.calendarHeaderTitle), findsOneWidget);
      expect(find.byTooltip(AppStrings.sidebarTooltip), findsOneWidget);
      expect(find.byTooltip(AppStrings.addReminderAction), findsNothing);
      expect(find.byType(HeaderIconButton), findsOneWidget);

      expect(find.byType(CalendarCard), findsOneWidget);
      expect(find.text(AppStrings.todayLabel), findsNWidgets(2));

      expect(find.byType(RemindersSection), findsOneWidget);
      expect(find.text(AppStrings.calendarRemindersTitle), findsOneWidget);
      expect(
        find.text(AppStrings.calendarAddReminderButtonText),
        findsOneWidget,
      );
      expect(find.text(AppStrings.calendarEmptyRemindersText), findsOneWidget);
    });

    testWidgets('calendar starts on Sunday with Sunday as first column', (
      WidgetTester tester,
    ) async {
      final CalendarBloc bloc = createLoadedBloc(
        CalendarLoaded(
          selectedDate: DateTime(2026, 10, 2),
          focusedMonth: DateTime(2026, 10),
        ),
      );

      await tester.pumpWidget(createWidget(bloc: bloc));
      await tester.pumpAndSettle();

      expect(find.text('Oct 2026'), findsOneWidget);
      expect(find.byTooltip('Sunday'), findsOneWidget);
      expect(find.byTooltip('Monday'), findsOneWidget);
      expect(find.byTooltip('Tuesday'), findsOneWidget);
      expect(find.byTooltip('Wednesday'), findsOneWidget);
      expect(find.byTooltip('Thursday'), findsOneWidget);
      expect(find.byTooltip('Friday'), findsOneWidget);
      expect(find.byTooltip('Saturday'), findsOneWidget);

      final double sundayX = tester.getCenter(find.byTooltip('Sunday')).dx;
      final double mondayX = tester.getCenter(find.byTooltip('Monday')).dx;
      final double saturdayX = tester.getCenter(find.byTooltip('Saturday')).dx;
      expect(sundayX, lessThan(mondayX));
      expect(mondayX, lessThan(saturdayX));

      final double oct4X = tester
          .getCenter(
            find.descendant(
              of: find.byType(CalendarCard),
              matching: find.text('4'),
            ),
          )
          .dx;
      expect(oct4X, closeTo(sundayX, 1));

      final double oct3X = tester
          .getCenter(
            find.descendant(
              of: find.byType(CalendarCard),
              matching: find.text('3'),
            ),
          )
          .dx;
      expect(oct3X, closeTo(saturdayX, 1));
    });

    testWidgets('calendar day cells maintain a 1:1 aspect ratio', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final CalendarBloc bloc = createLoadedBloc(
        CalendarLoaded(
          selectedDate: DateTime(2026, 10, 15),
          focusedMonth: DateTime(2026, 10),
        ),
      );

      await tester.pumpWidget(createWidget(bloc: bloc));
      await tester.pumpAndSettle();

      final Finder dayCellInkWell = find
          .ancestor(
            of: find.descendant(
              of: find.byType(CalendarCard),
              matching: find.text('15'),
            ),
            matching: find.byType(InkWell),
          )
          .first;

      final Size cellSize = tester.getSize(dayCellInkWell);
      expect(cellSize.width, closeTo(cellSize.height, 0.5));
      expect(cellSize.width, greaterThan(30));
    });

    testWidgets(
      'toggling year view switches header text immediately without text animation',
      (WidgetTester tester) async {
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: DateTime(2026, 10, 2),
            focusedMonth: DateTime(2026, 10),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(CalendarCard),
            matching: find.byType(SlideTransition),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(CalendarCard),
            matching: find.byType(FadeTransition),
          ),
          findsNothing,
        );

        await tester.tap(find.text('Oct 2026'));
        await tester.pump();

        expect(find.text('2026'), findsOneWidget);
        expect(find.byType(CalendarYearView), findsOneWidget);

        await tester.tap(find.text('2026'));
        await tester.pump();

        expect(find.text('Oct 2026'), findsOneWidget);
        expect(find.byType(CalendarYearView), findsNothing);
      },
    );

    testWidgets(
      'relative date displays correct text for past, today, and future',
      (WidgetTester tester) async {
        final DateTime now = DateTime.now();
        final DateTime today = DateTime(now.year, now.month, now.day);
        final DateTime inThreeDays = today.add(const Duration(days: 3));
        final DateTime inOneDay = today.add(const Duration(days: 1));
        final DateTime oneDayAgo = today.subtract(const Duration(days: 1));
        final DateTime fourDaysAgo = today.subtract(const Duration(days: 4));

        expect(RemindersSection.getRelativeDateString(today), 'Today');
        expect(RemindersSection.getRelativeDateString(inOneDay), 'In 1 day');
        expect(
          RemindersSection.getRelativeDateString(inThreeDays),
          'In 3 days',
        );
        expect(RemindersSection.getRelativeDateString(oneDayAgo), '1 day ago');
        expect(
          RemindersSection.getRelativeDateString(fourDaysAgo),
          '4 days ago',
        );

        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: inThreeDays,
            focusedMonth: DateTime(inThreeDays.year, inThreeDays.month),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        expect(find.text('In 3 days'), findsOneWidget);
      },
    );

    testWidgets(
      'slidable days container triggers month navigation on horizontal swipe',
      (WidgetTester tester) async {
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: DateTime(2026, 10, 15),
            focusedMonth: DateTime(2026, 10),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        expect(find.text('Oct 2026'), findsOneWidget);

        final Finder pageViewFinder = find.descendant(
          of: find.byType(CalendarCard),
          matching: find.byType(PageView),
        );
        expect(pageViewFinder, findsOneWidget);

        await tester.drag(pageViewFinder, const Offset(-400, 0));
        await tester.pumpAndSettle();

        expect(find.text('Nov 2026'), findsOneWidget);
        expect((bloc.state as CalendarLoaded).focusedMonth.month, 11);

        await tester.drag(pageViewFinder, const Offset(400, 0));
        await tester.pumpAndSettle();

        expect(find.text('Oct 2026'), findsOneWidget);
        expect((bloc.state as CalendarLoaded).focusedMonth.month, 10);
      },
    );

    testWidgets('navigation buttons slide month forwards and backwards', (
      WidgetTester tester,
    ) async {
      final CalendarBloc bloc = createLoadedBloc(
        CalendarLoaded(
          selectedDate: DateTime(2026, 10, 15),
          focusedMonth: DateTime(2026, 10),
        ),
      );

      await tester.pumpWidget(createWidget(bloc: bloc));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(AppStrings.nextMonthTooltip));
      await tester.pumpAndSettle();
      expect(find.text('Nov 2026'), findsOneWidget);

      await tester.tap(find.byTooltip(AppStrings.previousMonthTooltip));
      await tester.pumpAndSettle();
      expect(find.text('Oct 2026'), findsOneWidget);
    });

    testWidgets(
      'selected date styling differentiates today vs non-today selected date',
      (WidgetTester tester) async {
        final DateTime now = DateTime.now();
        final DateTime today = DateTime(now.year, now.month, now.day);
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: today,
            focusedMonth: DateTime(today.year, today.month),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        final Finder todayText = find.descendant(
          of: find.byType(CalendarCard),
          matching: find.text('${today.day}'),
        );
        final Text todayTextWidget = tester.widget<Text>(todayText.first);
        expect(todayTextWidget.style?.color, AppColors.white);
        expect(todayTextWidget.style?.fontWeight, FontWeight.w400);

        final DateTime otherDate = today.day != 15
            ? DateTime(today.year, today.month, 15)
            : DateTime(today.year, today.month, 16);

        bloc.emit(
          CalendarLoaded(
            selectedDate: otherDate,
            focusedMonth: DateTime(today.year, today.month),
          ),
        );
        await tester.pumpAndSettle();

        final Finder otherText = find.descendant(
          of: find.byType(CalendarCard),
          matching: find.text('${otherDate.day}'),
        );
        final Text otherTextWidget = tester.widget<Text>(otherText.first);
        expect(otherTextWidget.style?.color, AppColors.sweetBerry);
        expect(otherTextWidget.style?.fontWeight, FontWeight.w400);
      },
    );

    testWidgets('month and year header is clickable and toggles year view', (
      WidgetTester tester,
    ) async {
      final CalendarBloc bloc = createLoadedBloc(
        CalendarLoaded(
          selectedDate: DateTime(2026, 10, 2),
          focusedMonth: DateTime(2026, 10),
        ),
      );

      await tester.pumpWidget(createWidget(bloc: bloc));
      await tester.pumpAndSettle();

      expect(find.text('Oct 2026'), findsOneWidget);
      expect(find.byType(CalendarYearView), findsNothing);
      expect(find.byType(RemindersSection), findsOneWidget);

      await tester.tap(find.text('Oct 2026'));
      await tester.pumpAndSettle();

      expect(find.text('2026'), findsOneWidget);
      expect(find.byType(CalendarYearView), findsOneWidget);
      expect(find.byType(MiniMonthGrid), findsNWidgets(12));
      expect(find.byType(RemindersSection), findsNothing);

      expect(find.text('Jan'), findsOneWidget);
      expect(find.text('Feb'), findsOneWidget);
      expect(find.text('Nov'), findsOneWidget);
      expect(find.text('Dec'), findsOneWidget);

      await tester.tap(find.text('2026'));
      await tester.pumpAndSettle();

      expect(find.text('Oct 2026'), findsOneWidget);
      expect(find.byType(CalendarYearView), findsNothing);
      expect(find.byType(RemindersSection), findsOneWidget);
    });

    testWidgets(
      'Today button in year view closes year view, navigates to today, and selects today',
      (WidgetTester tester) async {
        final DateTime now = DateTime.now();
        final DateTime pastDate = DateTime(2026, 3, 15);
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: pastDate,
            focusedMonth: DateTime(2026, 3),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Mar 2026'));
        await tester.pumpAndSettle();
        expect(find.byType(CalendarYearView), findsOneWidget);

        await tester.tap(find.text(AppStrings.todayLabel));
        await tester.pumpAndSettle();

        expect(find.byType(CalendarYearView), findsNothing);
        expect(find.byType(RemindersSection), findsOneWidget);

        final CalendarLoaded state = bloc.state as CalendarLoaded;
        expect(state.focusedMonth, DateTime(now.year, now.month));
        expect(state.selectedDate, DateTime(now.year, now.month, now.day));
      },
    );

    testWidgets('switching year does not alter the selected date', (
      WidgetTester tester,
    ) async {
      final DateTime selectedDate = DateTime(2026, 10, 15);
      final CalendarBloc bloc = createLoadedBloc(
        CalendarLoaded(
          selectedDate: selectedDate,
          focusedMonth: DateTime(2026, 10),
        ),
      );

      await tester.pumpWidget(createWidget(bloc: bloc));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Oct 2026'));
      await tester.pumpAndSettle();

      final Finder yearPageViewFinder = find.descendant(
        of: find.byType(CalendarYearView),
        matching: find.byType(PageView),
      );
      expect(yearPageViewFinder, findsOneWidget);

      await tester.drag(yearPageViewFinder, const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(find.text('2027'), findsOneWidget);

      final CalendarLoaded stateAfterSwipe = bloc.state as CalendarLoaded;
      expect(stateAfterSwipe.selectedDate, selectedDate);
    });

    testWidgets(
      'slidable year selection navigates years on swipe and redirects on month click',
      (WidgetTester tester) async {
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: DateTime(2026, 10, 2),
            focusedMonth: DateTime(2026, 10),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Oct 2026'));
        await tester.pumpAndSettle();
        expect(find.text('2026'), findsOneWidget);

        final Finder yearPageViewFinder = find.descendant(
          of: find.byType(CalendarYearView),
          matching: find.byType(PageView),
        );
        expect(yearPageViewFinder, findsOneWidget);

        await tester.drag(yearPageViewFinder, const Offset(-400, 0));
        await tester.pumpAndSettle();
        expect(find.text('2027'), findsOneWidget);

        await tester.drag(yearPageViewFinder, const Offset(400, 0));
        await tester.pumpAndSettle();
        expect(find.text('2026'), findsOneWidget);

        await tester.tap(find.byTooltip(AppStrings.previousYearTooltip));
        await tester.pumpAndSettle();
        expect(find.text('2025'), findsOneWidget);

        await tester.tap(find.byTooltip(AppStrings.nextYearTooltip));
        await tester.pumpAndSettle();
        expect(find.text('2026'), findsOneWidget);

        await tester.tap(find.text('Feb'));
        await tester.pumpAndSettle();

        expect(find.text('Feb 2026'), findsOneWidget);
        expect(find.byType(CalendarYearView), findsNothing);
        expect(find.byType(RemindersSection), findsOneWidget);
        expect((bloc.state as CalendarLoaded).focusedMonth, DateTime(2026, 2));
        expect(
          find.descendant(
            of: find.byType(CalendarCard),
            matching: find.text('28'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(CalendarCard),
            matching: find.text('30'),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'year view is 2-column layout (6 rows × 2 columns) and readable on mobile',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: DateTime(2026, 10, 2),
            focusedMonth: DateTime(2026, 10),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Oct 2026'));
        await tester.pumpAndSettle();

        expect(find.byType(MiniMonthGrid), findsNWidgets(12));

        final Size janSize = tester.getSize(find.byType(MiniMonthGrid).first);
        expect(janSize.height, greaterThanOrEqualTo(150));
      },
    );

    testWidgets(
      'event cards omit checkboxes, derive status from date, and open details in a dialog',
      (WidgetTester tester) async {
        final CalendarBloc bloc = CalendarBloc();
        addTearDown(bloc.close);
        final DateTime pastDate = DateTime(2020, 10, 2);
        bloc.emit(
          CalendarLoaded(
            selectedDate: pastDate,
            focusedMonth: DateTime(2020, 10),
            reminders: <CalendarReminder>[
              CalendarReminder(
                id: 'rem_1',
                title: 'Team Meeting',
                startDateTime: DateTime(2020, 10, 2, 10),
                endDateTime: DateTime(2020, 10, 2, 11),
                repeat: ReminderRepeat.weekly,
                alert: const ReminderAlert(
                  value: 15,
                  unit: ReminderAlertUnit.minutes,
                ),
              ),
            ],
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.calendarEmptyRemindersText), findsNothing);
        expect(find.text('Team Meeting'), findsOneWidget);
        expect(find.text('10:00 AM – 11:00 AM'), findsOneWidget);
        expect(find.text(AppStrings.completedStatusLabel), findsOneWidget);
        expect(find.byType(Checkbox), findsNothing);
        expect(find.text('Weekly'), findsNothing);
        expect(find.text('15 minutes before'), findsNothing);
        expect(find.byIcon(LucideIcons.trash2600), findsNothing);

        await tester.tap(find.text('Team Meeting'));
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(ReminderDetailDialog), findsOneWidget);
        expect(find.text('Weekly'), findsOneWidget);
        expect(find.text('15 minutes before'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ReminderDetailDialog),
            matching: find.text(AppStrings.completedStatusLabel),
          ),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip(AppStrings.closeTooltip));
        await tester.pumpAndSettle();
        expect(find.byType(ReminderDetailDialog), findsNothing);

        bloc.add(const DeleteCalendarReminder('rem_1'));
        await tester.pumpAndSettle();

        expect(
          find.text(AppStrings.calendarEmptyRemindersText),
          findsOneWidget,
        );
        expect(find.text('Team Meeting'), findsNothing);
      },
    );

    testWidgets(
      'calendar card height adapts to exact row count of 4-, 5-, and 6-row months',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final CalendarBloc bloc = CalendarBloc();
        addTearDown(bloc.close);

        bloc.emit(
          CalendarLoaded(
            selectedDate: DateTime(2026, 2, 10),
            focusedMonth: DateTime(2026, 2),
          ),
        );
        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();
        final double fourRowHeight = tester
            .getSize(find.byType(CalendarCard))
            .height;

        bloc.emit(
          CalendarLoaded(
            selectedDate: DateTime(2026, 10, 10),
            focusedMonth: DateTime(2026, 10),
          ),
        );
        await tester.pumpAndSettle();
        final double fiveRowHeight = tester
            .getSize(find.byType(CalendarCard))
            .height;

        bloc.emit(
          CalendarLoaded(
            selectedDate: DateTime(2026, 8, 10),
            focusedMonth: DateTime(2026, 8),
          ),
        );
        await tester.pumpAndSettle();
        final double sixRowHeight = tester
            .getSize(find.byType(CalendarCard))
            .height;

        expect(fourRowHeight, lessThan(fiveRowHeight));
        expect(fiveRowHeight, lessThan(sixRowHeight));

        final Finder pageViewFinder = find.descendant(
          of: find.byType(CalendarCard),
          matching: find.byType(PageView),
        );
        await tester.drag(pageViewFinder, const Offset(-400, 0));
        await tester.pumpAndSettle();

        expect(find.text('Sep 2026'), findsOneWidget);
        expect(
          tester.getSize(find.byType(CalendarCard)).height,
          closeTo(fiveRowHeight, 1),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('calendar renders cleanly in dark theme without exceptions', (
      WidgetTester tester,
    ) async {
      final CalendarBloc bloc = CalendarBloc();
      addTearDown(bloc.close);
      bloc.emit(
        CalendarLoaded(
          selectedDate: DateTime(2026, 10, 15),
          focusedMonth: DateTime(2026, 10),
          reminders: <CalendarReminder>[
            CalendarReminder(
              id: 'dark_1',
              title: 'Evening Walk',
              startDateTime: DateTime(2026, 10, 15, 18),
              endDateTime: DateTime(2026, 10, 15, 19),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        createWidget(bloc: bloc, theme: AppTheme.darkTheme),
      );
      await tester.pumpAndSettle();

      expect(find.text('Evening Walk'), findsOneWidget);
      await tester.tap(find.text('Evening Walk'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'clicking + Add Reminder in RemindersSection opens AddReminderPage with From and To auto-filled',
      (WidgetTester tester) async {
        final DateTime selectedDate = DateTime(2026, 10, 15);
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: selectedDate,
            focusedMonth: DateTime(2026, 10),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.calendarAddReminderButtonText));
        await tester.pumpAndSettle();

        expect(find.byType(AddReminderPage), findsOneWidget);
        expect(find.text(AppStrings.newReminderTitle), findsOneWidget);
        final double headerBottom = tester
            .getBottomLeft(find.text(AppStrings.newReminderTitle))
            .dy;
        final double titleTop = tester
            .getTopLeft(find.byKey(const Key(AppStrings.reminderTitleFieldKey)))
            .dy;
        expect(titleTop - headerBottom, lessThan(60));

        expect(
          find.byKey(const Key(AppStrings.fromDateTimeButtonKey)),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key(AppStrings.toDateTimeButtonKey)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key(AppStrings.fromDateTimeButtonKey)),
            matching: find.textContaining('Oct 15, 2026'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key(AppStrings.toDateTimeButtonKey)),
            matching: find.textContaining('Oct 15, 2026'),
          ),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const Key(AppStrings.reminderTitleFieldKey)),
          'Dentist Appointment',
        );
        await tester.tap(
          find.byKey(const Key(AppStrings.submitReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AddReminderPage), findsNothing);
        final CalendarLoaded state = bloc.state as CalendarLoaded;
        expect(state.reminders, hasLength(1));
        final CalendarReminder created = state.reminders.first;
        expect(created.title, 'Dentist Appointment');
        expect(created.isAllDay, isFalse);
        expect(created.startDateTime.year, 2026);
        expect(created.startDateTime.month, 10);
        expect(created.startDateTime.day, 15);
        expect(created.endDateTime.year, 2026);
        expect(created.endDateTime.month, 10);
        expect(created.endDateTime.day, 15);
        expect(created.endDateTime.isAfter(created.startDateTime), isTrue);
        expect(created.repeat, ReminderRepeat.never);
        expect(created.alert, const ReminderAlert.atStart());
      },
    );

    testWidgets(
      'tapping From opens unified DateTimePickerSheet and updates start datetime',
      (WidgetTester tester) async {
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: DateTime(2026, 10, 15),
            focusedMonth: DateTime(2026, 10),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.calendarAddReminderButtonText));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key(AppStrings.fromDateTimeButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DateTimePickerSheet), findsOneWidget);
        expect(find.byType(CalendarDatePicker), findsOneWidget);
        expect(
          find.byKey(const Key(AppStrings.dateTimePickerTimeWheelKey)),
          findsOneWidget,
        );
        expect(find.byType(CupertinoPicker), findsNWidgets(3));
        expect(find.text('Time'), findsNothing);

        final double calendarWidth = tester
            .getSize(find.byType(CalendarDatePicker))
            .width;
        final double timePickerWidth = tester
            .getSize(
              find.byKey(const Key(AppStrings.dateTimePickerTimeWheelKey)),
            )
            .width;
        expect(timePickerWidth, closeTo(calendarWidth, 1));

        await tester.tap(
          find.descendant(
            of: find.byType(CalendarDatePicker),
            matching: find.text('18'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key(AppStrings.dateTimePickerDoneButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DateTimePickerSheet), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(const Key(AppStrings.fromDateTimeButtonKey)),
            matching: find.textContaining('Oct 18, 2026'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key(AppStrings.toDateTimeButtonKey)),
            matching: find.textContaining('Oct 18, 2026'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'all day toggle hides From/To datetimes and saves an all-day reminder',
      (WidgetTester tester) async {
        final DateTime selectedDate = DateTime(2026, 10, 20);
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: selectedDate,
            focusedMonth: DateTime(2026, 10),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.calendarAddReminderButtonText));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key(AppStrings.fromDateTimeButtonKey)),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key(AppStrings.toDateTimeButtonKey)),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key(AppStrings.allDayDateButtonKey)),
          findsNothing,
        );

        await tester.tap(find.byKey(const Key(AppStrings.allDayCheckboxKey)));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key(AppStrings.fromDateTimeButtonKey)),
          findsNothing,
        );
        expect(
          find.byKey(const Key(AppStrings.toDateTimeButtonKey)),
          findsNothing,
        );
        expect(
          find.byKey(const Key(AppStrings.allDayDateButtonKey)),
          findsOneWidget,
        );
        expect(find.text('Tue, Oct 20, 2026'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key(AppStrings.reminderTitleFieldKey)),
          'Company Holiday',
        );
        await tester.tap(
          find.byKey(const Key(AppStrings.submitReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        final CalendarLoaded state = bloc.state as CalendarLoaded;
        expect(state.reminders, hasLength(1));
        expect(state.reminders.first.isAllDay, isTrue);
        expect(state.reminders.first.date, DateTime(2026, 10, 20));
        expect(find.text('Company Holiday'), findsOneWidget);
        expect(find.text(AppStrings.allDayLabel), findsOneWidget);
      },
    );

    testWidgets(
      'Repeat and Reminder buttons open selection sheets and save custom alert',
      (WidgetTester tester) async {
        final DateTime selectedDate = DateTime(2026, 10, 12);
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: selectedDate,
            focusedMonth: DateTime(2026, 10),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.calendarAddReminderButtonText));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key(AppStrings.reminderTitleFieldKey)),
          'Daily Standup',
        );

        await tester.tap(find.byKey(const Key(AppStrings.repeatButtonKey)));
        await tester.pumpAndSettle();

        expect(find.byType(RepeatPickerSheet), findsOneWidget);
        expect(find.text(AppStrings.repeatDailyLabel), findsOneWidget);
        expect(find.text(AppStrings.repeatWeekdaysLabel), findsOneWidget);
        expect(find.text(AppStrings.repeatWeeklyLabel), findsOneWidget);
        expect(find.text(AppStrings.repeatMonthlyLabel), findsOneWidget);
        expect(find.text(AppStrings.repeatYearlyLabel), findsOneWidget);

        await tester.tap(find.text(AppStrings.repeatWeekdaysLabel));
        await tester.pumpAndSettle();

        expect(find.byType(RepeatPickerSheet), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(const Key(AppStrings.repeatButtonKey)),
            matching: find.text(AppStrings.repeatWeekdaysLabel),
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const Key(AppStrings.reminderAlertButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ReminderAlertPickerSheet), findsOneWidget);
        expect(find.text('5 minutes before'), findsOneWidget);
        expect(find.text('1 day before'), findsOneWidget);
        expect(find.text('1 month before'), findsOneWidget);
        expect(
          find.byKey(const Key(AppStrings.customAlertOptionKey)),
          findsOneWidget,
        );

        await tester.ensureVisible(
          find.byKey(const Key(AppStrings.customAlertOptionKey)),
        );
        await tester.tap(
          find.byKey(const Key(AppStrings.customAlertOptionKey)),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key(AppStrings.customAlertValueFieldKey)),
        );
        await tester.enterText(
          find.byKey(const Key(AppStrings.customAlertValueFieldKey)),
          '2',
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text(AppStrings.monthsHeading));
        await tester.tap(find.text(AppStrings.monthsHeading));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key(AppStrings.applyCustomAlertButtonKey)),
        );
        await tester.tap(
          find.byKey(const Key(AppStrings.applyCustomAlertButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ReminderAlertPickerSheet), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(const Key(AppStrings.reminderAlertButtonKey)),
            matching: find.text('2 months before'),
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const Key(AppStrings.submitReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        final CalendarLoaded state = bloc.state as CalendarLoaded;
        expect(state.reminders, hasLength(1));
        final CalendarReminder created = state.reminders.first;
        expect(created.repeat, ReminderRepeat.weekdays);
        expect(
          created.alert,
          const ReminderAlert(
            value: 2,
            unit: ReminderAlertUnit.months,
            isCustom: true,
          ),
        );
        expect(find.text('Daily Standup'), findsOneWidget);
        expect(find.text(AppStrings.repeatWeekdaysLabel), findsNothing);
        expect(find.text('2 months before'), findsNothing);

        await tester.tap(find.text('Daily Standup'));
        await tester.pumpAndSettle();

        expect(find.byType(ReminderDetailDialog), findsOneWidget);
        expect(find.text(AppStrings.repeatWeekdaysLabel), findsOneWidget);
        expect(find.text('2 months before'), findsOneWidget);
      },
    );

    testWidgets('validates empty title and invalid custom alert offset', (
      WidgetTester tester,
    ) async {
      final CalendarBloc bloc = createLoadedBloc(
        CalendarLoaded(
          selectedDate: DateTime(2026, 10, 12),
          focusedMonth: DateTime(2026, 10),
        ),
      );

      await tester.pumpWidget(createWidget(bloc: bloc));
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.calendarAddReminderButtonText));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key(AppStrings.reminderAlertButtonKey)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key(AppStrings.customAlertOptionKey)),
      );
      await tester.tap(find.byKey(const Key(AppStrings.customAlertOptionKey)));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key(AppStrings.customAlertValueFieldKey)),
        '0',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key(AppStrings.applyCustomAlertButtonKey)),
      );
      await tester.tap(
        find.byKey(const Key(AppStrings.applyCustomAlertButtonKey)),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.customAlertMinError), findsOneWidget);
      expect(find.byType(ReminderAlertPickerSheet), findsOneWidget);

      Navigator.of(tester.element(find.byType(ReminderAlertPickerSheet))).pop();
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key(AppStrings.submitReminderButtonKey)),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.reminderTitleRequiredError), findsOneWidget);
      expect(find.byType(AddReminderPage), findsOneWidget);
      expect((bloc.state as CalendarLoaded).reminders, isEmpty);
    });

    testWidgets(
      'navigates via GoRouter to /calendar/reminder/new with selected date query param',
      (WidgetTester tester) async {
        final CalendarBloc bloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: DateTime(2026, 11, 5),
            focusedMonth: DateTime(2026, 11),
          ),
        );

        final GoRouter router = GoRouter(
          initialLocation: AppRoutes.calendar,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.calendar,
              builder: (BuildContext context, GoRouterState state) =>
                  BlocProvider<CalendarBloc>.value(
                    value: bloc,
                    child: const CalendarPage(),
                  ),
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.calendarReminderNewRelative,
                  builder: (BuildContext context, GoRouterState state) {
                    final String? dateParam =
                        state.uri.queryParameters[AppRoutes.dateQueryParam];
                    final DateTime initialDate =
                        (dateParam != null
                            ? DateTime.tryParse(dateParam)
                            : null) ??
                        DateTime.now();
                    return AddReminderPage(initialDate: initialDate);
                  },
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.calendarAddReminderButtonText));
        await tester.pumpAndSettle();

        expect(find.byType(AddReminderPage), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key(AppStrings.fromDateTimeButtonKey)),
            matching: find.textContaining('Nov 5, 2026'),
          ),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const Key(AppStrings.reminderTitleFieldKey)),
          'Routed Reminder',
        );
        await tester.tap(
          find.byKey(const Key(AppStrings.submitReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AddReminderPage), findsNothing);
        final CalendarLoaded state = bloc.state as CalendarLoaded;
        expect(state.reminders, hasLength(1));
        expect(state.reminders.first.title, 'Routed Reminder');
        expect(state.reminders.first.date, DateTime(2026, 11, 5));
      },
    );

    testWidgets(
      'selecting a folder from Calendar sidebar navigates to home without popping the last GoRouter page',
      (WidgetTester tester) async {
        final CalendarBloc calendarBloc = createLoadedBloc(
          CalendarLoaded(
            selectedDate: DateTime(2026, 11, 5),
            focusedMonth: DateTime(2026, 11),
          ),
        );

        final _FakeFolderRepository folderRepo = _FakeFolderRepository();
        final _FakeNoteRepository noteRepo = _FakeNoteRepository();
        final FoldersBloc foldersBloc = FoldersBloc(
          getFolders: GetFolders(folderRepo),
          addFolder: AddFolder(folderRepo),
          deleteFolders: DeleteFolders(folderRepo),
          updateFolder: UpdateFolder(folderRepo),
          pinFolders: PinFolders(folderRepo),
          getNoteCount: GetNoteCount(noteRepo),
        );
        final DateTime now = DateTime(2026, 11, 5);
        foldersBloc.emit(
          FoldersLoaded(<Folder>[
            Folder(
              id: 'folder-1',
              name: 'Work',
              isPinned: false,
              noteCount: 2,
              createdAt: now,
              updatedAt: now,
            ),
          ], totalNoteCount: 2),
        );
        addTearDown(foldersBloc.close);

        String? landedFolderId;
        final GoRouter router = GoRouter(
          initialLocation: AppRoutes.calendar,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.home,
              builder: (BuildContext context, GoRouterState state) {
                landedFolderId =
                    state.uri.queryParameters[AppRoutes.folderQueryParam];
                return Scaffold(
                  body: Text('Home folder: ${landedFolderId ?? 'all'}'),
                );
              },
            ),
            GoRoute(
              path: AppRoutes.calendar,
              builder: (BuildContext context, GoRouterState state) =>
                  BlocProvider<CalendarBloc>.value(
                    value: calendarBloc,
                    child: const CalendarPage(),
                  ),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          BlocProvider<FoldersBloc>.value(
            value: foldersBloc,
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.sidebarTooltip));
        await tester.pumpAndSettle();
        expect(find.text('Work'), findsOneWidget);

        await tester.tap(find.text('Work'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(landedFolderId, 'folder-1');
        expect(find.text('Home folder: folder-1'), findsOneWidget);

        router.go(AppRoutes.calendar);
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.sidebarTooltip));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.allFoldersLabel));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(landedFolderId, isNull);
        expect(find.text('Home folder: all'), findsOneWidget);
      },
    );

    testWidgets(
      'displays event dots on days with events in month view and year view',
      (WidgetTester tester) async {
        final CalendarBloc bloc = CalendarBloc();
        addTearDown(bloc.close);

        bloc.emit(
          CalendarLoaded(
            selectedDate: DateTime(2026, 10, 5),
            focusedMonth: DateTime(2026, 10),
            reminders: <CalendarReminder>[
              CalendarReminder(
                id: 'e1',
                title: 'Morning Sync',
                startDateTime: DateTime(2026, 10, 5, 9),
                endDateTime: DateTime(2026, 10, 5, 10),
              ),
              CalendarReminder(
                id: 'e2',
                title: 'Design Review',
                startDateTime: DateTime(2026, 10, 5, 14),
                endDateTime: DateTime(2026, 10, 5, 15),
              ),
              CalendarReminder(
                id: 'e3',
                title: 'Evening Walk',
                startDateTime: DateTime(2026, 10, 12, 18),
                endDateTime: DateTime(2026, 10, 12, 19),
              ),
            ],
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        final List<CalendarEventDots> dotWidgets = tester
            .widgetList<CalendarEventDots>(find.byType(CalendarEventDots))
            .toList();
        expect(dotWidgets, hasLength(2));
        expect(
          dotWidgets.map((CalendarEventDots d) => d.count).toList()..sort(),
          equals(<int>[1, 2]),
        );

        await tester.tap(find.text('Oct 2026'));
        await tester.pumpAndSettle();

        expect(find.byType(CalendarYearView), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'persists reminders, edits details via dialog, and updates notifications',
      (WidgetTester tester) async {
        final _InMemoryCalendarRepository repository =
            _InMemoryCalendarRepository();
        final _FakeReminderNotificationService notificationService =
            _FakeReminderNotificationService();
        final CalendarBloc bloc = CalendarBloc(
          repository: repository,
          notificationService: notificationService,
        );
        addTearDown(bloc.close);

        bloc.emit(
          CalendarLoaded(
            selectedDate: DateTime(2026, 10, 15),
            focusedMonth: DateTime(2026, 10),
          ),
        );

        await tester.pumpWidget(createWidget(bloc: bloc));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.calendarAddReminderButtonText));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key(AppStrings.reminderAlarmSwitchKey)),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const Key(AppStrings.reminderTitleFieldKey)),
          'Flight Check-In',
        );
        await tester.tap(
          find.byKey(const Key(AppStrings.submitReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(repository.stored, hasLength(1));
        expect(notificationService.scheduledIds, hasLength(1));

        await tester.tap(find.text('Flight Check-In'));
        await tester.pumpAndSettle();

        expect(find.byType(ReminderDetailDialog), findsOneWidget);
        expect(find.text(AppStrings.eventDetailsTitle), findsOneWidget);
        expect(find.text(AppStrings.alertOnLabel), findsOneWidget);

        await tester.tap(
          find.byKey(const Key(AppStrings.editReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.editEventTitle), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key(AppStrings.reminderTitleFieldKey)),
          'Updated Flight Check-In',
        );
        await tester.ensureVisible(
          find.byKey(const Key(AppStrings.reminderAlarmSwitchKey)),
        );
        await tester.tap(
          find.byKey(const Key(AppStrings.reminderAlarmSwitchKey)),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key(AppStrings.saveEditedReminderButtonKey)),
        );
        await tester.tap(
          find.byKey(const Key(AppStrings.saveEditedReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ReminderDetailDialog), findsNothing);
        expect(find.text('Updated Flight Check-In'), findsOneWidget);
        expect(repository.stored.first.title, 'Updated Flight Check-In');
        expect(repository.stored.first.isReminderEnabled, isFalse);
        expect(notificationService.canceledIds, hasLength(1));

        await tester.tap(find.text('Updated Flight Check-In'));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.alertOffLabel), findsOneWidget);

        await tester.tap(
          find.byKey(const Key(AppStrings.deleteReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.deleteReminderTitle), findsOneWidget);
        expect(
          find.text(
            AppStrings.deleteReminderMessage('Updated Flight Check-In'),
          ),
          findsOneWidget,
        );
        expect(repository.stored, hasLength(1));

        await tester.tap(
          find.byKey(const Key(AppStrings.cancelConfirmationButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.deleteReminderTitle), findsNothing);
        expect(find.byType(ReminderDetailDialog), findsOneWidget);
        expect(repository.stored, hasLength(1));

        await tester.tap(
          find.byKey(const Key(AppStrings.deleteReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key(AppStrings.confirmDeleteReminderButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ReminderDetailDialog), findsNothing);
        expect(repository.stored, isEmpty);
        expect(notificationService.canceledIds, hasLength(2));
      },
    );
  });
}

class _InMemoryCalendarRepository implements CalendarReminderRepository {
  final List<CalendarReminder> stored = <CalendarReminder>[];

  @override
  Future<List<CalendarReminder>> getReminders() async =>
      List<CalendarReminder>.from(stored);

  @override
  Future<void> addReminder(CalendarReminder reminder) async {
    stored.add(reminder);
  }

  @override
  Future<void> updateReminder(CalendarReminder reminder) async {
    for (int i = 0; i < stored.length; i++) {
      if (stored[i].id == reminder.id) {
        stored[i] = reminder;
      }
    }
  }

  @override
  Future<void> deleteReminder(String id) async {
    stored.removeWhere((CalendarReminder r) => r.id == id);
  }
}

class _FakeReminderNotificationService implements ReminderNotificationService {
  final List<String> scheduledIds = <String>[];
  final List<String> canceledIds = <String>[];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> scheduleReminder(CalendarReminder reminder) async {
    scheduledIds.add(reminder.id);
  }

  @override
  Future<void> cancelReminder(String reminderId) async {
    canceledIds.add(reminderId);
  }

  @override
  Future<void> syncReminders(List<CalendarReminder> reminders) async {}
}

class _FakeFolderRepository extends Fake implements FolderRepository {}

class _FakeNoteRepository extends Fake implements NoteRepository {}
