import 'package:flutter/material.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';

class SelectableOptionTile extends StatelessWidget {
  final Key? tileKey;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const SelectableOptionTile({
    super.key,
    this.tileKey,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return KeysiSelectableCard(
      tileKey: tileKey,
      isSelected: isSelected,
      onTap: onTap,
      showCheckmark: true,
      margin: const EdgeInsets.only(bottom: AppStyle.s2),
      padding: const EdgeInsets.all(AppStyle.s4),
      semanticsLabel: label,
      child: Text(
        label,
        style: context.textTheme.bodySmall?.copyWith(
          color: isSelected ? colors.primary : colors.onSurface,
        ),
      ),
    );
  }
}
