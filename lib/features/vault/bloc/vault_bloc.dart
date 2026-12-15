import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/delete_notes.dart';
import 'package:keysi_notes/features/notes/domain/usecases/get_private_notes.dart';
import 'package:keysi_notes/features/notes/domain/usecases/pin_notes.dart';
import 'package:keysi_notes/features/notes/domain/usecases/unhide_notes.dart';
import 'package:keysi_notes/features/shared/utils/note_utils.dart';
import 'package:keysi_notes/features/shared/utils/selection_utils.dart';
import 'package:keysi_notes/features/vault/domain/entities/vault_attempt_record.dart';

part 'vault_event.dart';
part 'vault_state.dart';

class VaultBloc extends Bloc<VaultEvent, VaultState> {
  VaultBloc({
    required AppSettingRepository appSettingRepository,
    required NoteRepository noteRepository,
    DateTime Function()? clock,
  }) : _appSettingRepository = appSettingRepository,
       _getPrivateNotes = GetPrivateNotes(noteRepository),
       _deleteNotes = DeleteNotes(noteRepository),
       _pinNotes = PinNotes(noteRepository),
       _unhideNotes = UnhideNotes(noteRepository),
       _clock = clock ?? DateTime.now,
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

  static const int maxAttempts = Config.maxPinAttempts;
  static const int lockoutDurationSeconds = Config.pinLockoutDurationSeconds;

  final AppSettingRepository _appSettingRepository;
  final GetPrivateNotes _getPrivateNotes;
  final DeleteNotes _deleteNotes;
  final PinNotes _pinNotes;
  final UnhideNotes _unhideNotes;
  final DateTime Function() _clock;

  String _enteredPin = '';
  int _failedAttempts = 0;
  int _errorSequence = 0;
  int _publicSyncVersion = 0;
  bool _isUnlocked = false;
  bool _isVerifying = false;

  DateTime? _windowStartedAt;
  DateTime? _lockoutEndsAt;
  Timer? _lockoutTimer;
  final Completer<void> _sessionInitCompleter = Completer<void>();

  String? get _idleLockedMessage {
    if (_failedAttempts <= 0) {
      return null;
    }

    final int remaining = (maxAttempts - _failedAttempts).clamp(1, maxAttempts);
    return AppStrings.attemptsRemainingOnlyMessage(remaining);
  }

