import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/time_zone_service.dart';
import 'package:keysi_notes/features/settings/utils/time_zone_utils.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class AppTimeZoneService implements TimeZoneService {
  static bool _tzDataInitialized = false;
  static List<String>? _cachedAvailableTimeZones;
  final Future<String> Function()? _deviceTimeZoneResolver;
  bool _initialized = false;
  String _activeTimeZone = SecurityConfig.defaultFallbackTimeZone;

  AppTimeZoneService({Future<String> Function()? deviceTimeZoneResolver})
    : _deviceTimeZoneResolver = deviceTimeZoneResolver;

  void _ensureTimeZoneDatabase() {
    if (!_tzDataInitialized) {
      tz_data.initializeTimeZones();
      _tzDataInitialized = true;
    }
  }

  @override
  String get activeTimeZone => _activeTimeZone;

  @override
  Future<void> initialize({String? savedTimeZone}) async {
    _ensureTimeZoneDatabase();
    if (_initialized && savedTimeZone == null) {
      return;
    }

    await applyTimeZone(savedTimeZone);
    _initialized = true;
  }

  @override
  Future<String> getDeviceTimeZone() async {
    _ensureTimeZoneDatabase();
    try {
      final String identifier = _deviceTimeZoneResolver != null
          ? await _deviceTimeZoneResolver()
          : (await FlutterTimezone.getLocalTimezone()).identifier;

      if (TimeZoneUtils.resolveLocation(identifier) != null) {
        return identifier;
      }
    } catch (_) {}

    return SecurityConfig.defaultFallbackTimeZone;
  }

  @override
  List<String> getAvailableTimeZones() {
    _ensureTimeZoneDatabase();
    final List<String>? cached = _cachedAvailableTimeZones;
    if (cached != null) {
      return cached;
    }

    final List<String> sorted = <String>{
      SecurityConfig.defaultFallbackTimeZone,
      ...tz.timeZoneDatabase.locations.keys,
    }.toList()..sort();
    _cachedAvailableTimeZones = List<String>.unmodifiable(sorted);
    return _cachedAvailableTimeZones!;
  }

  @override
  Future<String> applyTimeZone(String? timeZone) async {
    _ensureTimeZoneDatabase();
    final String? trimmed = timeZone?.trim();
    final tz.Location? explicitLocation = trimmed != null
        ? TimeZoneUtils.resolveLocation(trimmed)
        : null;

    if (explicitLocation != null && trimmed != null) {
      tz.setLocalLocation(explicitLocation);
      _activeTimeZone = trimmed;
      _initialized = true;
      return trimmed;
    }

    final String deviceTimeZone = await getDeviceTimeZone();
    final tz.Location deviceLocation =
        TimeZoneUtils.resolveLocation(deviceTimeZone) ?? tz.UTC;
    tz.setLocalLocation(deviceLocation);
    _activeTimeZone = deviceTimeZone;
    _initialized = true;
    return deviceTimeZone;
  }
}
