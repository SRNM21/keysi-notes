import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';

class FolderUtils {
  const FolderUtils._();

  static Folder createAllFolder(int totalNoteCount) {
    final DateTime now = DateTime.now();
    return Folder(
      id: AppStrings.allFolderId,
      name: AppStrings.allFoldersLabel,
      isPinned: false,
      noteCount: totalNoteCount,
      createdAt: now,
      updatedAt: now,
    );
  }

  static Map<String, String> buildFolderNameMap(List<Folder> folders) {
    return <String, String>{
      for (final Folder folder in folders) folder.id: folder.name,
    };
  }

  static Folder? findFolderById(List<Folder> folders, String? id) {
    if (id == null) return null;

    for (final Folder folder in folders) {
      if (folder.id == id) {
        return folder;
      }
    }

    return null;
  }

  static String normalizeName(String name) => name.trim().toLowerCase();

  static bool isDuplicateName(
    Iterable<Folder> folders,
    String candidateName, {
    String? excludeFolderId,
  }) {
    final String normalized = normalizeName(candidateName);
    if (normalized.isEmpty) {
      return false;
    }

    if (normalized == normalizeName(AppStrings.allFoldersLabel)) {
      return true;
    }

    for (final Folder folder in folders) {
      if (excludeFolderId != null && folder.id == excludeFolderId) {
        continue;
      }
      if (normalizeName(folder.name) == normalized) {
        return true;
      }
    }

    return false;
  }

  static String? validateName(
    String rawName, {
    required Iterable<Folder> existingFolders,
    String? excludeFolderId,
  }) {
    final String trimmed = rawName.trim();
    if (trimmed.isEmpty) {
      return AppStrings.folderNameRequiredError;
    }

    if (isDuplicateName(
      existingFolders,
      trimmed,
      excludeFolderId: excludeFolderId,
    )) {
      return AppStrings.folderNameDuplicateError;
    }

    return null;
  }
}
