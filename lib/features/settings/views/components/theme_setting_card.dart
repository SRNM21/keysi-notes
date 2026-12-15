import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/features/settings/views/components/settings_icon_box.dart';
import 'package:keysi_notes/features/settings/views/components/settings_section_card.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ThemeSettingCard extends StatelessWidget {
  final AppThemeMode selectedThemeMode;
  final ValueChanged<AppThemeMode> onThemeModeSelected;

  const ThemeSettingCard({
    super.key,
    required this.selectedThemeMode,
    required this.onThemeModeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return SettingsSectionCard(
      child: Padding(
        padding: const EdgeInsets.all(AppStyle.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppStyle.s4,
          children: <Widget>[
            Row(
              spacing: AppStyle.s4,
              children: <Widget>[
                const SettingsIconBox(icon: LucideIcons.palette600),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppStyle.s1,
                    children: <Widget>[
                      Text(
                        AppStrings.settingsThemeTitle,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        AppStrings.settingsThemeSubtitle,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              spacing: AppStyle.s3,
              children: <Widget>[
                Expanded(
                  child: _ThemeOptionButton(
                    optionKey: const ValueKey<String>(
                      AppStrings.settingsThemeSystemKey,
                    ),
                    icon: LucideIcons.monitorSmartphone600,
                    label: AppStrings.themeSystemLabel,
                    isSelected: selectedThemeMode == AppThemeMode.system,
                    onTap: () => onThemeModeSelected(AppThemeMode.system),
                  ),
                ),
                Expanded(
                  child: _ThemeOptionButton(
                    optionKey: const ValueKey<String>(
                      AppStrings.settingsThemeLightKey,
                    ),
                    icon: LucideIcons.sun600,
                    label: AppStrings.themeLightLabel,
                    isSelected: selectedThemeMode == AppThemeMode.light,
                    onTap: () => onThemeModeSelected(AppThemeMode.light),
                  ),
                ),
                Expanded(
                  child: _ThemeOptionButton(
                    optionKey: const ValueKey<String>(
                      AppStrings.settingsThemeDarkKey,
                    ),
                    icon: LucideIcons.moon600,
                    label: AppStrings.themeDarkLabel,
                    isSelected: selectedThemeMode == AppThemeMode.dark,
                    onTap: () => onThemeModeSelected(AppThemeMode.dark),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  final Key optionKey;
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOptionButton({
    required this.optionKey,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return KeysiSelectableCard(
      tileKey: optionKey,
      isSelected: isSelected,
      onTap: onTap,
      minHeight: AppDimensions.themeOptionMinHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s2,
        vertical: AppStyle.s3,
      ),
      semanticsLabel: label,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          spacing: AppStyle.s2,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                icon,
                size: AppStyle.iconSizeSM,
                color: isSelected ? colors.primary : colors.onSurfaceVariant,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelLarge?.copyWith(
                color: isSelected ? colors.primary : colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
