import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/components/selectable_option_tile.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class RepeatPickerSheet extends StatelessWidget {
  final ReminderRepeat selectedRepeat;

  const RepeatPickerSheet({super.key, required this.selectedRepeat});

  static Future<ReminderRepeat?> show({
    required BuildContext context,
    required ReminderRepeat selectedRepeat,
  }) {
    return KeysiSheet.show<ReminderRepeat>(
      context: context,
      builder: (BuildContext sheetContext) {
        return RepeatPickerSheet(selectedRepeat: selectedRepeat);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeysiSheet(
      avoidKeyboard: false,
      maxHeightFraction: AppDimensions.repeatSheetMaxHeightFraction,
      header: const KeysiModalHeader(
        icon: LucideIcons.repeat600,
        title: AppStrings.repeatLabel,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: ReminderRepeat.values.map((ReminderRepeat option) {
          return SelectableOptionTile(
            label: option.label,
            isSelected: option == selectedRepeat,
            onTap: () => NavigationUtils.pop(context, option),
          );
        }).toList(),
      ),
    );
  }
}
