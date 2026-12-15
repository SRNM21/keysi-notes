import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SelectionHeader extends StatelessWidget {
  final bool isSelectionMode;
  final int selectedCount;
  final VoidCallback onClearSelection;
  final VoidCallback onSelectAll;
  final Widget defaultHeader;

  const SelectionHeader({
    super.key,
    required this.isSelectionMode,
    required this.selectedCount,
    required this.onClearSelection,
    required this.onSelectAll,
    required this.defaultHeader,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyle.s5,
          vertical: AppStyle.s3,
        ),
        child: Stack(
          children: <Widget>[
            _AnimatedHeaderSlot(
              visible: !isSelectionMode,
              hiddenOffset: const Offset(0, 1),
              child: defaultHeader,
            ),
            _AnimatedHeaderSlot(
              visible: isSelectionMode,
              hiddenOffset: const Offset(0, -1),
              child: _SelectionModeBar(
                selectedCount: selectedCount,
                onClearSelection: onClearSelection,
                onSelectAll: onSelectAll,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedHeaderSlot extends StatelessWidget {
  final bool visible;
  final Offset hiddenOffset;
  final Widget child;

  const _AnimatedHeaderSlot({
    required this.visible,
    required this.hiddenOffset,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: AppDimensions.animationDuration,
      curve: AppDimensions.defaultAnimationCurve,
      child: ExcludeSemantics(
        excluding: !visible,
        child: IgnorePointer(
          ignoring: !visible,
          child: AnimatedSlide(
            offset: visible ? Offset.zero : hiddenOffset,
            duration: AppDimensions.animationDuration,
            curve: AppDimensions.defaultAnimationCurve,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _SelectionModeBar extends StatelessWidget {
  final int selectedCount;
  final VoidCallback onClearSelection;
  final VoidCallback onSelectAll;

  const _SelectionModeBar({
    required this.selectedCount,
    required this.onClearSelection,
    required this.onSelectAll,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return KeysiCard(
      variant: KeysiCardVariant.pill,
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s2,
        vertical: AppStyle.s1,
      ),
      child: Row(
        children: <Widget>[
          KeysiIconButton(
            tooltip: AppStrings.clearSelectionTooltip,
            icon: LucideIcons.x600,
            variant: KButtonVariant.ghost,
            shape: KIconButtonShape.circle,
            onPressed: onClearSelection,
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                AppStrings.selectedCountLabel(selectedCount),
                textAlign: TextAlign.center,
                style: context.textTheme.titleLarge?.copyWith(
                  fontSize: AppStyle.fontSizeMD,
                  color: colors.primary,
                ),
              ),
            ),
          ),
          KeysiIconButton(
            tooltip: AppStrings.selectAllTooltip,
            icon: LucideIcons.checkCheck600,
            variant: KButtonVariant.ghost,
            shape: KIconButtonShape.circle,
            onPressed: onSelectAll,
          ),
        ],
      ),
    );
  }
}