  Future<void> _onInitializeSession(
    _InitializeVaultSession event,
    Emitter<VaultState> emit,
  ) async {
    try {
      await _appSettingRepository.warmCache();
      final VaultAttemptRecord stored = await _appSettingRepository
          .getVaultAttemptRecord();
      final DateTime now = _clock();
      final VaultAttemptRecord normalized = stored.normalize(now);

      if (normalized != stored) {
        await _appSettingRepository.saveVaultAttemptRecord(normalized);
      }

      if (isClosed || emit.isDone || _isUnlocked) return;

      _failedAttempts = normalized.failedAttempts;
      _windowStartedAt = normalized.windowStartedAt;
      _lockoutEndsAt = normalized.lockoutEndsAt;

      if (_isLockedOut) {
        _startLockoutTimer();
        emit(_currentTimeoutState());
        return;
      }

      if (_failedAttempts > 0) {
        emit(VaultLocked(enteredPin: _enteredPin, message: _idleLockedMessage));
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
    await _refreshExpiredAttemptWindow();

    if (_isLockedOut || _isVerifying || _isUnlocked) {
      return;
    }

    if (_enteredPin.length >= Config.pinLength) {
      return;
    }

    _enteredPin += event.digit;

    if (_enteredPin.length < Config.pinLength) {
      emit(VaultLocked(enteredPin: _enteredPin));
      return;
    }

    final String completedPin = _enteredPin;
    await _verifyPin(completedPin, emit);
  }

  void _onBackspacePin(BackspaceVaultPin event, Emitter<VaultState> emit) {
    if (_isLockedOut || _isVerifying || _isUnlocked || _enteredPin.isEmpty) {
      return;
    }

    _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    emit(
      VaultLocked(
        enteredPin: _enteredPin,
        message: _enteredPin.isEmpty ? _idleLockedMessage : null,
      ),
    );
  }

  void _onClearPin(ClearVaultPin event, Emitter<VaultState> emit) {
    if (_isLockedOut || _isVerifying || _isUnlocked) {
      return;
    }

    _enteredPin = '';
    emit(VaultLocked(message: _idleLockedMessage));
  }

  Future<void> _onAttemptVaultUnlock(
    AttemptVaultUnlock event,
    Emitter<VaultState> emit,
  ) => _verifyPin(event.pin, emit);

  Future<void> _verifyPin(String pin, Emitter<VaultState> emit) async {
    await _ensureSessionInitialized();
    await _refreshExpiredAttemptWindow();

    if (_isLockedOut || _isVerifying) {
      if (_isLockedOut) {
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
      final bool isValid = await _appSettingRepository.verifyPin(pin);

      if (isValid) {
        await _resetAttemptsOnUnlock();

        if (isClosed || emit.isDone) return;

        final List<Note> notes = NoteUtils.sort(await _getPrivateNotes());

        if (isClosed || emit.isDone) return;

        emit(
          VaultUnlocked(notes: notes, publicSyncVersion: _publicSyncVersion),
        );
        return;
      }

      if (isClosed || emit.isDone) return;

      final DateTime now = _clock();
      _enteredPin = '';
      _windowStartedAt ??= now;
      _failedAttempts++;

      if (_failedAttempts >= maxAttempts) {
        _startLockout(now);
        await _persistAttemptRecord();
        if (isClosed || emit.isDone) return;

        emit(_currentTimeoutState(shouldShake: true));
        return;
      }

      await _persistAttemptRecord();
      if (isClosed || emit.isDone) return;

      final int remaining = maxAttempts - _failedAttempts;
      _errorSequence++;

      emit(
        VaultError(
          message: AppStrings.attemptsRemainingMessage(remaining),
          attemptsRemaining: remaining,
          errorSequence: _errorSequence,
        ),
      );
    } catch (_) {
      _enteredPin = '';
      if (isClosed || emit.isDone) return;

      _errorSequence++;
      emit(
        VaultError(
          message: AppStrings.verifyPinErrorMessage,
          attemptsRemaining: (maxAttempts - _failedAttempts).clamp(
            0,
            maxAttempts,
          ),
          errorSequence: _errorSequence,
        ),
      );
    } finally {
      _isVerifying = false;
    }
  }

  Future<void> _resetAttemptsOnUnlock() async {
    _lockoutTimer?.cancel();
    _lockoutTimer = null;
    _enteredPin = '';
    _failedAttempts = 0;
    _windowStartedAt = null;
    _lockoutEndsAt = null;
    _isUnlocked = true;
    await _appSettingRepository.clearVaultAttemptRecord();
  }

  Future<void> _onLoadHiddenNotes(
    LoadHiddenNotes event,
    Emitter<VaultState> emit,
  ) async {
    if (!_isUnlocked) {
      emit(VaultLocked(message: _idleLockedMessage));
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

    if (_isLockedOut) {
      _startLockoutTimer();
      emit(_currentTimeoutState());
      return;
    }

    emit(VaultLocked(message: _idleLockedMessage));
  }

  bool get _isLockedOut {
    final DateTime? endsAt = _lockoutEndsAt;
    return endsAt != null && _clock().isBefore(endsAt);
  }

  Future<void> _refreshExpiredAttemptWindow() async {
    final VaultAttemptRecord current = VaultAttemptRecord(
      failedAttempts: _failedAttempts,
      windowStartedAt: _windowStartedAt,
      lockoutEndsAt: _lockoutEndsAt,
    );
    final VaultAttemptRecord normalized = current.normalize(_clock());

    if (normalized == current) {
      return;
    }

    _failedAttempts = normalized.failedAttempts;
    _windowStartedAt = normalized.windowStartedAt;
    _lockoutEndsAt = normalized.lockoutEndsAt;
    await _appSettingRepository.saveVaultAttemptRecord(normalized);
  }

  Future<void> _persistAttemptRecord() {
    return _appSettingRepository.saveVaultAttemptRecord(
      VaultAttemptRecord(
        failedAttempts: _failedAttempts,
        windowStartedAt: _windowStartedAt,
        lockoutEndsAt: _lockoutEndsAt,
      ),
    );
  }

  void _startLockout(DateTime now) {
    _lockoutEndsAt = now.add(const Duration(seconds: lockoutDurationSeconds));
    _startLockoutTimer();
  }

  void _startLockoutTimer() {
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(
      AppDimensions.oneSecondDuration,
      (_) => add(const _VaultLockoutTick()),
    );
  }

  VaultTimeout _currentTimeoutState({bool shouldShake = false}) {
    final DateTime? endsAt = _lockoutEndsAt;

    final int remaining = endsAt == null
        ? 0
        : (endsAt.difference(_clock()).inMilliseconds /
                  Duration.millisecondsPerSecond)
              .ceil()
              .clamp(0, lockoutDurationSeconds);

    return VaultTimeout(
      secondsRemaining: remaining,
      message: AppStrings.timeoutMessage,
      shouldShake: shouldShake,
    );
  }

  Future<void> _onLockoutTick(
    _VaultLockoutTick event,
    Emitter<VaultState> emit,
  ) async {
    if (!_isLockedOut) {
      _lockoutTimer?.cancel();
      _lockoutTimer = null;
      _lockoutEndsAt = null;
      _windowStartedAt = null;
      _failedAttempts = 0;

      await _appSettingRepository.clearVaultAttemptRecord();
      if (isClosed || emit.isDone) return;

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
