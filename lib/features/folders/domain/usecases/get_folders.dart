import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';

class GetFolders {
  final FolderRepository repository;

  GetFolders(this.repository);

  Future<List<Folder>> call() => repository.getFolders();
}
