import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/app/package_app_info_service.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/backup_file_gateway.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/contracts/time_zone_service.dart';
import 'package:keysi_notes/core/extensions/int.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/settings/utils/time_zone_utils.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final AppSettingRepository _appSettingRepository;
  final TimeZoneService _timeZoneService;
  final BackupService _backupService;
  final CalendarReminderRepository _calendarReminderRepository;
  final ReminderNotificationService _reminderNotificationService;
  final AppInfoService _appInfoService;

  int _feedbackSequence = 0;
  int _restorePromptSequence = 0;
  int _dataSyncVersion = 0;

  SettingsBloc({
    required AppSettingRepository appSettingRepository,
    required TimeZoneService timeZoneService,
    required BackupService backupService,
    required CalendarReminderRepository calendarReminderRepository,
    required ReminderNotificationService reminderNotificationService,
    AppInfoService? appInfoService,
  }) : _appSettingRepository = appSettingRepository,
       _timeZoneService = timeZoneService,
       _backupService = backupService,
       _calendarReminderRepository = calendarReminderRepository,
       _reminderNotificationService = reminderNotificationService,
       _appInfoService = appInfoService ?? PackageAppInfoService(),
       super(const SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateTimeZone>(_onUpdateTimeZone);
    on<SelectThemeMode>(_onSelectThemeMode);
    on<CreateBackup>(_onCreateBackup);
    on<StartRestoreBackup>(_onStartRestoreBackup);
    on<CancelRestoreBackup>(_onCancelRestoreBackup);
    on<CompleteRestoreBackup>(_onCompleteRestoreBackup);
    on<NotifyPinUpdated>(_onNotifyPinUpdated);
  }

  SettingsFeedback _nextFeedback(String message, {bool isError = false}) {
    _feedbackSequence++;
    return SettingsFeedback(
      message: message,
      isError: isError,
      sequence: _feedbackSequence,
    );
  }

  Future<SettingsLoaded> _readCurrentSettings({
    SettingsFeedback? feedback,
  }) async {
    final (
      String? savedTimeZone,
      String deviceTimeZone,
      AppThemeMode themeMode,
      AppVersionInfo appVersionInfo,
    ) = await (
      _appSettingRepository.getTimeZone(),
      _timeZoneService.getDeviceTimeZone(),
      _appSettingRepository.getThemeMode(),
      _appInfoService.getVersionInfo(),
    ).wait;
    final String activeTimeZone = await _timeZoneService.applyTimeZone(
      savedTimeZone,
    );
    final List<String> availableTimeZones = _timeZoneService
        .getAvailableTimeZones();

    return SettingsLoaded(
      selectedTimeZone: savedTimeZone,
      activeTimeZone: activeTimeZone,
      deviceTimeZone: deviceTimeZone,
      availableTimeZones: availableTimeZones,
      themeMode: themeMode,
      appVersionInfo: appVersionInfo,
      restorePromptSequence: _restorePromptSequence,
      dataSyncVersion: _dataSyncVersion,
      feedback: feedback,
    );
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsLoading());

    try {
      final SettingsLoaded loaded = await _readCurrentSettings();
      if (isClosed || emit.isDone) return;
      emit(loaded);
    } catch (_) {
      if (isClosed || emit.isDone) return;
      emit(const SettingsError(AppStrings.settingsLoadErrorMessage));
    }
  }

  Future<void> _onUpdateTimeZone(
    UpdateTimeZone event,
    Emitter<SettingsState> emit,
  ) async {
    if (state is! SettingsLoaded) return;
    final SettingsLoaded current = state as SettingsLoaded;

    try {
      await _appSettingRepository.setTimeZone(event.timeZone);
      final String activeTimeZone = await _timeZoneService.applyTimeZone(
        event.timeZone,
      );
      final List<CalendarReminder> reminders = await _calendarReminderRepository
          .getReminders();
      await _reminderNotificationService.syncReminders(reminders);

      if (isClosed || emit.isDone) return;
      emit(
        current.copyWith(
          selectedTimeZone: () => event.timeZone,
          activeTimeZone: activeTimeZone,
          feedback: () => _nextFeedback(AppStrings.timeZoneUpdatedMessage),
        ),
      );
    } catch (_) {
      if (isClosed || emit.isDone) return;
      emit(
        current.copyWith(
          feedback: () => _nextFeedback(
            AppStrings.timeZoneUpdateErrorMessage,
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onSelectThemeMode(
    SelectThemeMode event,
    Emitter<SettingsState> emit,
  ) async {
    if (state is! SettingsLoaded) return;
    final SettingsLoaded current = state as SettingsLoaded;
    if (current.themeMode == event.themeMode) return;

    emit(current.copyWith(themeMode: event.themeMode));

    try {
      await _appSettingRepository.setThemeMode(event.themeMode);
    } catch (_) {
      if (isClosed || emit.isDone) return;
      emit(
        current.copyWith(
          feedback: () => _nextFeedback(
            AppStrings.settingsThemeSaveErrorMessage,
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onCreateBackup(
    CreateBackup event,
    Emitter<SettingsState> emit,
  ) async {
    if (state is! SettingsLoaded) return;
    final SettingsLoaded current = state as SettingsLoaded;
    if (current.isBusy) return;

    emit(current.copyWith(isBackingUp: true));

    try {
      final BackupExportResult? result = await _backupService
          .createAndSaveBackup(pin: event.pin);

      if (isClosed || emit.isDone) return;

      if (result == null) {
        emit(current.copyWith(isBackingUp: false));
        return;
      }

      emit(
        current.copyWith(
          isBackingUp: false,
          feedback: () =>
              _nextFeedback(AppStrings.backupCreatedMessage(result.fileName)),
        ),
      );
    } on BackupException catch (error) {
      if (isClosed || emit.isDone) return;
      emit(
        current.copyWith(
          isBackingUp: false,
          feedback: () => _nextFeedback(error.message, isError: true),
        ),
      );
    } catch (_) {
      if (isClosed || emit.isDone) return;
      emit(
        current.copyWith(
          isBackingUp: false,
          feedback: () =>
              _nextFeedback(AppStrings.backupExportErrorMessage, isError: true),
        ),
      );
    }
  }

  Future<void> _onStartRestoreBackup(
    StartRestoreBackup event,
    Emitter<SettingsState> emit,
  ) async {
    if (state is! SettingsLoaded) return;
    final SettingsLoaded current = state as SettingsLoaded;
    if (current.isBusy) return;

    emit(current.copyWith(isRestoring: true));

    try {
      final bool isPinValid = await _appSettingRepository.verifyPin(event.pin);
      if (isClosed || emit.isDone) return;

      if (!isPinValid) {
        emit(
          current.copyWith(
            isRestoring: false,
            feedback: () =>
                _nextFeedback(AppStrings.invalidPinMessage, isError: true),
          ),
        );
        return;
      }

      final PickedBackupFile? picked = await _backupService
          .pickAndValidateBackup();

      if (isClosed || emit.isDone) return;

      if (picked == null) {
        emit(current.copyWith(isRestoring: false));
        return;
      }

      _restorePromptSequence++;
      emit(
        current.copyWith(
          isRestoring: false,
          pendingRestoreFile: () => picked,
          restorePromptSequence: _restorePromptSequence,
        ),
      );
    } on BackupException catch (error) {
      if (isClosed || emit.isDone) return;
      emit(
        current.copyWith(
          isRestoring: false,
          feedback: () => _nextFeedback(error.message, isError: true),
        ),
      );
    } catch (_) {
      if (isClosed || emit.isDone) return;
      emit(
        current.copyWith(
          isRestoring: false,
          feedback: () => _nextFeedback(
            AppStrings.backupRestoreErrorMessage,
            isError: true,
          ),
        ),
      );
    }
  }

  void _onCancelRestoreBackup(
    CancelRestoreBackup event,
    Emitter<SettingsState> emit,
  ) {
    if (state is! SettingsLoaded) return;
    final SettingsLoaded current = state as SettingsLoaded;

    emit(current.copyWith(pendingRestoreFile: () => null));
  }

  Future<void> _onCompleteRestoreBackup(
    CompleteRestoreBackup event,
    Emitter<SettingsState> emit,
  ) async {
    _dataSyncVersion++;
    final BackupRestoreSummary summary = event.summary;
    final SettingsFeedback feedback = _nextFeedback(
      AppStrings.backupRestoredMessage(
        notesLabel: summary.noteCount.pluralize(AppStrings.noteSingular),
        foldersLabel: summary.folderCount.pluralize(AppStrings.folderSingular),
        remindersLabel: summary.reminderCount.pluralize(
          AppStrings.reminderSingular,
        ),
      ),
    );

    try {
      final SettingsLoaded reloaded = await _readCurrentSettings(
        feedback: feedback,
      );
      if (isClosed || emit.isDone) return;
      emit(reloaded);
    } catch (_) {
      if (isClosed || emit.isDone) return;
      if (state is SettingsLoaded) {
        emit(
          (state as SettingsLoaded).copyWith(
            pendingRestoreFile: () => null,
            dataSyncVersion: _dataSyncVersion,
            feedback: () => feedback,
          ),
        );
      }
    }
  }

  void _onNotifyPinUpdated(
    NotifyPinUpdated event,
    Emitter<SettingsState> emit,
  ) {
    if (state is! SettingsLoaded) return;
    final SettingsLoaded current = state as SettingsLoaded;

    emit(
      current.copyWith(
        feedback: () => _nextFeedback(AppStrings.pinUpdatedMessage),
      ),
    );
  }
}
