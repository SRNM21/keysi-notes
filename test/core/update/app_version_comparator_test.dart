import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/update/app_version_comparator.dart';

void main() {
  group('AppVersionComparator', () {
    test(
      'parses standard, v-prefixed, two-part, prerelease, and build tags',
      () {
        expect(
          AppVersionComparator.parse('v1.2.3'),
          equals(const ParsedAppVersion(major: 1, minor: 2, patch: 3)),
        );
        expect(
          AppVersionComparator.parse('V2.4'),
          equals(const ParsedAppVersion(major: 2, minor: 4, patch: 0)),
        );
        expect(
          AppVersionComparator.parse('1.3.0-beta.2+14'),
          equals(
            const ParsedAppVersion(
              major: 1,
              minor: 3,
              patch: 0,
              preRelease: 'beta.2',
              buildNumber: 14,
            ),
          ),
        );
        expect(AppVersionComparator.parse(''), isNull);
        expect(AppVersionComparator.parse('release-latest'), isNull);
      },
    );

    test('compares versions numerically across major, minor, and patch', () {
      expect(
        AppVersionComparator.isNewer(
          currentVersion: '1.1.0',
          candidateVersion: 'v1.2.0',
        ),
        isTrue,
      );
      expect(
        AppVersionComparator.isNewer(
          currentVersion: '1.9.0',
          candidateVersion: 'v1.10.0',
        ),
        isTrue,
      );
      expect(
        AppVersionComparator.isNewer(
          currentVersion: '1.1.0',
          candidateVersion: 'v2.0.0',
        ),
        isTrue,
      );
      expect(
        AppVersionComparator.isNewer(
          currentVersion: '1.1.0',
          candidateVersion: 'v1.1.0',
        ),
        isFalse,
      );
      expect(
        AppVersionComparator.isNewer(
          currentVersion: '1.2.0',
          candidateVersion: 'v1.1.9',
        ),
        isFalse,
      );
    });

    test('handles prerelease and build numbers accurately', () {
      expect(
        AppVersionComparator.isNewer(
          currentVersion: '1.2.0-beta.1',
          candidateVersion: 'v1.2.0',
        ),
        isTrue,
      );
      expect(
        AppVersionComparator.isNewer(
          currentVersion: '1.2.0',
          candidateVersion: 'v1.2.0-beta.1',
        ),
        isFalse,
      );
      expect(
        AppVersionComparator.isNewer(
          currentVersion: '1.1.0',
          currentBuildNumber: '1',
          candidateVersion: 'v1.1.0',
        ),
        isFalse,
      );
      expect(
        AppVersionComparator.isNewer(
          currentVersion: '1.1.0',
          currentBuildNumber: '1',
          candidateVersion: 'v1.1.0+2',
        ),
        isTrue,
      );
    });

    test('normalizes display versions cleanly', () {
      expect(
        AppVersionComparator.normalizeDisplayVersion('v1.2.0'),
        equals('1.2.0'),
      );
      expect(
        AppVersionComparator.normalizeDisplayVersion('V2.0'),
        equals('2.0.0'),
      );
      expect(
        AppVersionComparator.normalizeDisplayVersion('v1.2.0-rc.1+4'),
        equals('1.2.0-rc.1'),
      );
    });
  });
}
