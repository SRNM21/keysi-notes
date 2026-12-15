import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class PickedBackupFile extends Equatable {
  final String fileName;
  final Uint8List bytes;

  const PickedBackupFile({required this.fileName, required this.bytes});

  @override
  List<Object?> get props => <Object?>[fileName, bytes];
}

abstract interface class BackupFileGateway {
  Future<String?> saveBackupFile({
    required String fileName,
    required Uint8List bytes,
    required String dialogTitle,
    required String mimeType,
  });

  Future<PickedBackupFile?> pickBackupFile({required String dialogTitle});
}
