import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/bloc/reminder_alert_picker_cubit.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/views/components/custom_alert_editor.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/components/selectable_option_tile.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderAlertPickerSheet extends StatefulWidget {
  final ReminderAlert selectedAlert;

  const ReminderAlertPickerSheet({super.key, required this.selectedAlert});

  static Future<ReminderAlert?> show({
    required BuildContext context,
    required ReminderAlert selectedAlert,
  }) {
    return KeysiSheet.show<ReminderAlert>(
      context: context,
      builder: (BuildContext sheetContext) {
        return ReminderAlertPickerSheet(selectedAlert: selectedAlert);
      },
    );
  }

  @override
  State<ReminderAlertPickerSheet> createState() =>
      _ReminderAlertPickerSheetState();
}

class _ReminderAlertPickerSheetState extends State<ReminderAlertPickerSheet> {
  late final TextEditingController _customValueController;

  @override
  void initState() {
    super.initState();
    _customValueController = TextEditingController(
      text: widget.selectedAlert.isCustom
          ? '${widget.selectedAlert.value}'
          : '${AppDimensions.defaultCustomAlertValue}',
    );
  }

  @override
  void dispose() {
    _customValueController.dispose();
    super.dispose();
  }

  void _applyCustomAlert(BuildContext context) {
    final ReminderAlert? customAlert = context
        .read<ReminderAlertPickerCubit>()
        .validateAndBuildCustomAlert(_customValueController.text);

    if (customAlert != null) {
      NavigationUtils.pop(context, customAlert);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocLayout<ReminderAlertPickerCubit, ReminderAlertPickerState>(
      create: (_) => ReminderAlertPickerCubit(widget.selectedAlert),
      builder: (BuildContext context, ReminderAlertPickerState state) {
        final ReminderAlertPickerCubit cubit = context
            .read<ReminderAlertPickerCubit>();

        return KeysiSheet(
          maxHeightFraction: AppDimensions.sheetMaxHeightFraction,
          header: const KeysiModalHeader(
            icon: LucideIcons.bell600,
            title: AppStrings.reminderLabel,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ...ReminderAlert.presets.map((ReminderAlert preset) {
                return SelectableOptionTile(
                  label: preset.displayLabel,
                  isSelected:
                      !state.isCustomMode && widget.selectedAlert == preset,
                  onTap: () => NavigationUtils.pop(context, preset),
                );
              }),
              SelectableOptionTile(
                tileKey: const Key(AppStrings.customAlertOptionKey),
                label: AppStrings.customLabel,
                isSelected: state.isCustomMode,
                onTap: cubit.enableCustomMode,
              ),
              if (state.isCustomMode) ...<Widget>[
                const SizedBox(height: AppStyle.s2),
                CustomAlertEditor(
                  valueController: _customValueController,
                  selectedUnit: state.customUnit,
                  errorText: state.customError,
                  onValueChanged: cubit.clearError,
                  onUnitSelected: cubit.selectUnit,
                  onApply: () => _applyCustomAlert(context),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
