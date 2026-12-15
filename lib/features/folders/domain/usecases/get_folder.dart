import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';

class GetFolder {
  final FolderRepository repository;

  GetFolder(this.repository);

  Future<Folder?> call(String id) => repository.getFolderById(id);
}
