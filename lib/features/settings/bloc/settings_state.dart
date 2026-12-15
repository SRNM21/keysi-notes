part of 'settings_bloc.dart';

class SettingsFeedback extends Equatable {
  final String message;
  final bool isError;
  final int sequence;

  const SettingsFeedback({
    required this.message,
    this.isError = false,
    required this.sequence,
  });

  @override
  List<Object?> get props => <Object?>[message, isError, sequence];
}

sealed class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => <Object?>[];
}

final class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

final class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

final class SettingsLoaded extends SettingsState {
  final String? selectedTimeZone;
  final String activeTimeZone;
  final String deviceTimeZone;
  final List<String> availableTimeZones;
  final AppThemeMode themeMode;
  final AppVersionInfo appVersionInfo;
  final bool isBackingUp;
  final bool isRestoring;
  final PickedBackupFile? pendingRestoreFile;
  final int restorePromptSequence;
  final int dataSyncVersion;
  final SettingsFeedback? feedback;

  const SettingsLoaded({
    required this.selectedTimeZone,
    required this.activeTimeZone,
    required this.deviceTimeZone,
    required this.availableTimeZones,
    required this.themeMode,
    this.appVersionInfo = AppVersionInfo.empty,
    this.isBackingUp = false,
    this.isRestoring = false,
    this.pendingRestoreFile,
    this.restorePromptSequence = 0,
    this.dataSyncVersion = 0,
    this.feedback,
  });

  bool get isBusy => isBackingUp || isRestoring;

  String get timeZoneSummary => TimeZoneUtils.summaryLabel(
    selectedTimeZone: selectedTimeZone,
    activeTimeZone: activeTimeZone,
  );

  String get aboutSubtitle => appVersionInfo.shortLabel.isNotEmpty
      ? appVersionInfo.shortLabel
      : AppStrings.settingsAboutFallbackSubtitle;

  SettingsLoaded copyWith({
    String? Function()? selectedTimeZone,
    String? activeTimeZone,
    String? deviceTimeZone,
    List<String>? availableTimeZones,
    AppThemeMode? themeMode,
    AppVersionInfo? appVersionInfo,
    bool? isBackingUp,
    bool? isRestoring,
    PickedBackupFile? Function()? pendingRestoreFile,
    int? restorePromptSequence,
    int? dataSyncVersion,
    SettingsFeedback? Function()? feedback,
  }) {
    return SettingsLoaded(
      selectedTimeZone: selectedTimeZone != null
          ? selectedTimeZone()
          : this.selectedTimeZone,
      activeTimeZone: activeTimeZone ?? this.activeTimeZone,
      deviceTimeZone: deviceTimeZone ?? this.deviceTimeZone,
      availableTimeZones: availableTimeZones ?? this.availableTimeZones,
      themeMode: themeMode ?? this.themeMode,
      appVersionInfo: appVersionInfo ?? this.appVersionInfo,
      isBackingUp: isBackingUp ?? this.isBackingUp,
      isRestoring: isRestoring ?? this.isRestoring,
      pendingRestoreFile: pendingRestoreFile != null
          ? pendingRestoreFile()
          : this.pendingRestoreFile,
      restorePromptSequence:
          restorePromptSequence ?? this.restorePromptSequence,
      dataSyncVersion: dataSyncVersion ?? this.dataSyncVersion,
      feedback: feedback != null ? feedback() : this.feedback,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    selectedTimeZone,
    activeTimeZone,
    deviceTimeZone,
    availableTimeZones,
    themeMode,
    appVersionInfo,
    isBackingUp,
    isRestoring,
    pendingRestoreFile,
    restorePromptSequence,
    dataSyncVersion,
    feedback,
  ];
}

final class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => <Object?>[message];
}
