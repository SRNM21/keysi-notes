import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/features/shared/utils/vault_pin_verifier.dart';

enum ChangePinStep { verifyCurrent, enterNew, confirmNew }

class ChangePinState extends Equatable {
  final ChangePinStep step;
  final String enteredPin;
  final String? message;
  final int shakeSequence;
  final bool isBusy;
  final bool isLockedOut;
  final int lockoutSecondsRemaining;
  final bool isCompleted;

  const ChangePinState({
    this.step = ChangePinStep.verifyCurrent,
    this.enteredPin = '',
    this.message,
    this.shakeSequence = 0,
    this.isBusy = false,
    this.isLockedOut = false,
    this.lockoutSecondsRemaining = 0,
    this.isCompleted = false,
  });

  bool get isKeypadEnabled => !isBusy && !isLockedOut && !isCompleted;

  bool get canStartOver => step == ChangePinStep.confirmNew && !isBusy;

  String get title => switch (step) {
    ChangePinStep.verifyCurrent => AppStrings.enterCurrentPinTitle,
    ChangePinStep.enterNew => AppStrings.enterNewPinTitle,
    ChangePinStep.confirmNew => AppStrings.confirmNewPinTitle,
  };

  String get subtitle => switch (step) {
    ChangePinStep.verifyCurrent => AppStrings.enterCurrentPinSubtitle,
    ChangePinStep.enterNew => AppStrings.enterNewPinSubtitle,
    ChangePinStep.confirmNew => AppStrings.confirmNewPinSubtitle,
  };

  String? get displayMessage {
    if (isLockedOut) {
      return AppStrings.timeoutRemainingMessage(
        AppStrings.timeoutMessage,
        lockoutSecondsRemaining,
      );
    }

    return message;
  }

  ChangePinState copyWith({
    ChangePinStep? step,
    String? enteredPin,
    String? Function()? message,
    int? shakeSequence,
    bool? isBusy,
    bool? isLockedOut,
    int? lockoutSecondsRemaining,
    bool? isCompleted,
  }) {
    return ChangePinState(
      step: step ?? this.step,
      enteredPin: enteredPin ?? this.enteredPin,
      message: message != null ? message() : this.message,
      shakeSequence: shakeSequence ?? this.shakeSequence,
      isBusy: isBusy ?? this.isBusy,
      isLockedOut: isLockedOut ?? this.isLockedOut,
      lockoutSecondsRemaining:
          lockoutSecondsRemaining ?? this.lockoutSecondsRemaining,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    step,
    enteredPin,
    message,
    shakeSequence,
    isBusy,
    isLockedOut,
    lockoutSecondsRemaining,
    isCompleted,
  ];
}

class ChangePinCubit extends Cubit<ChangePinState> {
  final AppSettingRepository _appSettingRepository;
  final VaultPinVerifier _pinVerifier;
  final Completer<void> _initCompleter = Completer<void>();

  String? _verifiedCurrentPin;
  String? _pendingNewPin;
  Timer? _lockoutTimer;

  ChangePinCubit({
    required AppSettingRepository appSettingRepository,
    DateTime Function()? clock,
  }) : _appSettingRepository = appSettingRepository,
       _pinVerifier = VaultPinVerifier(
         appSettingRepository: appSettingRepository,
         clock: clock,
       ),
       super(const ChangePinState()) {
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

    switch (state.step) {
      case ChangePinStep.verifyCurrent:
        await _verifyCurrentPin(nextPin);
      case ChangePinStep.enterNew:
        _acceptNewPin(nextPin);
      case ChangePinStep.confirmNew:
        await _confirmAndSaveNewPin(nextPin);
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
        message: () =>
            shortened.isEmpty && state.step == ChangePinStep.verifyCurrent
            ? _pinVerifier.idleMessage
            : null,
      ),
    );
  }

  void clear() {
    if (!state.isKeypadEnabled) return;

    emit(
      state.copyWith(
        enteredPin: '',
        message: () => state.step == ChangePinStep.verifyCurrent
            ? _pinVerifier.idleMessage
            : null,
      ),
    );
  }

  void restartNewPin() {
    if (!state.canStartOver) return;

    _pendingNewPin = null;
    emit(
      state.copyWith(
        step: ChangePinStep.enterNew,
        enteredPin: '',
        message: () => null,
      ),
    );
  }

  Future<void> _verifyCurrentPin(String pin) async {
    emit(state.copyWith(enteredPin: pin, isBusy: true, message: () => null));

    final PinVerificationOutcome outcome = await _pinVerifier.verify(pin);
    if (isClosed) return;

    switch (outcome) {
      case PinVerificationSuccess():
        _cancelLockoutTimer();
        _verifiedCurrentPin = pin;
        emit(
          state.copyWith(
            step: ChangePinStep.enterNew,
            enteredPin: '',
            isBusy: false,
            isLockedOut: false,
            lockoutSecondsRemaining: 0,
            message: () => null,
          ),
        );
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

  void _acceptNewPin(String pin) {
    if (pin == _verifiedCurrentPin) {
      emit(
        state.copyWith(
          enteredPin: '',
          message: () => AppStrings.pinSameAsCurrentError,
          shakeSequence: state.shakeSequence + 1,
        ),
      );
      return;
    }

    _pendingNewPin = pin;
    emit(
      state.copyWith(
        step: ChangePinStep.confirmNew,
        enteredPin: '',
        message: () => null,
      ),
    );
  }

  Future<void> _confirmAndSaveNewPin(String pin) async {
    if (pin != _pendingNewPin) {
      emit(
        state.copyWith(
          enteredPin: '',
          message: () => AppStrings.pinMismatchError,
          shakeSequence: state.shakeSequence + 1,
        ),
      );
      return;
    }

    emit(state.copyWith(enteredPin: pin, isBusy: true, message: () => null));

    try {
      await _appSettingRepository.setPin(pin);
      if (isClosed) return;
      emit(state.copyWith(isBusy: false, isCompleted: true));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          enteredPin: '',
          isBusy: false,
          message: () => AppStrings.pinUpdateErrorMessage,
          shakeSequence: state.shakeSequence + 1,
        ),
      );
    }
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
