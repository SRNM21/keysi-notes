import 'package:flutter/material.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';

class TimeZoneOptionTile extends StatelessWidget {
  final Key? tileKey;
  final String title;
  final String subtitle;
  final String offsetLabel;
  final bool isSelected;
  final VoidCallback onTap;

  const TimeZoneOptionTile({
    super.key,
    this.tileKey,
    required this.title,
    required this.subtitle,
    required this.offsetLabel,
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
      semanticsLabel: '$title, $subtitle, $offsetLabel',
      child: Row(
        spacing: AppStyle.s3,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppStyle.s1,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: isSelected ? colors.primary : colors.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          KeysiBadge(
            label: offsetLabel,
            variant: KeysiBadgeVariant.muted,
            padding: const EdgeInsets.symmetric(
              horizontal: AppStyle.s3,
              vertical: AppStyle.s1,
            ),
          ),
        ],
      ),
    );
  }
}
