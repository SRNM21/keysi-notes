abstract interface class TimeZoneService {
  Future<void> initialize({String? savedTimeZone});
  Future<String> getDeviceTimeZone();
  List<String> getAvailableTimeZones();
  String get activeTimeZone;
  Future<String> applyTimeZone(String? timeZone);
}
