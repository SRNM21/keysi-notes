import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/app/package_app_info_service.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';
import 'package:keysi_notes/core/contracts/backup_file_gateway.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/contracts/time_zone_service.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/core/theme/theme_cubit.dart';
import 'package:keysi_notes/core/update/app_update_cubit.dart';
import 'package:keysi_notes/core/update/github_app_update_service.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/settings/bloc/settings_bloc.dart';
import 'package:keysi_notes/features/settings/views/components/app_update_release_notes_sheet.dart';
import 'package:keysi_notes/features/settings/views/components/change_pin_sheet.dart';
import 'package:keysi_notes/features/settings/views/components/decrypt_backup_pin_sheet.dart';
import 'package:keysi_notes/features/settings/views/components/restore_confirmation_dialog.dart';
import 'package:keysi_notes/features/settings/views/components/settings_header.dart';
import 'package:keysi_notes/features/settings/views/components/time_zone_picker_sheet.dart';
import 'package:keysi_notes/features/settings/views/components/verify_vault_pin_sheet.dart';
import 'package:keysi_notes/features/settings/views/layouts/settings_layout.dart';
import 'package:keysi_notes/features/settings/views/pages/about_page.dart';
import 'package:keysi_notes/features/shared/bloc/note_media_cubit.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/layouts/app_sidebar_drawer.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _handleEditTimeZone(
    BuildContext context,
    SettingsLoaded state,
  ) async {
    final SettingsBloc bloc = context.read<SettingsBloc>();
    final TimeZoneSelection? selection = await TimeZonePickerSheet.show(
      context,
      availableTimeZones: state.availableTimeZones,
      deviceTimeZone: state.deviceTimeZone,
      selectedTimeZone: state.selectedTimeZone,
    );

    if (selection == null || bloc.isClosed) {
      return;
    }

    bloc.add(UpdateTimeZone(selection.timeZone));
  }

  Future<void> _handleEditPin(BuildContext context) async {
    final SettingsBloc bloc = context.read<SettingsBloc>();
    final bool? updated = await ChangePinSheet.show(context);

    if (updated == true && !bloc.isClosed) {
      bloc.add(const NotifyPinUpdated());
    }
  }

  Future<void> _handleCreateBackup(BuildContext context) async {
    final SettingsBloc bloc = context.read<SettingsBloc>();
    final String? verifiedPin = await VerifyVaultPinSheet.show(
      context,
      headerTitle: AppStrings.settingsCreateBackupTitle,
      title: AppStrings.verifyPinForBackupTitle,
      subtitle: AppStrings.verifyPinForBackupSubtitle,
    );

    if (verifiedPin == null || bloc.isClosed) {
      return;
    }

    bloc.add(CreateBackup(pin: verifiedPin));
  }

  Future<void> _handleRestoreBackup(BuildContext context) async {
    final SettingsBloc bloc = context.read<SettingsBloc>();
    final String? verifiedPin = await VerifyVaultPinSheet.show(
      context,
      headerTitle: AppStrings.settingsRestoreBackupTitle,
      title: AppStrings.verifyPinForRestoreTitle,
      subtitle: AppStrings.verifyPinForRestoreSubtitle,
    );

    if (verifiedPin == null || bloc.isClosed) {
      return;
    }

    bloc.add(StartRestoreBackup(pin: verifiedPin));
  }

  Future<void> _handleRestorePrompt(
    BuildContext context,
    PickedBackupFile pickedFile,
  ) async {
    final SettingsBloc bloc = context.read<SettingsBloc>();
    final bool? confirmed = await RestoreConfirmationDialog.show(
      context,
      fileName: pickedFile.fileName,
    );

    if (confirmed != true || !context.mounted) {
      if (!bloc.isClosed) {
        bloc.add(const CancelRestoreBackup());
      }
      return;
    }

    final BackupRestoreSummary? summary = await DecryptBackupPinSheet.show(
      context,
      backupBytes: pickedFile.bytes,
    );

    if (bloc.isClosed) {
      return;
    }

    if (summary == null) {
      bloc.add(const CancelRestoreBackup());
      return;
    }

    bloc.add(CompleteRestoreBackup(summary));
  }

  void _handleOpenAbout(BuildContext context) {
    unawaited(
      NavigationUtils.pushOrMaterial<void>(
        context,
        route: AppRoutes.settingsAbout,
        fallbackBuilder: (_) => const AboutPage(),
      ),
    );
  }

  void _handleViewReleaseNotes(
    BuildContext context,
    AppUpdateState updateState,
  ) {
    final AppUpdateRelease? release = updateState.availableRelease;
    if (release == null || !release.hasReleaseNotes) {
      return;
    }
    unawaited(AppUpdateReleaseNotesSheet.show(context, release: release));
  }

  void _syncAppDataBlocs(BuildContext context) {
    final NotesBloc? notesBloc = context.readOrNull<NotesBloc>();
    if (notesBloc != null && !notesBloc.isClosed) {
      notesBloc.add(const LoadNotes());
    }

    final FoldersBloc? foldersBloc = context.readOrNull<FoldersBloc>();
    if (foldersBloc != null && !foldersBloc.isClosed) {
      foldersBloc.add(const LoadFolders());
    }

    final ThemeCubit? themeCubit = context.readOrNull<ThemeCubit>();
    if (themeCubit != null && !themeCubit.isClosed) {
      unawaited(themeCubit.loadThemeMode());
    }

    final NoteMediaCubit? mediaCubit = context.readOrNull<NoteMediaCubit>();
    if (mediaCubit != null && !mediaCubit.isClosed) {
      mediaCubit.notifyMediaChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocLayout<AppUpdateCubit, AppUpdateState>(
      reuseExisting: true,
      create: (BuildContext ctx) => AppUpdateCubit(
        updateService:
            ctx.readOrNull<AppUpdateService>() ??
            GitHubAppUpdateService(
              appInfoService:
                  ctx.readOrNull<AppInfoService>() ?? PackageAppInfoService(),
            ),
      ),
      listenWhen: (AppUpdateState previous, AppUpdateState current) {
        if (current.feedback == null) {
          return false;
        }
        return current.feedback!.sequence != previous.feedback?.sequence;
      },
      listener: (BuildContext context, AppUpdateState updateState) {
        final AppUpdateFeedback feedback = updateState.feedback!;
        Messenger.showSnackBar(
          content: Flexible(child: Text(feedback.message)),
          isError: feedback.isError,
        );
      },
      builder: (BuildContext context, AppUpdateState updateState) {
        return BlocLayout<SettingsBloc, SettingsState>(
          reuseExisting: true,
          create: (BuildContext ctx) => SettingsBloc(
            appSettingRepository: ctx.read<AppSettingRepository>(),
            timeZoneService: ctx.read<TimeZoneService>(),
            backupService: ctx.read<BackupService>(),
            calendarReminderRepository: ctx.read<CalendarReminderRepository>(),
            reminderNotificationService: ctx
                .read<ReminderNotificationService>(),
            appInfoService: ctx.readOrNull<AppInfoService>(),
          )..add(const LoadSettings()),
          builder: (BuildContext context, SettingsState state) {
            return MultiBlocListener(
              listeners: <BlocListener<SettingsBloc, SettingsState>>[
                BlocListener<SettingsBloc, SettingsState>(
                  listenWhen: (SettingsState previous, SettingsState current) {
                    if (current is! SettingsLoaded ||
                        current.feedback == null) {
                      return false;
                    }
                    final SettingsLoaded? prev = previous is SettingsLoaded
                        ? previous
                        : null;
                    return current.feedback!.sequence !=
                        prev?.feedback?.sequence;
                  },
                  listener: (BuildContext context, SettingsState currentState) {
                    final SettingsLoaded loaded =
                        currentState as SettingsLoaded;
                    Messenger.showSnackBar(
                      content: Flexible(child: Text(loaded.feedback!.message)),
                      isError: loaded.feedback!.isError,
                    );
                  },
                ),
                BlocListener<SettingsBloc, SettingsState>(
                  listenWhen: (SettingsState previous, SettingsState current) {
                    if (current is! SettingsLoaded ||
                        current.pendingRestoreFile == null) {
                      return false;
                    }
                    final SettingsLoaded? prev = previous is SettingsLoaded
                        ? previous
                        : null;
                    return current.restorePromptSequence !=
                        (prev?.restorePromptSequence ?? 0);
                  },
                  listener: (BuildContext context, SettingsState currentState) {
                    final SettingsLoaded loaded =
                        currentState as SettingsLoaded;
                    unawaited(
                      _handleRestorePrompt(context, loaded.pendingRestoreFile!),
                    );
                  },
                ),
                BlocListener<SettingsBloc, SettingsState>(
                  listenWhen: (SettingsState previous, SettingsState current) {
                    if (current is! SettingsLoaded) {
                      return false;
                    }
                    final SettingsLoaded? prev = previous is SettingsLoaded
                        ? previous
                        : null;
                    return prev == null || current.themeMode != prev.themeMode;
                  },
                  listener: (BuildContext context, SettingsState currentState) {
                    final SettingsLoaded loaded =
                        currentState as SettingsLoaded;
                    final ThemeCubit? themeCubit = context
                        .readOrNull<ThemeCubit>();
                    if (themeCubit != null && !themeCubit.isClosed) {
                      themeCubit.applyThemeMode(loaded.themeMode);
                    }
                  },
                ),
                BlocListener<SettingsBloc, SettingsState>(
                  listenWhen: (SettingsState previous, SettingsState current) {
                    if (current is! SettingsLoaded) {
                      return false;
                    }
                    final SettingsLoaded? prev = previous is SettingsLoaded
                        ? previous
                        : null;
                    return current.dataSyncVersion >
                        (prev?.dataSyncVersion ?? 0);
                  },
                  listener: (BuildContext context, SettingsState currentState) {
                    _syncAppDataBlocs(context);
                  },
                ),
              ],
              child: _SettingsPageBody(
                state: state,
                updateState: updateState,
                onEditTimeZone: (SettingsLoaded loaded) =>
                    unawaited(_handleEditTimeZone(context, loaded)),
                onEditPin: () => unawaited(_handleEditPin(context)),
                onCreateBackup: () => unawaited(_handleCreateBackup(context)),
                onRestoreBackup: () => unawaited(_handleRestoreBackup(context)),
                onOpenAbout: () => _handleOpenAbout(context),
                onViewReleaseNotes: () =>
                    _handleViewReleaseNotes(context, updateState),
              ),
            );
          },
        );
      },
    );
  }
}

