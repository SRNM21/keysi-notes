import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/delete_notes.dart';
import 'package:keysi_notes/features/notes/domain/usecases/get_private_notes.dart';
import 'package:keysi_notes/features/notes/domain/usecases/pin_notes.dart';
import 'package:keysi_notes/features/notes/domain/usecases/unhide_notes.dart';
import 'package:keysi_notes/features/shared/utils/note_utils.dart';
import 'package:keysi_notes/features/shared/utils/selection_utils.dart';
import 'package:keysi_notes/features/shared/utils/vault_pin_verifier.dart';

part 'vault_event.dart';
part 'vault_state.dart';

class VaultBloc extends Bloc<VaultEvent, VaultState> {
  VaultBloc({
    required AppSettingRepository appSettingRepository,
    required NoteRepository noteRepository,
    DateTime Function()? clock,
  }) : _pinVerifier = VaultPinVerifier(
         appSettingRepository: appSettingRepository,
         clock: clock,
       ),
       _getPrivateNotes = GetPrivateNotes(noteRepository),
       _deleteNotes = DeleteNotes(noteRepository),
       _pinNotes = PinNotes(noteRepository),
       _unhideNotes = UnhideNotes(noteRepository),
       super(const VaultInitial()) {
    on<EnterVaultPinDigit>(_onEnterPinDigit);
    on<BackspaceVaultPin>(_onBackspacePin);
    on<ClearVaultPin>(_onClearPin);
    on<AttemptVaultUnlock>(_onAttemptVaultUnlock);
    on<LoadHiddenNotes>(_onLoadHiddenNotes);
    on<LockVault>(_onLockVault);
    on<SearchVaultNotes>(_onSearchVaultNotes);
    on<ToggleVaultNoteSelection>(_onToggleSelection);
    on<ClearVaultSelection>(_onClearSelection);
    on<SelectAllVaultNotes>(_onSelectAll);
    on<DeleteVaultNotes>(_onDeleteNotes);
    on<TogglePinVaultNotes>(_onTogglePinNotes);
    on<UnhideVaultNotes>(_onUnhideNotes);
    on<_VaultLockoutTick>(_onLockoutTick);
    on<_InitializeVaultSession>(_onInitializeSession);

    add(const _InitializeVaultSession());
  }

  static const int maxAttempts = SecurityConfig.maxPinAttempts;

  final VaultPinVerifier _pinVerifier;
  final GetPrivateNotes _getPrivateNotes;
  final DeleteNotes _deleteNotes;
  final PinNotes _pinNotes;
  final UnhideNotes _unhideNotes;

  String _enteredPin = '';
  int _errorSequence = 0;
  int _publicSyncVersion = 0;
  bool _isUnlocked = false;
  bool _isVerifying = false;

  Timer? _lockoutTimer;
  final Completer<void> _sessionInitCompleter = Completer<void>();

  Future<void> _onInitializeSession(
    _InitializeVaultSession event,
    Emitter<VaultState> emit,
  ) async {
    try {
      final VaultPinLockStatus status = await _pinVerifier.loadStatus();

      if (isClosed || emit.isDone || _isUnlocked) return;

      if (status.isLockedOut) {
        _startLockoutTimer();
        emit(_currentTimeoutState());
        return;
      }

      if (status.idleMessage != null) {
        emit(VaultLocked(enteredPin: _enteredPin, message: status.idleMessage));
        return;
      }

      if (state is VaultInitial) {
        emit(VaultLocked(enteredPin: _enteredPin));
      }
    } catch (_) {
      if (!isClosed && !emit.isDone && state is VaultInitial) {
        emit(const VaultLocked());
      }
    } finally {
      if (!_sessionInitCompleter.isCompleted) {
        _sessionInitCompleter.complete();
      }
    }
  }

  Future<void> _ensureSessionInitialized() => _sessionInitCompleter.future;

  Future<void> _onEnterPinDigit(
    EnterVaultPinDigit event,
    Emitter<VaultState> emit,
  ) async {
    await _ensureSessionInitialized();
    await _pinVerifier.refreshExpiredWindow();

    if (_pinVerifier.isLockedOut || _isVerifying || _isUnlocked) {
      return;
    }

    if (_enteredPin.length >= SecurityConfig.pinLength) {
      return;
    }

    _enteredPin += event.digit;

    if (_enteredPin.length < SecurityConfig.pinLength) {
      emit(VaultLocked(enteredPin: _enteredPin));
      return;
    }

    final String completedPin = _enteredPin;
    await _verifyPin(completedPin, emit);
  }

