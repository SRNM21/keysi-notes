import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/image_picker_gateway.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';

class FilePickerImagePickerGateway implements ImagePickerGateway {
  const FilePickerImagePickerGateway();

  @override
  Future<PickedImageFile?> pickImage({required String dialogTitle}) async {
    final PlatformFile? file = await FilePicker.pickFile(
      dialogTitle: dialogTitle,
      type: FileType.image,
    );

    if (file == null) {
      return null;
    }

    final int? knownLength = file.lengthSync() ?? await file.length();
    if (knownLength != null && knownLength > AppDimensions.maxNoteImageBytes) {
      throw const NoteImageTooLargeException(AppStrings.imageTooLargeError);
    }

    final Uint8List bytes = await file.readAsBytes();
    if (bytes.length > AppDimensions.maxNoteImageBytes) {
      throw const NoteImageTooLargeException(AppStrings.imageTooLargeError);
    }

    return PickedImageFile(fileName: file.name, bytes: bytes);
  }
}
