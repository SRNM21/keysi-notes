import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class FolderIconBox extends StatelessWidget {
  const FolderIconBox({super.key});

  @override
  Widget build(BuildContext context) {
    return const KeysiIconBox(
      icon: LucideIcons.folder600,
      variant: KeysiIconBoxVariant.subtle,
      padding: EdgeInsets.all(AppDimensions.spacingCompact),
    );
  }
}
