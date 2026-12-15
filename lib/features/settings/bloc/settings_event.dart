part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class LoadSettings extends SettingsEvent {
  const LoadSettings();
}

final class UpdateTimeZone extends SettingsEvent {
  final String? timeZone;

  const UpdateTimeZone(this.timeZone);

  @override
  List<Object?> get props => <Object?>[timeZone];
}

final class SelectThemeMode extends SettingsEvent {
  final AppThemeMode themeMode;

  const SelectThemeMode(this.themeMode);

  @override
  List<Object?> get props => <Object?>[themeMode];
}

final class CreateBackup extends SettingsEvent {
  final String pin;

  const CreateBackup({required this.pin});

  @override
  List<Object?> get props => <Object?>[pin];
}

final class StartRestoreBackup extends SettingsEvent {
  final String pin;

  const StartRestoreBackup({required this.pin});

  @override
  List<Object?> get props => <Object?>[pin];
}

final class CancelRestoreBackup extends SettingsEvent {
  const CancelRestoreBackup();
}

final class CompleteRestoreBackup extends SettingsEvent {
  final BackupRestoreSummary summary;

  const CompleteRestoreBackup(this.summary);

  @override
  List<Object?> get props => <Object?>[summary];
}

final class NotifyPinUpdated extends SettingsEvent {
  const NotifyPinUpdated();
}
