import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_inputs.dart';

class CustomAlertEditor extends StatelessWidget {
  final TextEditingController valueController;
  final ReminderAlertUnit selectedUnit;
  final String? errorText;
  final VoidCallback onValueChanged;
  final ValueChanged<ReminderAlertUnit> onUnitSelected;
  final VoidCallback onApply;

  const CustomAlertEditor({
    super.key,
    required this.valueController,
    required this.selectedUnit,
    required this.errorText,
    required this.onValueChanged,
    required this.onUnitSelected,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return KeysiCard(
      variant: KeysiCardVariant.subtle,
      borderRadius: AppStyle.borderRadiusXL,
      borderColor: colors.outline,
      borderWidth: AppDimensions.borderWidthThin,
      padding: const EdgeInsets.all(AppStyle.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: AppDimensions.customAlertInputWidth,
                child: KeysiTextField(
                  fieldKey: const Key(AppStrings.customAlertValueFieldKey),
                  controller: valueController,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  textAlign: TextAlign.center,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppStyle.s2,
                    vertical: AppDimensions.spacingCompact,
                  ),
                  borderRadius: AppStyle.borderRadiusMD,
                  onChanged: (_) => onValueChanged(),
                ),
              ),
              const SizedBox(width: AppStyle.s3),
              Text(
                AppStrings.beforeEventStartsLabel,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppStyle.s3),
          Wrap(
            spacing: AppStyle.s2,
            runSpacing: AppStyle.s2,
            children: ReminderAlertUnit.values.map((ReminderAlertUnit unit) {
              return KeysiChoiceChip(
                label: unit.pluralLabel,
                isSelected: selectedUnit == unit,
                size: KButtonSize.small,
                onTap: () => onUnitSelected(unit),
              );
            }).toList(),
          ),
          if (errorText != null) ...<Widget>[
            const SizedBox(height: AppStyle.s2),
            Text(
              errorText!,
              style: context.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ],
          const SizedBox(height: AppStyle.s4),
          KeysiButton(
            key: const Key(AppStrings.applyCustomAlertButtonKey),
            onPressed: onApply,
            child: const Text(AppStrings.applyCustomReminderAction),
          ),
        ],
      ),
    );
  }
}
