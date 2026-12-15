import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/features/vault/domain/entities/vault_attempt_record.dart';

void main() {
  group('VaultAttemptRecord', () {
    test(
      'preserves failed attempts within 24 hours and resets after 24 hours',
      () {
        final DateTime start = DateTime(2026, 12, 13, 10);
        final VaultAttemptRecord record = VaultAttemptRecord(
          failedAttempts: 2,
          windowStartedAt: start,
        );

        final VaultAttemptRecord after23Hours = record.normalize(
          start.add(const Duration(hours: 23, minutes: 59)),
        );
        expect(after23Hours.failedAttempts, equals(2));
        expect(after23Hours.windowStartedAt, equals(start));

        final VaultAttemptRecord after24Hours = record.normalize(
          start.add(const Duration(hours: 24)),
        );
        expect(after24Hours, equals(VaultAttemptRecord.empty));
      },
    );

    test('preserves active lockout and clears expired lockout', () {
      final DateTime now = DateTime(2026, 12, 13, 10);
      final VaultAttemptRecord locked = VaultAttemptRecord(
        failedAttempts: 3,
        windowStartedAt: now,
        lockoutEndsAt: now.add(const Duration(seconds: 30)),
      );

      expect(
        locked.normalize(now.add(const Duration(seconds: 15))),
        equals(locked),
      );
      expect(
        locked.normalize(now.add(const Duration(seconds: 30))),
        equals(VaultAttemptRecord.empty),
      );
    });

    test('round-trips JSON serialization cleanly', () {
      final DateTime start = DateTime(2026, 12, 13, 10);
      final DateTime lockoutEnd = start.add(const Duration(seconds: 30));
      final VaultAttemptRecord original = VaultAttemptRecord(
        failedAttempts: 3,
        windowStartedAt: start,
        lockoutEndsAt: lockoutEnd,
      );

      final VaultAttemptRecord restored = VaultAttemptRecord.fromJson(
        original.toJson(),
      );
      expect(restored, equals(original));
      expect(
        VaultAttemptRecord.fromJson('not-valid-json'),
        equals(VaultAttemptRecord.empty),
      );
    });
  });
}
