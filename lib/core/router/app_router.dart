import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/features/calendar/views/pages/add_reminder_page.dart';
import 'package:keysi_notes/features/calendar/views/pages/calendar_page.dart';
import 'package:keysi_notes/features/folders/views/pages/folders_page.dart';
import 'package:keysi_notes/features/note_editor/views/pages/note_editor_page.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/views/pages/home_page.dart';
import 'package:keysi_notes/features/settings/views/pages/about_page.dart';
import 'package:keysi_notes/features/settings/views/pages/settings_page.dart';
import 'package:keysi_notes/features/shared/views/layouts/back_to_exit_scope.dart';
import 'package:keysi_notes/features/vault/views/pages/vault_page.dart';

GoRouter appRouter() => GoRouter(
  initialLocation: AppRoutes.home,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.home,
      builder: (BuildContext context, GoRouterState state) {
        return BackToExitScope(
          child: HomePage(
            selectedFolderId:
                state.uri.queryParameters[AppRoutes.folderQueryParam],
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.noteNewPattern,
      builder: (BuildContext context, GoRouterState state) {
        final NoteType type = NoteType.values.byName(
          state.pathParameters[AppRoutes.typePathParam]!,
        );

        return NoteEditorPage(type: type);
      },
    ),
    GoRoute(
      path: AppRoutes.noteEditPattern,
      builder: (BuildContext context, GoRouterState state) {
        final NoteType type = NoteType.values.byName(
          state.pathParameters[AppRoutes.typePathParam]!,
        );

        return NoteEditorPage(
          type: type,
          noteId: state.pathParameters[AppRoutes.idPathParam],
        );
      },
    ),
    GoRoute(
      path: AppRoutes.folders,
      builder: (BuildContext context, GoRouterState state) =>
          const BackToExitScope(child: FoldersPage()),
    ),
    GoRoute(
      path: AppRoutes.vault,
      builder: (BuildContext context, GoRouterState state) =>
          const BackToExitScope(child: VaultPage()),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (BuildContext context, GoRouterState state) =>
          const BackToExitScope(child: SettingsPage()),
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.settingsAboutRelative,
          builder: (BuildContext context, GoRouterState state) =>
              const AboutPage(),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.calendar,
      builder: (BuildContext context, GoRouterState state) =>
          const BackToExitScope(child: CalendarPage()),
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.calendarReminderNewRelative,
          builder: (BuildContext context, GoRouterState state) {
            final String? dateParam =
                state.uri.queryParameters[AppRoutes.dateQueryParam];
            final DateTime? parsedDate = dateParam != null
                ? DateTime.tryParse(dateParam)
                : null;
            final DateTime initialDate = parsedDate ?? DateTime.now();

            return AddReminderPage(initialDate: initialDate);
          },
        ),
      ],
    ),
  ],
);
