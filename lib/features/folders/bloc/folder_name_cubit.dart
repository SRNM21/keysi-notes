import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/utils/folder_utils.dart';

final class FolderNameState extends Equatable {
  final String? errorText;
  final String? submittedName;
  final int validationSequence;

  const FolderNameState({
    this.errorText,
    this.submittedName,
    this.validationSequence = 0,
  });

  FolderNameState copyWith({
    String? Function()? errorText,
    String? Function()? submittedName,
    int? validationSequence,
  }) {
    return FolderNameState(
      errorText: errorText != null ? errorText() : this.errorText,
      submittedName: submittedName != null
          ? submittedName()
          : this.submittedName,
      validationSequence: validationSequence ?? this.validationSequence,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    errorText,
    submittedName,
    validationSequence,
  ];
}

class FolderNameCubit extends Cubit<FolderNameState> {
  final Folder? editingFolder;

  FolderNameCubit({this.editingFolder}) : super(const FolderNameState());

  void clearError() {
    if (state.errorText != null) {
      emit(state.copyWith(errorText: () => null));
    }
  }

  void submit(String rawName, {required Iterable<Folder> existingFolders}) {
    final String? error = FolderUtils.validateName(
      rawName,
      existingFolders: existingFolders,
      excludeFolderId: editingFolder?.id,
    );
    if (error != null) {
      emit(
        state.copyWith(
          errorText: () => error,
          submittedName: () => null,
          validationSequence: state.validationSequence + 1,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        errorText: () => null,
        submittedName: () => rawName.trim(),
      ),
    );
  }
}
