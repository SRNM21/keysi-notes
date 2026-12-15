import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:keysi_notes/core/config/security_config.dart';

class VaultAttemptRecord extends Equatable {
  final int failedAttempts;
  final DateTime? windowStartedAt;
  final DateTime? lockoutEndsAt;

  const VaultAttemptRecord({
    this.failedAttempts = 0,
    this.windowStartedAt,
    this.lockoutEndsAt,
  });

  static const VaultAttemptRecord empty = VaultAttemptRecord();

  bool get isEmpty =>
      failedAttempts == 0 && windowStartedAt == null && lockoutEndsAt == null;

  bool isLockedOut(DateTime now) {
    final DateTime? endsAt = lockoutEndsAt;
    return endsAt != null && now.isBefore(endsAt);
  }

  bool isWindowExpired(DateTime now) {
    final DateTime? startedAt = windowStartedAt;
    if (startedAt == null) {
      return false;
    }

    final DateTime expiresAt = startedAt.add(
      const Duration(hours: SecurityConfig.pinAttemptResetHours),
    );
    return !now.isBefore(expiresAt);
  }

  VaultAttemptRecord normalize(DateTime now) {
    if (isLockedOut(now)) {
      return this;
    }

    if (lockoutEndsAt != null && !now.isBefore(lockoutEndsAt!)) {
      return empty;
    }

    if (isWindowExpired(now) || failedAttempts <= 0) {
      return empty;
    }

    return this;
  }

  String toJson() {
    return jsonEncode(<String, Object?>{
      SecurityConfig.vaultFailedAttemptsKey: failedAttempts,
      SecurityConfig.vaultWindowStartedAtKey:
          windowStartedAt?.millisecondsSinceEpoch,
      SecurityConfig.vaultLockoutEndsAtKey:
          lockoutEndsAt?.millisecondsSinceEpoch,
    });
  }

  factory VaultAttemptRecord.fromJson(String? raw) {
    if (raw == null || raw.isEmpty) {
      return empty;
    }

    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return empty;
      }

      final Object? attemptsRaw =
          decoded[SecurityConfig.vaultFailedAttemptsKey];
      final Object? windowRaw = decoded[SecurityConfig.vaultWindowStartedAtKey];
      final Object? lockoutRaw = decoded[SecurityConfig.vaultLockoutEndsAtKey];

      final int attempts = attemptsRaw is int ? attemptsRaw : 0;
      final DateTime? windowStartedAt = windowRaw is int
          ? DateTime.fromMillisecondsSinceEpoch(windowRaw)
          : null;
      final DateTime? lockoutEndsAt = lockoutRaw is int
          ? DateTime.fromMillisecondsSinceEpoch(lockoutRaw)
          : null;

      return VaultAttemptRecord(
        failedAttempts: attempts,
        windowStartedAt: windowStartedAt,
        lockoutEndsAt: lockoutEndsAt,
      );
    } on FormatException {
      return empty;
    }
  }

  @override
  List<Object?> get props => <Object?>[
    failedAttempts,
    windowStartedAt,
    lockoutEndsAt,
  ];
}
