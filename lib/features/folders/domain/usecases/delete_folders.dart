import 'package:keysi_notes/core/contracts/folder_repository.dart';

class DeleteFolders {
  final FolderRepository repository;

  DeleteFolders(this.repository);

  Future<void> call(List<String> ids, {bool? deleteNotes}) {
    return repository.deleteFolders(ids, deleteNotes: deleteNotes ?? false);
  }
}
