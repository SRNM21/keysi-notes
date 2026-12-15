import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:keysi_notes/core/contracts/backup_file_gateway.dart';

class FilePickerBackupFileGateway implements BackupFileGateway {
  const FilePickerBackupFileGateway();

  @override
  Future<String?> saveBackupFile({
    required String fileName,
    required Uint8List bytes,
    required String dialogTitle,
    required String mimeType,
  }) async {
    final Uri? savedUri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      dialogTitle: dialogTitle,
      mimeType: mimeType,
    );

    return savedUri?.toString();
  }

  @override
  Future<PickedBackupFile?> pickBackupFile({
    required String dialogTitle,
  }) async {
    final PlatformFile? file = await FilePicker.pickFile(
      dialogTitle: dialogTitle,
    );

    if (file == null) {
      return null;
    }

    final Uint8List bytes = await file.readAsBytes();
    return PickedBackupFile(fileName: file.name, bytes: bytes);
  }
}
