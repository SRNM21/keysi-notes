import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:timezone/timezone.dart' as tz;

class TimeZoneUtils {
  const TimeZoneUtils._();

  static tz.Location? resolveLocation(String timeZoneId) {
    if (timeZoneId == SecurityConfig.defaultFallbackTimeZone) {
      return tz.UTC;
    }

    return tz.timeZoneDatabase.locations[timeZoneId];
  }

  static String formatOffset(String timeZoneId) {
    final tz.Location? location = resolveLocation(timeZoneId);
    if (location == null) {
      return '${AppStrings.utcPrefix}${AppStrings.plusSign}00${AppStrings.timeSeparator}00';
    }

    final int offsetMinutes = location.currentTimeZone.offset.inMinutes;
    final String sign = offsetMinutes < 0
        ? AppStrings.minusSign
        : AppStrings.plusSign;
    final int totalMinutes = offsetMinutes.abs();
    final int hours = totalMinutes ~/ AppDimensions.minutesPerHour;
    final int minutes = totalMinutes % AppDimensions.minutesPerHour;

    final String hourText = hours.toString().padLeft(
      AppDimensions.minutePadWidth,
      AppStrings.zeroPadChar,
    );
    final String minuteText = minutes.toString().padLeft(
      AppDimensions.minutePadWidth,
      AppStrings.zeroPadChar,
    );

    return '${AppStrings.utcPrefix}$sign$hourText${AppStrings.timeSeparator}$minuteText';
  }

  static String cityLabel(String timeZoneId) {
    final List<String> segments = timeZoneId.split(AppStrings.timeZoneSlash);
    return segments.last.replaceAll(
      AppStrings.timeZoneUnderscore,
      AppStrings.spaceChar,
    );
  }

  static String regionLabel(String timeZoneId) {
    final List<String> segments = timeZoneId.split(AppStrings.timeZoneSlash);
    if (segments.length <= 1) {
      return timeZoneId.replaceAll(
        AppStrings.timeZoneUnderscore,
        AppStrings.spaceChar,
      );
    }

    return segments
        .sublist(0, segments.length - 1)
        .map(
          (String segment) => segment.replaceAll(
            AppStrings.timeZoneUnderscore,
            AppStrings.spaceChar,
          ),
        )
        .join(' ${AppStrings.timeZoneSlash} ');
  }

  static String summaryLabel({
    required String? selectedTimeZone,
    required String activeTimeZone,
  }) {
    final String offset = formatOffset(activeTimeZone);
    if (selectedTimeZone == null) {
      return AppStrings.deviceTimeZoneSummary(activeTimeZone, offset);
    }

    return AppStrings.timeZoneWithOffset(activeTimeZone, offset);
  }

  static bool matchesQuery(String timeZoneId, String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return true;
    }

    final String idLower = timeZoneId.toLowerCase();
    final String cityLower = cityLabel(timeZoneId).toLowerCase();
    final String regionLower = regionLabel(timeZoneId).toLowerCase();
    final String offsetLower = formatOffset(timeZoneId).toLowerCase();

    return idLower.contains(normalized) ||
        cityLower.contains(normalized) ||
        regionLower.contains(normalized) ||
        offsetLower.contains(normalized);
  }

  static bool matchesDeviceOption(String deviceTimeZoneId, String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return true;
    }

    return AppStrings.useDeviceTimeZoneLabel.toLowerCase().contains(
          normalized,
        ) ||
        AppStrings.themeSystemLabel.toLowerCase().contains(normalized) ||
        matchesQuery(deviceTimeZoneId, normalized);
  }
}
