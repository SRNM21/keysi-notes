import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';

class UpdateFolder {
  final FolderRepository repository;

  UpdateFolder(this.repository);

  Future<void> call(Folder folder) => repository.updateFolder(folder);
}
