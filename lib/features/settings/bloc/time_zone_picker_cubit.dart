import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/features/settings/utils/time_zone_utils.dart';

class TimeZoneEntry extends Equatable {
  final String id;
  final String city;
  final String region;
  final String offset;
  final String searchIndex;

  const TimeZoneEntry({
    required this.id,
    required this.city,
    required this.region,
    required this.offset,
    required this.searchIndex,
  });

  factory TimeZoneEntry.fromId(String id) {
    final ({String city, String region}) labels = TimeZoneUtils.splitLabels(id);
    final String offset = TimeZoneUtils.formatOffset(id);
    final String searchIndex = '$id ${labels.city} ${labels.region} $offset'
        .toLowerCase();

    return TimeZoneEntry(
      id: id,
      city: labels.city,
      region: labels.region,
      offset: offset,
      searchIndex: searchIndex,
    );
  }

  @override
  List<Object?> get props => <Object?>[id, city, region, offset];
}

class TimeZonePickerState extends Equatable {
  final List<TimeZoneEntry> allEntries;
  final List<TimeZoneEntry> filteredEntries;
  final String deviceTimeZone;
  final String deviceTimeZoneOffset;
  final String? selectedTimeZone;
  final String searchQuery;
  final bool showDeviceOption;

  const TimeZonePickerState({
    required this.allEntries,
    required this.filteredEntries,
    required this.deviceTimeZone,
    required this.deviceTimeZoneOffset,
    required this.selectedTimeZone,
    this.searchQuery = '',
    this.showDeviceOption = true,
  });

  bool get isEmpty => !showDeviceOption && filteredEntries.isEmpty;

  TimeZonePickerState copyWith({
    List<TimeZoneEntry>? filteredEntries,
    String? searchQuery,
    bool? showDeviceOption,
  }) {
    return TimeZonePickerState(
      allEntries: allEntries,
      filteredEntries: filteredEntries ?? this.filteredEntries,
      deviceTimeZone: deviceTimeZone,
      deviceTimeZoneOffset: deviceTimeZoneOffset,
      selectedTimeZone: selectedTimeZone,
      searchQuery: searchQuery ?? this.searchQuery,
      showDeviceOption: showDeviceOption ?? this.showDeviceOption,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    allEntries,
    filteredEntries,
    deviceTimeZone,
    deviceTimeZoneOffset,
    selectedTimeZone,
    searchQuery,
    showDeviceOption,
  ];
}

class TimeZonePickerCubit extends Cubit<TimeZonePickerState> {
  TimeZonePickerCubit({
    required List<String> allTimeZones,
    required String deviceTimeZone,
    required String? selectedTimeZone,
  }) : super(
         _initialState(
           allTimeZones: allTimeZones,
           deviceTimeZone: deviceTimeZone,
           selectedTimeZone: selectedTimeZone,
         ),
       );

  static TimeZonePickerState _initialState({
    required List<String> allTimeZones,
    required String deviceTimeZone,
    required String? selectedTimeZone,
  }) {
    final List<TimeZoneEntry> entries = List<TimeZoneEntry>.unmodifiable(
      allTimeZones.map(TimeZoneEntry.fromId),
    );
    return TimeZonePickerState(
      allEntries: entries,
      filteredEntries: entries,
      deviceTimeZone: deviceTimeZone,
      deviceTimeZoneOffset: TimeZoneUtils.formatOffset(deviceTimeZone),
      selectedTimeZone: selectedTimeZone,
    );
  }

  void updateSearchQuery(String query) {
    if (state.searchQuery == query) return;

    final String normalized = query.trim().toLowerCase();
    final List<TimeZoneEntry> filtered = normalized.isEmpty
        ? state.allEntries
        : state.allEntries
              .where(
                (TimeZoneEntry entry) => entry.searchIndex.contains(normalized),
              )
              .toList(growable: false);

    emit(
      state.copyWith(
        searchQuery: query,
        filteredEntries: filtered,
        showDeviceOption: TimeZoneUtils.matchesDeviceOption(
          state.deviceTimeZone,
          query,
        ),
      ),
    );
  }
}
