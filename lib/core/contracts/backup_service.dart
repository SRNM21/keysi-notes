import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:keysi_notes/core/contracts/backup_file_gateway.dart';

sealed class BackupException implements Exception {
  final String message;

  const BackupException(this.message);

  @override
  String toString() => message;
}

final class BackupFormatException extends BackupException {
  const BackupFormatException(super.message);
}

final class BackupInvalidPinException extends BackupException {
  const BackupInvalidPinException(super.message);
}

final class BackupStorageException extends BackupException {
  const BackupStorageException(super.message);
}

class BackupExportResult extends Equatable {
  final String fileName;
  final int noteCount;
  final int folderCount;
  final int reminderCount;

  const BackupExportResult({
    required this.fileName,
    required this.noteCount,
    required this.folderCount,
    required this.reminderCount,
  });

  @override
  List<Object?> get props => <Object?>[
    fileName,
    noteCount,
    folderCount,
    reminderCount,
  ];
}

class BackupRestoreSummary extends Equatable {
  final int noteCount;
  final int folderCount;
  final int reminderCount;

  const BackupRestoreSummary({
    required this.noteCount,
    required this.folderCount,
    required this.reminderCount,
  });

  @override
  List<Object?> get props => <Object?>[noteCount, folderCount, reminderCount];
}

abstract interface class BackupService {
  Future<BackupExportResult?> createAndSaveBackup({required String pin});
  Future<PickedBackupFile?> pickAndValidateBackup();
  Future<BackupRestoreSummary> restoreBackup({
    required Uint8List bytes,
    required String pin,
  });
}
