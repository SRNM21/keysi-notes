import 'dart:typed_data';

class PickedImageFile {
  final String fileName;
  final Uint8List bytes;

  const PickedImageFile({required this.fileName, required this.bytes});
}

abstract class ImagePickerGateway {
  Future<PickedImageFile?> pickImage({required String dialogTitle});
}
