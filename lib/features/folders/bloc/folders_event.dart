part of 'folders_bloc.dart';

@immutable
sealed class FoldersEvent extends Equatable {
  const FoldersEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class LoadFolders extends FoldersEvent {
  const LoadFolders();
}

final class ToggleFolderSelection extends FoldersEvent {
  final String id;

  const ToggleFolderSelection(this.id);

  @override
  List<Object?> get props => <Object?>[id];
}

final class ClearSelection extends FoldersEvent {
  const ClearSelection();
}

final class SelectAllFolders extends FoldersEvent {
  const SelectAllFolders();
}

final class TogglePinFoldersEvent extends FoldersEvent {
  final List<String> ids;
  final bool isPinned;

  const TogglePinFoldersEvent(this.ids, this.isPinned);

  @override
  List<Object?> get props => <Object?>[ids, isPinned];
}

final class AddFolderEvent extends FoldersEvent {
  final String name;

  const AddFolderEvent(this.name);

  @override
  List<Object?> get props => <Object?>[name];
}

final class DeleteFoldersEvent extends FoldersEvent {
  final List<String> ids;
  final bool deleteNotes;

  const DeleteFoldersEvent(this.ids, {required this.deleteNotes});

  @override
  List<Object?> get props => <Object?>[ids, deleteNotes];
}

final class EditFolderEvent extends FoldersEvent {
  final Folder folder;

  const EditFolderEvent(this.folder);

  @override
  List<Object?> get props => <Object?>[folder];
}
