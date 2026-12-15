import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/shared/utils/folder_utils.dart';

class EditorFolderUtils {
  const EditorFolderUtils._();

  static String resolveTitle({
    required NoteEditorState editorState,
    required FoldersState foldersState,
  }) {
    if (editorState.isPrivate) {
      return Config.vaultHeaderTitle;
    }

    if (editorState.folderId == null) {
      return Config.homePageHeaderTitle;
    }

    if (foldersState is FoldersLoaded) {
      final Folder? folder = FolderUtils.findFolderById(
        foldersState.folders,
        editorState.folderId,
      );

      if (folder != null) {
        return folder.name;
      }
    }

    return editorState.folderName ?? Config.homePageHeaderTitle;
  }
}
