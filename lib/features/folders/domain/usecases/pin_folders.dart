import 'package:keysi_notes/core/contracts/folder_repository.dart';

class PinFolders {
  final FolderRepository repository;

  PinFolders(this.repository);

  Future<void> call(List<String> ids, bool value) =>
      repository.pinFolders(ids, value);
}