class _SettingsPageBody extends StatelessWidget {
  final SettingsState state;
  final AppUpdateState updateState;
  final ValueChanged<SettingsLoaded> onEditTimeZone;
  final VoidCallback onEditPin;
  final VoidCallback onCreateBackup;
  final VoidCallback onRestoreBackup;
  final VoidCallback onOpenAbout;
  final VoidCallback onViewReleaseNotes;

  const _SettingsPageBody({
    required this.state,
    required this.updateState,
    required this.onEditTimeZone,
    required this.onEditPin,
    required this.onCreateBackup,
    required this.onRestoreBackup,
    required this.onOpenAbout,
    required this.onViewReleaseNotes,
  });

  @override
  Widget build(BuildContext context) {
    if (state is SettingsLoaded) {
      final SettingsLoaded loaded = state as SettingsLoaded;
      final SettingsBloc bloc = context.read<SettingsBloc>();
      final AppUpdateCubit updateCubit = context.read<AppUpdateCubit>();
      return SettingsLayout(
        state: loaded,
        updateState: updateState,
        onThemeModeSelected: (AppThemeMode mode) =>
            bloc.add(SelectThemeMode(mode)),
        onEditTimeZone: () => onEditTimeZone(loaded),
        onEditPin: onEditPin,
        onCreateBackup: onCreateBackup,
        onRestoreBackup: onRestoreBackup,
        onOpenAbout: onOpenAbout,
        onCheckForUpdates: () =>
            unawaited(updateCubit.checkForUpdate(userInitiated: true)),
        onStartUpdate: () => unawaited(updateCubit.startUpdate()),
        onCancelUpdateDownload: updateCubit.cancelDownload,
        onInstallUpdate: () => unawaited(updateCubit.installDownloadedUpdate()),
        onViewReleaseNotes: onViewReleaseNotes,
      );
    }

    return Scaffold(
      drawer: AppSidebarDrawer(
        onFolderSelected: (String? folderId) {
          context.go(AppRoutes.homeWithFolder(folderId));
        },
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const SettingsHeader(),
            Expanded(
              child: Center(
                child: state is SettingsError
                    ? Text(
                        AppStrings.errorPrefix(
                          (state as SettingsError).message,
                        ),
                      )
                    : const CircularProgressIndicator(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
