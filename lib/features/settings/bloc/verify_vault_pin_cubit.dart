import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/features/shared/utils/vault_pin_verifier.dart';

class VerifyVaultPinState extends Equatable {
  final String enteredPin;
  final String? message;
  final int shakeSequence;
  final bool isBusy;
  final bool isLockedOut;
  final int lockoutSecondsRemaining;
  final String? verifiedPin;

  const VerifyVaultPinState({
    this.enteredPin = '',
    this.message,
    this.shakeSequence = 0,
    this.isBusy = false,
    this.isLockedOut = false,
    this.lockoutSecondsRemaining = 0,
    this.verifiedPin,
  });

  bool get isKeypadEnabled => !isBusy && !isLockedOut && verifiedPin == null;

  String? get displayMessage {
    if (isLockedOut) {
      return AppStrings.timeoutRemainingMessage(
        AppStrings.timeoutMessage,
        lockoutSecondsRemaining,
      );
    }

    return message;
  }

  VerifyVaultPinState copyWith({
    String? enteredPin,
    String? Function()? message,
    int? shakeSequence,
    bool? isBusy,
    bool? isLockedOut,
    int? lockoutSecondsRemaining,
    String? Function()? verifiedPin,
  }) {
    return VerifyVaultPinState(
      enteredPin: enteredPin ?? this.enteredPin,
      message: message != null ? message() : this.message,
      shakeSequence: shakeSequence ?? this.shakeSequence,
      isBusy: isBusy ?? this.isBusy,
      isLockedOut: isLockedOut ?? this.isLockedOut,
      lockoutSecondsRemaining:
          lockoutSecondsRemaining ?? this.lockoutSecondsRemaining,
      verifiedPin: verifiedPin != null ? verifiedPin() : this.verifiedPin,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    enteredPin,
    message,
    shakeSequence,
    isBusy,
    isLockedOut,
    lockoutSecondsRemaining,
    verifiedPin,
  ];
}

class VerifyVaultPinCubit extends Cubit<VerifyVaultPinState> {
  final VaultPinVerifier _pinVerifier;
  final Completer<void> _initCompleter = Completer<void>();
  Timer? _lockoutTimer;

  VerifyVaultPinCubit({
    required AppSettingRepository appSettingRepository,
    DateTime Function()? clock,
  }) : _pinVerifier = VaultPinVerifier(
         appSettingRepository: appSettingRepository,
         clock: clock,
       ),
       super(const VerifyVaultPinState()) {
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    try {
      final VaultPinLockStatus status = await _pinVerifier.loadStatus();
      if (isClosed) return;

      if (status.isLockedOut) {
        _startLockoutTimer();
        emit(
          state.copyWith(
            isLockedOut: true,
            lockoutSecondsRemaining: status.lockoutSecondsRemaining,
          ),
        );
      } else if (status.idleMessage != null) {
        emit(state.copyWith(message: () => status.idleMessage));
      }
    } finally {
      if (!_initCompleter.isCompleted) {
        _initCompleter.complete();
      }
    }
  }

  Future<void> enterDigit(String digit) async {
    await _initCompleter.future;
    if (isClosed || !state.isKeypadEnabled) return;
    if (state.enteredPin.length >= SecurityConfig.pinLength) return;

    final String nextPin = state.enteredPin + digit;
    if (nextPin.length < SecurityConfig.pinLength) {
      emit(state.copyWith(enteredPin: nextPin, message: () => null));
      return;
    }

    emit(
      state.copyWith(enteredPin: nextPin, isBusy: true, message: () => null),
    );

    final PinVerificationOutcome outcome = await _pinVerifier.verify(nextPin);
    if (isClosed) return;

    switch (outcome) {
      case PinVerificationSuccess():
        _cancelLockoutTimer();
        emit(state.copyWith(isBusy: false, verifiedPin: () => nextPin));
      case PinVerificationInvalid(:final String message):
        emit(
          state.copyWith(
            enteredPin: '',
            isBusy: false,
            message: () => message,
            shakeSequence: state.shakeSequence + 1,
          ),
        );
      case PinVerificationLockedOut(
        :final int secondsRemaining,
        :final bool shouldShake,
      ):
        _startLockoutTimer();
        emit(
          state.copyWith(
            enteredPin: '',
            isBusy: false,
            isLockedOut: true,
            lockoutSecondsRemaining: secondsRemaining,
            message: () => null,
            shakeSequence: shouldShake
                ? state.shakeSequence + 1
                : state.shakeSequence,
          ),
        );
      case PinVerificationFailure(:final String message):
        emit(
          state.copyWith(
            enteredPin: '',
            isBusy: false,
            message: () => message,
            shakeSequence: state.shakeSequence + 1,
          ),
        );
    }
  }

  void backspace() {
    if (!state.isKeypadEnabled || state.enteredPin.isEmpty) return;

    final String shortened = state.enteredPin.substring(
      0,
      state.enteredPin.length - 1,
    );
    emit(
      state.copyWith(
        enteredPin: shortened,
        message: () => shortened.isEmpty ? _pinVerifier.idleMessage : null,
      ),
    );
  }

  void clear() {
    if (!state.isKeypadEnabled) return;

    emit(
      state.copyWith(enteredPin: '', message: () => _pinVerifier.idleMessage),
    );
  }

  void _startLockoutTimer() {
    _cancelLockoutTimer();
    _lockoutTimer = Timer.periodic(
      AppDimensions.oneSecondDuration,
      (_) => unawaited(_onLockoutTick()),
    );
  }

  Future<void> _onLockoutTick() async {
    if (isClosed) return;

    final bool cleared = await _pinVerifier.clearIfLockoutExpired();
    if (isClosed) return;

    if (cleared) {
      _cancelLockoutTimer();
      emit(
        state.copyWith(
          isLockedOut: false,
          lockoutSecondsRemaining: 0,
          message: () => null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isLockedOut: true,
        lockoutSecondsRemaining: _pinVerifier.lockoutSecondsRemaining,
      ),
    );
  }

  void _cancelLockoutTimer() {
    _lockoutTimer?.cancel();
    _lockoutTimer = null;
  }

  @override
  Future<void> close() {
    _cancelLockoutTimer();
    if (!_initCompleter.isCompleted) {
      _initCompleter.complete();
    }
    return super.close();
  }
}
