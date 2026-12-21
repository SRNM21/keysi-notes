import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';

class DecryptBackupPinState extends Equatable {
  final String enteredPin;
  final String? errorMessage;
  final int shakeSequence;
  final bool isBusy;
  final BackupRestoreSummary? restoredSummary;

  const DecryptBackupPinState({
    this.enteredPin = '',
    this.errorMessage,
    this.shakeSequence = 0,
    this.isBusy = false,
    this.restoredSummary,
  });

  bool get isKeypadEnabled => !isBusy && restoredSummary == null;

  DecryptBackupPinState copyWith({
    String? enteredPin,
    String? Function()? errorMessage,
    int? shakeSequence,
    bool? isBusy,
    BackupRestoreSummary? Function()? restoredSummary,
  }) {
    return DecryptBackupPinState(
      enteredPin: enteredPin ?? this.enteredPin,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      shakeSequence: shakeSequence ?? this.shakeSequence,
      isBusy: isBusy ?? this.isBusy,
      restoredSummary: restoredSummary != null
          ? restoredSummary()
          : this.restoredSummary,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    enteredPin,
    errorMessage,
    shakeSequence,
    isBusy,
    restoredSummary,
  ];
}

class DecryptBackupPinCubit extends Cubit<DecryptBackupPinState> {
  final BackupService _backupService;
  final Uint8List _backupBytes;

  DecryptBackupPinCubit({
    required BackupService backupService,
    required Uint8List backupBytes,
  }) : _backupService = backupService,
       _backupBytes = backupBytes,
       super(const DecryptBackupPinState());

  Future<void> enterDigit(String digit) async {
    if (!state.isKeypadEnabled) return;
    if (state.enteredPin.length >= SecurityConfig.pinLength) return;

    final String nextPin = state.enteredPin + digit;
    if (nextPin.length < SecurityConfig.pinLength) {
      emit(state.copyWith(enteredPin: nextPin, errorMessage: () => null));
      return;
    }

    emit(
      state.copyWith(
        enteredPin: nextPin,
        isBusy: true,
        errorMessage: () => null,
      ),
    );

    try {
      final BackupRestoreSummary summary = await _backupService.restoreBackup(
        bytes: _backupBytes,
        pin: nextPin,
      );
      if (isClosed) return;
      emit(state.copyWith(isBusy: false, restoredSummary: () => summary));
    } on BackupException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          enteredPin: '',
          isBusy: false,
          errorMessage: () => error.message,
          shakeSequence: state.shakeSequence + 1,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          enteredPin: '',
          isBusy: false,
          errorMessage: () => AppStrings.backupRestoreErrorMessage,
          shakeSequence: state.shakeSequence + 1,
        ),
      );
    }
  }

  void backspace() {
    if (!state.isKeypadEnabled || state.enteredPin.isEmpty) return;

    emit(
      state.copyWith(
        enteredPin: state.enteredPin.substring(0, state.enteredPin.length - 1),
        errorMessage: () => null,
      ),
    );
  }

  void clear() {
    if (!state.isKeypadEnabled) return;

    emit(state.copyWith(enteredPin: '', errorMessage: () => null));
  }
}
