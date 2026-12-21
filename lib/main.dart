import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/app/app_dependencies.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/image_picker_gateway.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/contracts/time_zone_service.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/router/app_router.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/core/theme/theme_cubit.dart';
import 'package:keysi_notes/core/update/app_update_cubit.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/usecases/index.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/notes/domain/usecases/index.dart';
import 'package:keysi_notes/features/shared/bloc/note_media_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AppDependencies dependencies = AppDependencies();
  await Future.wait<Object?>(<Future<Object?>>[
    dependencies.seed(),
    dependencies.appInfoService.getVersionInfo(),
  ]);
  final AppThemeMode initialThemeMode = await dependencies.appSettingRepository
      .getThemeMode();
  unawaited(dependencies.initializeNotifications());
  unawaited(dependencies.cleanupOrphanedMedia());

  runApp(
    KeysiNotesApp(
      dependencies: dependencies,
      initialThemeMode: initialThemeMode,
    ),
  );
}

class KeysiNotesApp extends StatefulWidget {
  final AppDependencies dependencies;
  final AppThemeMode? initialThemeMode;
  final GoRouter? router;

  const KeysiNotesApp({
    super.key,
    required this.dependencies,
    this.initialThemeMode,
    this.router,
  });

  @override
  State<KeysiNotesApp> createState() => _KeysiNotesAppState();
}

class _KeysiNotesAppState extends State<KeysiNotesApp> {
  late final GoRouter _router;
  late final bool _ownsRouter;
  late final AppUpdateCubit _appUpdateCubit;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _ownsRouter = widget.router == null;
    _router = widget.router ?? appRouter();
    _appUpdateCubit = AppUpdateCubit(
      updateService: widget.dependencies.appUpdateService,
    );
    _lifecycleListener = AppLifecycleListener(
      onResume: () => unawaited(_appUpdateCubit.handleAppResumed()),
    );
    unawaited(_appUpdateCubit.checkForUpdate());
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    unawaited(_appUpdateCubit.close());
    if (_ownsRouter) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: <RepositoryProvider<Object>>[
        RepositoryProvider<AppSettingRepository>.value(
          value: widget.dependencies.appSettingRepository,
        ),
        RepositoryProvider<NoteRepository>.value(
          value: widget.dependencies.noteRepository,
        ),
        RepositoryProvider<NoteMediaRepository>.value(
          value: widget.dependencies.noteMediaRepository,
        ),
        RepositoryProvider<ImagePickerGateway>.value(
          value: widget.dependencies.imagePickerGateway,
        ),
        RepositoryProvider<FolderRepository>.value(
          value: widget.dependencies.folderRepository,
        ),
        RepositoryProvider<CalendarReminderRepository>.value(
          value: widget.dependencies.calendarReminderRepository,
        ),
        RepositoryProvider<ReminderNotificationService>.value(
          value: widget.dependencies.reminderNotificationService,
        ),
        RepositoryProvider<TimeZoneService>.value(
          value: widget.dependencies.timeZoneService,
        ),
        RepositoryProvider<BackupService>.value(
          value: widget.dependencies.backupService,
        ),
        RepositoryProvider<AppInfoService>.value(
          value: widget.dependencies.appInfoService,
        ),
        RepositoryProvider<AppUpdateService>.value(
          value: widget.dependencies.appUpdateService,
        ),
      ],
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<AppUpdateCubit>.value(value: _appUpdateCubit),
          BlocProvider<NoteMediaCubit>(
            create: (BuildContext context) => NoteMediaCubit(
              mediaRepository: context.read<NoteMediaRepository>(),
            ),
          ),
          BlocProvider<ThemeCubit>(
            create: (BuildContext context) {
              final ThemeCubit cubit = ThemeCubit(
                appSettingRepository: context.read<AppSettingRepository>(),
                initialThemeMode:
                    widget.initialThemeMode ?? AppThemeMode.system,
              );
              if (widget.initialThemeMode == null) {
                unawaited(cubit.loadThemeMode());
              }
              return cubit;
            },
          ),
          BlocProvider<NotesBloc>(
            create: (BuildContext context) {
              final NoteRepository repository = context.read<NoteRepository>();

              return NotesBloc(
                getPublicNotes: GetPublicNotes(repository),
                deleteNotes: DeleteNotes(repository),
                pinNotes: PinNotes(repository),
                moveNotes: MoveNotes(repository),
                hideNotes: HideNotes(repository),
              )..add(const LoadNotes());
            },
          ),
          BlocProvider<FoldersBloc>(
            create: (BuildContext context) {
              final FolderRepository folderRepository = context
                  .read<FolderRepository>();
              final NoteRepository noteRepository = context
                  .read<NoteRepository>();

              return FoldersBloc(
                getFolders: GetFolders(folderRepository),
                addFolder: AddFolder(folderRepository),
                deleteFolders: DeleteFolders(folderRepository),
                updateFolder: UpdateFolder(folderRepository),
                pinFolders: PinFolders(folderRepository),
                getNoteCount: GetNoteCount(noteRepository),
              )..add(const LoadFolders());
            },
          ),
        ],
        child: BlocBuilder<ThemeCubit, AppThemeMode>(
          builder: (BuildContext context, AppThemeMode themeMode) {
            return MaterialApp.router(
              scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
              title: AppStrings.appTitle,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode.materialThemeMode,
              themeAnimationCurve: AppDimensions.defaultAnimationCurve,
              builder: (BuildContext context, Widget? child) {
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: AppTheme.systemOverlayStyle(context.theme.brightness),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