  void _onBackspacePin(BackspaceVaultPin event, Emitter<VaultState> emit) {
    if (_pinVerifier.isLockedOut ||
        _isVerifying ||
        _isUnlocked ||
        _enteredPin.isEmpty) {
      return;
    }

    _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    emit(
      VaultLocked(
        enteredPin: _enteredPin,
        message: _enteredPin.isEmpty ? _pinVerifier.idleMessage : null,
      ),
    );
  }

  void _onClearPin(ClearVaultPin event, Emitter<VaultState> emit) {
    if (_pinVerifier.isLockedOut || _isVerifying || _isUnlocked) {
      return;
    }

    _enteredPin = '';
    emit(VaultLocked(message: _pinVerifier.idleMessage));
  }

  Future<void> _onAttemptVaultUnlock(
    AttemptVaultUnlock event,
    Emitter<VaultState> emit,
  ) => _verifyPin(event.pin, emit);

  Future<void> _verifyPin(String pin, Emitter<VaultState> emit) async {
    await _ensureSessionInitialized();
    await _pinVerifier.refreshExpiredWindow();

    if (_pinVerifier.isLockedOut || _isVerifying) {
      if (_pinVerifier.isLockedOut) {
        emit(_currentTimeoutState());
      }
      return;
    }

    if (_isUnlocked) {
      await _loadHiddenNotes(emit);
      return;
    }

    _isVerifying = true;
    emit(VaultUnlockAttempt(enteredPin: pin));

    try {
      final PinVerificationOutcome outcome = await _pinVerifier.verify(pin);
      if (isClosed || emit.isDone) return;

      switch (outcome) {
        case PinVerificationSuccess():
          _lockoutTimer?.cancel();
          _lockoutTimer = null;
          _enteredPin = '';
          _isUnlocked = true;

          final List<Note> notes = NoteUtils.sort(await _getPrivateNotes());
          if (isClosed || emit.isDone) return;

          emit(
            VaultUnlocked(notes: notes, publicSyncVersion: _publicSyncVersion),
          );
        case PinVerificationLockedOut(
          :final int secondsRemaining,
          :final bool shouldShake,
        ):
          _enteredPin = '';
          _startLockoutTimer();
          emit(
            VaultTimeout(
              secondsRemaining: secondsRemaining,
              message: AppStrings.timeoutMessage,
              shouldShake: shouldShake,
            ),
          );
        case PinVerificationInvalid(
          :final String message,
          :final int attemptsRemaining,
        ):
          _enteredPin = '';
          _errorSequence++;
          emit(
            VaultError(
              message: message,
              attemptsRemaining: attemptsRemaining,
              errorSequence: _errorSequence,
            ),
          );
        case PinVerificationFailure(
          :final String message,
          :final int attemptsRemaining,
        ):
          _enteredPin = '';
          _errorSequence++;
          emit(
            VaultError(
              message: message,
              attemptsRemaining: attemptsRemaining,
              errorSequence: _errorSequence,
            ),
          );
      }
    } catch (_) {
      _enteredPin = '';
      if (isClosed || emit.isDone) return;

      _errorSequence++;
      emit(
        VaultError(
          message: AppStrings.verifyPinErrorMessage,
          attemptsRemaining: _pinVerifier.remainingAttempts,
          errorSequence: _errorSequence,
        ),
      );
    } finally {
      _isVerifying = false;
    }
  }

  Future<void> _onLoadHiddenNotes(
    LoadHiddenNotes event,
    Emitter<VaultState> emit,
  ) async {
    if (!_isUnlocked) {
      emit(VaultLocked(message: _pinVerifier.idleMessage));
      return;
    }

    await _loadHiddenNotes(emit);
  }

  Future<void> _loadHiddenNotes(
    Emitter<VaultState> emit, {
    bool clearSelection = false,
  }) async {
    final bool wasUnlocked = state is VaultUnlocked;
    final String previousQuery = wasUnlocked
        ? (state as VaultUnlocked).searchQuery
        : '';
    final Set<String> previousSelection = clearSelection
        ? const <String>{}
        : (wasUnlocked
              ? (state as VaultUnlocked).selectedIds
              : const <String>{});

    if (!wasUnlocked) {
      emit(const VaultLoading());
    }

    try {
      final List<Note> notes = NoteUtils.sort(await _getPrivateNotes());

      if (isClosed || emit.isDone) return;

      final Set<String> validIds = notes.map((Note note) => note.id).toSet();
      final Set<String> retainedSelection = previousSelection
          .where(validIds.contains)
          .toSet();

      emit(
        VaultUnlocked(
          notes: notes,
          searchQuery: previousQuery,
          selectedIds: retainedSelection,
          publicSyncVersion: _publicSyncVersion,
        ),
      );
    } catch (_) {
      if (isClosed || emit.isDone) return;

      _errorSequence++;
      emit(
        VaultError(
          message: AppStrings.loadHiddenNotesErrorMessage,
          attemptsRemaining: maxAttempts,
          errorSequence: _errorSequence,
        ),
      );
    }
  }

