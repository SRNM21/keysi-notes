import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';

final class DuplicateFolderNameException implements Exception {
  final String message;

  const DuplicateFolderNameException([
    this.message = AppStrings.folderNameDuplicateError,
  ]);

  @override
  String toString() => message;
}

abstract interface class FolderRepository {
  Future<List<Folder>> getFolders();
  Future<Folder?> getFolderById(String id);
  Future<String> addFolder(String name);
  Future<void> deleteFolders(List<String> ids, {required bool deleteNotes});

  Future<void> pinFolders(List<String> ids, bool isPinned);
  Future<void> updateFolder(Folder folder);
}
