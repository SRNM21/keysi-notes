import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/features/vault/domain/entities/vault_attempt_record.dart';

sealed class PinVerificationOutcome {
  const PinVerificationOutcome();
}

final class PinVerificationSuccess extends PinVerificationOutcome {
  const PinVerificationSuccess();
}

final class PinVerificationInvalid extends PinVerificationOutcome {
  final String message;
  final int attemptsRemaining;

  const PinVerificationInvalid(this.message, {required this.attemptsRemaining});
}

final class PinVerificationLockedOut extends PinVerificationOutcome {
  final int secondsRemaining;
  final bool shouldShake;

  const PinVerificationLockedOut({
    required this.secondsRemaining,
    this.shouldShake = false,
  });
}

final class PinVerificationFailure extends PinVerificationOutcome {
  final String message;
  final int attemptsRemaining;

  const PinVerificationFailure(this.message, {required this.attemptsRemaining});
}

class VaultPinLockStatus {
  final bool isLockedOut;
  final int lockoutSecondsRemaining;
  final String? idleMessage;

  const VaultPinLockStatus({
    required this.isLockedOut,
    required this.lockoutSecondsRemaining,
    required this.idleMessage,
  });
}

class VaultPinVerifier {
  final AppSettingRepository _appSettingRepository;
  final DateTime Function() _clock;

  int _failedAttempts = 0;
  DateTime? _windowStartedAt;
  DateTime? _lockoutEndsAt;

  VaultPinVerifier({
    required AppSettingRepository appSettingRepository,
    DateTime Function()? clock,
  }) : _appSettingRepository = appSettingRepository,
       _clock = clock ?? DateTime.now;

  bool get isLockedOut {
    final DateTime? endsAt = _lockoutEndsAt;
    return endsAt != null && _clock().isBefore(endsAt);
  }

  int get lockoutSecondsRemaining {
    final DateTime? endsAt = _lockoutEndsAt;
    if (endsAt == null) return 0;

    return (endsAt.difference(_clock()).inMilliseconds /
            Duration.millisecondsPerSecond)
        .ceil()
        .clamp(0, SecurityConfig.pinLockoutDurationSeconds);
  }

  int get remainingAttempts => (SecurityConfig.maxPinAttempts - _failedAttempts)
      .clamp(0, SecurityConfig.maxPinAttempts);

  String? get idleMessage {
    if (_failedAttempts <= 0) {
      return null;
    }

    final int remaining = (SecurityConfig.maxPinAttempts - _failedAttempts)
        .clamp(1, SecurityConfig.maxPinAttempts);
    return AppStrings.attemptsRemainingOnlyMessage(remaining);
  }

  Future<VaultPinLockStatus> loadStatus() async {
    await _appSettingRepository.warmCache();
    final VaultAttemptRecord stored = await _appSettingRepository
        .getVaultAttemptRecord();
    final VaultAttemptRecord normalized = stored.normalize(_clock());

    if (normalized != stored) {
      await _appSettingRepository.saveVaultAttemptRecord(normalized);
    }

    _failedAttempts = normalized.failedAttempts;
    _windowStartedAt = normalized.windowStartedAt;
    _lockoutEndsAt = normalized.lockoutEndsAt;

    return VaultPinLockStatus(
      isLockedOut: isLockedOut,
      lockoutSecondsRemaining: lockoutSecondsRemaining,
      idleMessage: isLockedOut ? null : idleMessage,
    );
  }

  Future<void> refreshExpiredWindow() async {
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

  Future<bool> clearIfLockoutExpired() async {
    if (isLockedOut) {
      return false;
    }

    _failedAttempts = 0;
    _windowStartedAt = null;
    _lockoutEndsAt = null;
    await _appSettingRepository.clearVaultAttemptRecord();
    return true;
  }

  Future<PinVerificationOutcome> verify(String pin) async {
    await refreshExpiredWindow();

    if (isLockedOut) {
      return PinVerificationLockedOut(
        secondsRemaining: lockoutSecondsRemaining,
      );
    }

    try {
      final bool isValid = await _appSettingRepository.verifyPin(pin);
      if (isValid) {
        _failedAttempts = 0;
        _windowStartedAt = null;
        _lockoutEndsAt = null;
        await _appSettingRepository.clearVaultAttemptRecord();
        return const PinVerificationSuccess();
      }

      final DateTime now = _clock();
      _windowStartedAt ??= now;
      _failedAttempts++;

      if (_failedAttempts >= SecurityConfig.maxPinAttempts) {
        _lockoutEndsAt = now.add(
          const Duration(seconds: SecurityConfig.pinLockoutDurationSeconds),
        );
        await _persist();
        return PinVerificationLockedOut(
          secondsRemaining: lockoutSecondsRemaining,
          shouldShake: true,
        );
      }

      await _persist();
      final int remaining = SecurityConfig.maxPinAttempts - _failedAttempts;
      return PinVerificationInvalid(
        AppStrings.attemptsRemainingMessage(remaining),
        attemptsRemaining: remaining,
      );
    } catch (_) {
      return PinVerificationFailure(
        AppStrings.verifyPinErrorMessage,
        attemptsRemaining: remainingAttempts,
      );
    }
  }

  Future<void> _persist() {
    return _appSettingRepository.saveVaultAttemptRecord(
      VaultAttemptRecord(
        failedAttempts: _failedAttempts,
        windowStartedAt: _windowStartedAt,
        lockoutEndsAt: _lockoutEndsAt,
      ),
    );
  }
}
