import 'package:equatable/equatable.dart';
import 'package:keysi_notes/core/config/app_strings.dart';

class ParsedAppVersion extends Equatable
    implements Comparable<ParsedAppVersion> {
  final int major;
  final int minor;
  final int patch;
  final String? preRelease;
  final int? buildNumber;

  const ParsedAppVersion({
    required this.major,
    required this.minor,
    required this.patch,
    this.preRelease,
    this.buildNumber,
  });

  String get normalized {
    final String base = '$major.$minor.$patch';
    if (preRelease == null || preRelease!.isEmpty) {
      return base;
    }
    return '$base-$preRelease';
  }

  @override
  int compareTo(ParsedAppVersion other) {
    final int majorCmp = major.compareTo(other.major);
    if (majorCmp != 0) {
      return majorCmp;
    }

    final int minorCmp = minor.compareTo(other.minor);
    if (minorCmp != 0) {
      return minorCmp;
    }

    final int patchCmp = patch.compareTo(other.patch);
    if (patchCmp != 0) {
      return patchCmp;
    }

    final String? leftPre = preRelease;
    final String? rightPre = other.preRelease;
    if (leftPre == null && rightPre == null) {
      return _compareBuildNumbers(buildNumber, other.buildNumber);
    }
    if (leftPre == null) {
      return 1;
    }
    if (rightPre == null) {
      return -1;
    }

    final int preCmp = _comparePreReleases(leftPre, rightPre);
    if (preCmp != 0) {
      return preCmp;
    }

    return _compareBuildNumbers(buildNumber, other.buildNumber);
  }

  static int _compareBuildNumbers(int? left, int? right) {
    if (left == null || right == null) {
      return 0;
    }
    return left.compareTo(right);
  }

  static int _comparePreReleases(String left, String right) {
    final List<String> leftParts = left.split('.');
    final List<String> rightParts = right.split('.');
    final int minLength = leftParts.length < rightParts.length
        ? leftParts.length
        : rightParts.length;

    for (int i = 0; i < minLength; i++) {
      final String l = leftParts[i];
      final String r = rightParts[i];
      if (l == r) {
        continue;
      }

      final int? lNum = int.tryParse(l);
      final int? rNum = int.tryParse(r);
      if (lNum != null && rNum != null) {
        return lNum.compareTo(rNum);
      }
      if (lNum != null) {
        return -1;
      }
      if (rNum != null) {
        return 1;
      }
      return l.compareTo(r);
    }

    return leftParts.length.compareTo(rightParts.length);
  }

  @override
  List<Object?> get props => <Object?>[
    major,
    minor,
    patch,
    preRelease,
    buildNumber,
  ];
}

class AppVersionComparator {
  const AppVersionComparator._();

  static final RegExp _versionPattern = RegExp(
    r'^[vV]?(\d+)\.(\d+)(?:\.(\d+))?(?:-([0-9A-Za-z.-]+))?(?:\+([0-9A-Za-z.-]+))?$',
  );

  static ParsedAppVersion? parse(String raw, {String? fallbackBuildNumber}) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final RegExpMatch? match = _versionPattern.firstMatch(trimmed);
    if (match == null) {
      return null;
    }

    final int? major = int.tryParse(match.group(1) ?? '');
    final int? minor = int.tryParse(match.group(2) ?? '');
    final int patch = int.tryParse(match.group(3) ?? '0') ?? 0;
    if (major == null || minor == null) {
      return null;
    }

    final String? preRelease = match.group(4);
    final String? rawBuild = match.group(5) ?? fallbackBuildNumber?.trim();
    final int? buildNumber = rawBuild != null && rawBuild.isNotEmpty
        ? int.tryParse(rawBuild)
        : null;

    return ParsedAppVersion(
      major: major,
      minor: minor,
      patch: patch,
      preRelease: preRelease,
      buildNumber: buildNumber,
    );
  }

  static bool isNewer({
    required String currentVersion,
    required String candidateVersion,
    String? currentBuildNumber,
  }) {
    final ParsedAppVersion? current = parse(
      currentVersion,
      fallbackBuildNumber: currentBuildNumber,
    );
    final ParsedAppVersion? candidate = parse(candidateVersion);
    if (current == null || candidate == null) {
      return false;
    }
    return candidate.compareTo(current) > 0;
  }

  static String normalizeDisplayVersion(String raw) {
    final ParsedAppVersion? parsed = parse(raw);
    if (parsed != null) {
      return parsed.normalized;
    }
    final String trimmed = raw.trim();
    if (trimmed.toLowerCase().startsWith(AppStrings.versionTagPrefix)) {
      return trimmed.substring(AppStrings.versionTagPrefix.length).trim();
    }
    return trimmed;
  }
}
