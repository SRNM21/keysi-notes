part of 'vault_bloc.dart';

@immutable
sealed class VaultEvent extends Equatable {
  const VaultEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class EnterVaultPinDigit extends VaultEvent {
  final String digit;

  const EnterVaultPinDigit(this.digit);

  @override
  List<Object?> get props => <Object?>[digit];
}

final class BackspaceVaultPin extends VaultEvent {
  const BackspaceVaultPin();
}

final class ClearVaultPin extends VaultEvent {
  const ClearVaultPin();
}

final class LoadHiddenNotes extends VaultEvent {
  const LoadHiddenNotes();
}

final class AttemptVaultUnlock extends VaultEvent {
  final String pin;

  const AttemptVaultUnlock({required this.pin});

  @override
  List<Object?> get props => <Object?>[pin];
}

final class LockVault extends VaultEvent {
  const LockVault();
}

final class SearchVaultNotes extends VaultEvent {
  final String query;

  const SearchVaultNotes(this.query);

  @override
  List<Object?> get props => <Object?>[query];
}

final class ToggleVaultNoteSelection extends VaultEvent {
  final String noteId;

  const ToggleVaultNoteSelection(this.noteId);

  @override
  List<Object?> get props => <Object?>[noteId];
}

final class ClearVaultSelection extends VaultEvent {
  const ClearVaultSelection();
}

final class SelectAllVaultNotes extends VaultEvent {
  const SelectAllVaultNotes();
}

final class DeleteVaultNotes extends VaultEvent {
  final List<String> ids;

  const DeleteVaultNotes(this.ids);

  @override
  List<Object?> get props => <Object?>[ids];
}

final class TogglePinVaultNotes extends VaultEvent {
  final List<String> ids;
  final bool isPinned;

  const TogglePinVaultNotes({required this.ids, required this.isPinned});

  @override
  List<Object?> get props => <Object?>[ids, isPinned];
}

final class UnhideVaultNotes extends VaultEvent {
  final List<String> ids;

  const UnhideVaultNotes(this.ids);

  @override
  List<Object?> get props => <Object?>[ids];
}

final class _VaultLockoutTick extends VaultEvent {
  const _VaultLockoutTick();
}

final class _InitializeVaultSession extends VaultEvent {
  const _InitializeVaultSession();
}