  void _onSearchVaultNotes(SearchVaultNotes event, Emitter<VaultState> emit) {
    if (state is! VaultUnlocked) return;

    final VaultUnlocked current = state as VaultUnlocked;
    final String normalizedQuery = event.query.trim();
    if (current.searchQuery == normalizedQuery) return;

    emit(current.copyWith(searchQuery: normalizedQuery));
  }

  void _onToggleSelection(
    ToggleVaultNoteSelection event,
    Emitter<VaultState> emit,
  ) {
    if (state is! VaultUnlocked) return;

    final VaultUnlocked current = state as VaultUnlocked;
    emit(
      current.copyWith(
        selectedIds: SelectionUtils.toggleItem(
          current.selectedIds,
          event.noteId,
        ),
      ),
    );
  }

  void _onClearSelection(ClearVaultSelection event, Emitter<VaultState> emit) {
    if (state is! VaultUnlocked) return;

    final VaultUnlocked current = state as VaultUnlocked;
    emit(current.copyWith(selectedIds: const <String>{}));
  }

  void _onSelectAll(SelectAllVaultNotes event, Emitter<VaultState> emit) {
    if (state is! VaultUnlocked) return;

    final VaultUnlocked current = state as VaultUnlocked;
    final Set<String> filteredIds = current.filteredNotes
        .map((Note note) => note.id)
        .toSet();

    emit(
      current.copyWith(
        selectedIds: SelectionUtils.toggleAll(current.selectedIds, filteredIds),
      ),
    );
  }

  Future<void> _onDeleteNotes(
    DeleteVaultNotes event,
    Emitter<VaultState> emit,
  ) => _runMutation(() => _deleteNotes(event.ids), emit);

  Future<void> _onTogglePinNotes(
    TogglePinVaultNotes event,
    Emitter<VaultState> emit,
  ) => _runMutation(() => _pinNotes(event.ids, event.isPinned), emit);

  Future<void> _onUnhideNotes(
    UnhideVaultNotes event,
    Emitter<VaultState> emit,
  ) => _runMutation(
    () => _unhideNotes(event.ids),
    emit,
    affectsPublicNotes: true,
  );

  Future<void> _runMutation(
    Future<void> Function() action,
    Emitter<VaultState> emit, {
    bool affectsPublicNotes = false,
  }) async {
    if (!_isUnlocked) return;

    await action();
    if (affectsPublicNotes) {
      _publicSyncVersion++;
    }
    if (isClosed || emit.isDone) return;

    await _loadHiddenNotes(emit, clearSelection: true);
  }

  void _onLockVault(LockVault event, Emitter<VaultState> emit) {
    _lockoutTimer?.cancel();
    _lockoutTimer = null;

    _enteredPin = '';
    _isUnlocked = false;
    _isVerifying = false;

    if (_pinVerifier.isLockedOut) {
      _startLockoutTimer();
      emit(_currentTimeoutState());
      return;
    }

    emit(VaultLocked(message: _pinVerifier.idleMessage));
  }

  void _startLockoutTimer() {
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(
      AppDimensions.oneSecondDuration,
      (_) => add(const _VaultLockoutTick()),
    );
  }

  VaultTimeout _currentTimeoutState({bool shouldShake = false}) {
    return VaultTimeout(
      secondsRemaining: _pinVerifier.lockoutSecondsRemaining,
      message: AppStrings.timeoutMessage,
      shouldShake: shouldShake,
    );
  }

  Future<void> _onLockoutTick(
    _VaultLockoutTick event,
    Emitter<VaultState> emit,
  ) async {
    final bool cleared = await _pinVerifier.clearIfLockoutExpired();
    if (isClosed || emit.isDone) return;

    if (cleared) {
      _lockoutTimer?.cancel();
      _lockoutTimer = null;
      emit(const VaultLocked());
      return;
    }

    emit(_currentTimeoutState());
  }

  @override
  Future<void> close() {
    _lockoutTimer?.cancel();
    _lockoutTimer = null;
    if (!_sessionInitCompleter.isCompleted) {
      _sessionInitCompleter.complete();
    }
    return super.close();
  }
}
