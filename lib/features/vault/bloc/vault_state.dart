part of 'vault_bloc.dart';

@immutable
sealed class VaultState extends Equatable {
  const VaultState();

  String get enteredPin => '';

  bool get isKeypadEnabled =>
      this is! VaultTimeout &&
      this is! VaultLoading &&
      this is! VaultUnlockAttempt;

  @override
  List<Object?> get props => <Object?>[];
}

final class VaultInitial extends VaultState {
  const VaultInitial();
}

final class VaultLoading extends VaultState {
  const VaultLoading();
}

final class VaultUnlockAttempt extends VaultState {
  @override
  final String enteredPin;

  const VaultUnlockAttempt({this.enteredPin = ''});

  @override
  List<Object?> get props => <Object?>[enteredPin];
}

final class VaultError extends VaultState {
  final String message;
  final int attemptsRemaining;
  final int errorSequence;

  const VaultError({
    required this.message,
    required this.attemptsRemaining,
    this.errorSequence = 0,
  });

  @override
  List<Object?> get props => <Object?>[
    message,
    attemptsRemaining,
    errorSequence,
  ];
}

final class VaultLocked extends VaultState {
  final String? message;
  @override
  final String enteredPin;

  const VaultLocked({this.message, this.enteredPin = ''});

  @override
  List<Object?> get props => <Object?>[message, enteredPin];
}

final class VaultTimeout extends VaultState {
  final int secondsRemaining;
  final String message;
  final bool shouldShake;

  const VaultTimeout({
    required this.secondsRemaining,
    this.message = AppStrings.defaultTimeoutMessage,
    this.shouldShake = false,
  });

  @override
  List<Object?> get props => <Object?>[secondsRemaining, message, shouldShake];
}

final class VaultUnlocked extends VaultState {
  static final Expando<List<Note>> _filteredNotesCache = Expando<List<Note>>();

  final List<Note> notes;
  final String searchQuery;
  final Set<String> selectedIds;
  final int publicSyncVersion;

  const VaultUnlocked({
    this.notes = const <Note>[],
    this.searchQuery = '',
    this.selectedIds = const <String>{},
    this.publicSyncVersion = 0,
  });

  List<Note> get filteredNotes => _filteredNotesCache[this] ??=
      NoteUtils.filter(notes: notes, folderId: null, query: searchQuery);

  bool get isSelectionMode => selectedIds.isNotEmpty;

  bool get allSelectedPinned => SelectionUtils.areAllSelectedMatching<Note>(
    items: notes,
    selectedIds: selectedIds,
    idSelector: (Note note) => note.id,
    predicate: (Note note) => note.isPinned,
  );

  VaultUnlocked copyWith({
    List<Note>? notes,
    String? searchQuery,
    Set<String>? selectedIds,
    int? publicSyncVersion,
  }) {
    return VaultUnlocked(
      notes: notes ?? this.notes,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedIds: selectedIds ?? this.selectedIds,
      publicSyncVersion: publicSyncVersion ?? this.publicSyncVersion,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    notes,
    searchQuery,
    selectedIds,
    publicSyncVersion,
  ];
}
