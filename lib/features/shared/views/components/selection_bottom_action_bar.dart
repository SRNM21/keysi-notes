import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/types/selection_action.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';

export 'package:keysi_notes/features/shared/types/selection_action.dart';

class SelectionBottomActionBar extends StatelessWidget {
  final bool visible;
  final List<SelectionAction> actions;

  const SelectionBottomActionBar({
    super.key,
    required this.visible,
    required this.actions,
  });

  static const double _height = AppDimensions.bottomActionBarHeight;
  static const double _safeAreaPadding = AppStyle.s5;

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AnimatedPositioned(
      duration: AppDimensions.animationDuration,
      curve: AppDimensions.scrollAnimationCurve,
      left: _safeAreaPadding,
      right: _safeAreaPadding,
      bottom: visible
          ? bottomInset + _safeAreaPadding
          : -(_height + bottomInset + _safeAreaPadding),
      child: ExcludeSemantics(
        excluding: !visible,
        child: IgnorePointer(
          ignoring: !visible,
          child: KeysiCard(
            variant: KeysiCardVariant.pill,
            constraints: const BoxConstraints(minHeight: _height),
            padding: const EdgeInsets.symmetric(
              horizontal: AppStyle.s4,
              vertical: AppStyle.s1,
            ),
            child: Row(
              spacing: AppStyle.s2,
              children: <Widget>[
                for (final SelectionAction action in actions)
                  Expanded(child: _SelectionActionButton(action: action)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionActionButton extends StatelessWidget {
  final SelectionAction action;

  const _SelectionActionButton({required this.action});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isDark = colors.brightness == Brightness.dark;
    final bool isDestructive =
        action.variant == KButtonVariant.destructive ||
        action.variant == KButtonVariant.destructiveSolid ||
        action.variant == KButtonVariant.destructiveGhost;

    final Color iconColor = isDestructive
        ? (isDark ? colors.error : colors.onErrorContainer)
        : colors.secondary;
    final Color labelColor = isDestructive
        ? (isDark ? colors.error : colors.onErrorContainer)
        : colors.primary;

    return KeysiButton(
      variant: action.variant,
      tooltip: action.tooltip,
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s2,
        vertical: AppStyle.s1,
      ),
      onPressed: action.onPressed,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ExcludeSemantics(
            child: Icon(
              action.icon,
              size: AppStyle.iconSizeSM,
              color: iconColor,
            ),
          ),
          const SizedBox(height: AppStyle.s1),
          Text(
            action.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelMedium?.copyWith(color: labelColor),
          ),
        ],
      ),
    );
  }
}
