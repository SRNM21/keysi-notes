import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/settings/bloc/time_zone_picker_cubit.dart';
import 'package:keysi_notes/features/settings/views/components/time_zone_option_tile.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_inputs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class TimeZoneSelection {
  final String? timeZone;

  const TimeZoneSelection(this.timeZone);
}

class TimeZonePickerSheet extends StatefulWidget {
  final List<String> availableTimeZones;
  final String deviceTimeZone;
  final String? selectedTimeZone;

  const TimeZonePickerSheet({
    super.key,
    required this.availableTimeZones,
    required this.deviceTimeZone,
    required this.selectedTimeZone,
  });

  static Future<TimeZoneSelection?> show(
    BuildContext context, {
    required List<String> availableTimeZones,
    required String deviceTimeZone,
    required String? selectedTimeZone,
  }) {
    return KeysiSheet.show<TimeZoneSelection>(
      context: context,
      builder: (_) => TimeZonePickerSheet(
        availableTimeZones: availableTimeZones,
        deviceTimeZone: deviceTimeZone,
        selectedTimeZone: selectedTimeZone,
      ),
    );
  }

  @override
  State<TimeZonePickerSheet> createState() => _TimeZonePickerSheetState();
}

class _TimeZonePickerSheetState extends State<TimeZonePickerSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocLayout<TimeZonePickerCubit, TimeZonePickerState>(
      create: (_) => TimeZonePickerCubit(
        allTimeZones: widget.availableTimeZones,
        deviceTimeZone: widget.deviceTimeZone,
        selectedTimeZone: widget.selectedTimeZone,
      ),
      builder: (BuildContext context, TimeZonePickerState state) {
        final TimeZonePickerCubit cubit = context.read<TimeZonePickerCubit>();
        final List<TimeZoneEntry> filtered = state.filteredEntries;
        final int itemCount =
            filtered.length + (state.showDeviceOption ? 1 : 0);

        return KeysiSheet(
          scrollable: false,
          heightFraction: AppDimensions.timeZoneSheetHeightFraction,
          header: KeysiModalHeader(
            icon: LucideIcons.globe600,
            title: AppStrings.selectTimeZoneTitle,
            onClose: () => NavigationUtils.pop(context),
          ),
          child: Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                KeysiSearchField(
                  fieldKey: const ValueKey<String>(
                    AppStrings.timeZoneSearchFieldKey,
                  ),
                  controller: _searchController,
                  hintText: AppStrings.searchTimeZoneHint,
                  surfaceFill: true,
                  isPill: false,
                  onChanged: cubit.updateSearchQuery,
                ),
                const SizedBox(height: AppStyle.s4),
                Expanded(
                  child: state.isEmpty
                      ? Center(
                          child: Text(
                            AppStrings.noTimeZonesFoundTitle,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: itemCount,
                          itemBuilder: (BuildContext context, int index) {
                            if (state.showDeviceOption && index == 0) {
                              return TimeZoneOptionTile(
                                tileKey: const ValueKey<String>(
                                  AppStrings.timeZoneDeviceOptionKey,
                                ),
                                title: AppStrings.useDeviceTimeZoneLabel,
                                subtitle: state.deviceTimeZone,
                                offsetLabel: state.deviceTimeZoneOffset,
                                isSelected: state.selectedTimeZone == null,
                                onTap: () => NavigationUtils.pop(
                                  context,
                                  const TimeZoneSelection(null),
                                ),
                              );
                            }

                            final int tzIndex = state.showDeviceOption
                                ? index - 1
                                : index;
                            final TimeZoneEntry entry = filtered[tzIndex];

                            return TimeZoneOptionTile(
                              title: entry.city,
                              subtitle: entry.region,
                              offsetLabel: entry.offset,
                              isSelected: state.selectedTimeZone == entry.id,
                              onTap: () => NavigationUtils.pop(
                                context,
                                TimeZoneSelection(entry.id),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
