part of 'folders_bloc.dart';

@immutable
sealed class FoldersState extends Equatable {
  const FoldersState();

  @override
  List<Object?> get props => <Object?>[];
}

final class FoldersInitial extends FoldersState {
  const FoldersInitial();
}

final class FoldersLoading extends FoldersState {
  const FoldersLoading();
}

final class FoldersLoaded extends FoldersState {
  static final Expando<Map<String, String>> _folderNameMapCache =
      Expando<Map<String, String>>();

  final List<Folder> folders;
  final Set<String> selectedIds;
  final int totalNoteCount;

  const FoldersLoaded(
    this.folders, {
    this.selectedIds = const <String>{},
    this.totalNoteCount = 0,
  });

  bool get isSelectionMode => selectedIds.isNotEmpty;

  List<Folder> get selectedFolders => folders
      .where((Folder folder) => selectedIds.contains(folder.id))
      .toList(growable: false);

  bool get allSelectedPinned => SelectionUtils.areAllSelectedMatching<Folder>(
    items: folders,
    selectedIds: selectedIds,
    idSelector: (Folder folder) => folder.id,
    predicate: (Folder folder) => folder.isPinned,
  );

  bool get allSelectedUnpinned => SelectionUtils.areAllSelectedMatching<Folder>(
    items: folders,
    selectedIds: selectedIds,
    idSelector: (Folder folder) => folder.id,
    predicate: (Folder folder) => !folder.isPinned,
  );

  bool get showPinAction => allSelectedPinned || allSelectedUnpinned;

  bool get canEditSelection =>
      selectedIds.length == 1 &&
      folders.any((Folder folder) => folder.id == selectedIds.first);

  Map<String, String> get folderNameMap =>
      _folderNameMapCache[this] ??= FolderUtils.buildFolderNameMap(folders);

  FoldersLoaded copyWith({
    List<Folder>? folders,
    Set<String>? selectedIds,
    int? totalNoteCount,
  }) {
    return FoldersLoaded(
      folders ?? this.folders,
      selectedIds: selectedIds ?? this.selectedIds,
      totalNoteCount: totalNoteCount ?? this.totalNoteCount,
    );
  }

  @override
  List<Object?> get props => <Object?>[folders, selectedIds, totalNoteCount];
}

final class FoldersError extends FoldersState {
  final String message;

  const FoldersError(this.message);

  @override
  List<Object?> get props => <Object?>[message];
}
