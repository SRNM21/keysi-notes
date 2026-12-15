import 'package:keysi_notes/features/folders/domain/entities/folder.dart';

abstract interface class FolderRepository {
  Future<List<Folder>> getFolders();
  Future<Folder?> getFolderById(String id);
  Future<String> addFolder(String name);
  Future<void> deleteFolders(List<String> ids, {required bool deleteNotes});

  Future<void> pinFolders(List<String> ids, bool isPinned);
  Future<void> updateFolder(Folder folder);
}
