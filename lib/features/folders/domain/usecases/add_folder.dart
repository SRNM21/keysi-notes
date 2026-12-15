import 'package:keysi_notes/core/contracts/folder_repository.dart';

class AddFolder {
  final FolderRepository repository;

  AddFolder(this.repository);

  Future<String> call(String name) => repository.addFolder(name);
}
