import 'package:flutter/material.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/features/calendar/bloc/calendar_bloc.dart';
import 'package:keysi_notes/features/calendar/views/layouts/calendar_layout.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocLayout<CalendarBloc, CalendarState>(
      reuseExisting: true,
      create: (BuildContext ctx) => CalendarBloc(
        repository: ctx.readOrNull<CalendarReminderRepository>(),
        notificationService: ctx.readOrNull<ReminderNotificationService>(),
      )..add(const LoadCalendar()),
      builder: (BuildContext context, CalendarState state) {
        if (state is CalendarLoaded) {
          return CalendarLayout(state: state);
        }

        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
